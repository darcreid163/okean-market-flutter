// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../state/shop_history.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/app_runtime.dart';
import '../repositories/account_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/cart_repository.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/favorites_repository.dart';
import '../services/mobile_api_service.dart';
import '../services/store_api_service.dart';
import '../state/account_controller.dart';
import '../state/cart_controller.dart';
import '../state/catalog_controller.dart';
import '../state/discovery_controller.dart';
import '../state/favorites_controller.dart';
import '../state/home_controller.dart';
import '../state/session_controller.dart';
import 'network/api_client.dart';
import 'storage/preferences_store.dart';
import 'storage/token_store.dart';

class AppServices {
  AppServices._({
    required this.mobileApi,
    required this.runtime,
    required this.session,
    required this.home,
    required this.catalog,
    required this.discovery,
    required this.favorites,
    required this.cart,
    required this.account,
  });

  final MobileApiService mobileApi;
  final AppRuntimeConfig runtime;
  final SessionController session;
  final HomeController home;
  final CatalogController catalog;
  final DiscoveryController discovery;
  final FavoritesController favorites;
  final CartController cart;
  final AccountController account;

  static Future<AppServices> create() async {
    final tokenStore = TokenStore();
    final preferences = await PreferencesStore.create();
    final client = ApiClient(client: http.Client(), tokenStore: tokenStore);
    final mobileApi = MobileApiService(client);
    final storeApi = StoreApiService(client, tokenStore);
    final accountRepository = AccountRepository(mobileApi);

    AppRuntimeConfig runtime;
    try {
      runtime = await mobileApi.bootstrap();
    } on Exception {
      runtime = const AppRuntimeConfig();
    }

    final services = AppServices._(
      mobileApi: mobileApi,
      runtime: runtime,
      session: SessionController(AuthRepository(mobileApi, tokenStore)),
      home: HomeController(mobileApi),
      catalog: CatalogController(
        CatalogRepository(mobileApi),
        history: ShopHistory(await SharedPreferences.getInstance()),
      ),
      discovery: DiscoveryController(mobileApi),
      favorites: FavoritesController(
        FavoritesRepository(accountRepository, preferences),
      ),
      cart: CartController(CartRepository(storeApi)),
      account: AccountController(accountRepository),
    );

    await services.session.restore();
    services.catalog.history?.switchUser(services.session.profile?.id);
    if (runtime.maintenance || runtime.requiresUpdate) {
      return services;
    }

    unawaited(services.discovery.initialize());
    await Future.wait([
      services.home.load(),
      services.catalog.initialize(),

      services.favorites.load(authenticated: services.session.authenticated),
      services.cart.load(),
    ]);
    return services;
  }

  @visibleForTesting
  static AppServices forTesting({
    required MobileApiService mobileApi,
    required SessionController session,
    required HomeController home,
    required CatalogController catalog,
    required DiscoveryController discovery,
    required FavoritesController favorites,
    required CartController cart,
    required AccountController account,
    AppRuntimeConfig runtime = const AppRuntimeConfig(),
  }) => AppServices._(
    mobileApi: mobileApi,
    runtime: runtime,
    session: session,
    home: home,
    catalog: catalog,
    discovery: discovery,
    favorites: favorites,
    cart: cart,
    account: account,
  );

  Future<void> synchronize() async {
    final previous = session.profile;
    if (previous == null) return;
    final current = await mobileApi.me();
    if (session.profile?.id != previous.id || current.id != previous.id) return;
    session.updateProfile(current);
    if (previous.customerType != current.customerType) catalog.invalidate();
    await Future.wait([
      account.loadOrders(),
      favorites.load(authenticated: true),
      cart.load(),
      catalog.reload(refresh: true),
    ]);
    if (account.error != null ||
        favorites.error != null ||
        cart.error != null ||
        catalog.error != null)
      throw Exception('Не все данные удалось обновить');
  }

  Future<void> afterLogin() async {
    catalog.invalidate();
    favorites.reset();
    catalog.history?.switchUser(session.profile?.id);
    account.clearOrders();
    await Future.wait([
      home.load(),
      catalog.reload(),
      favorites.load(authenticated: true),
      cart.load(),
      account.loadOrders(),
    ]);
  }

  Future<void> afterLogout() async {
    catalog.invalidate();
    favorites.reset();
    catalog.history?.switchUser(null);
    account.clearOrders();
    cart.clear();
    await Future.wait([
      home.load(),
      catalog.reload(),
      favorites.load(authenticated: false),
      cart.load(),
    ]);
    account.clearOrders();
  }
}
