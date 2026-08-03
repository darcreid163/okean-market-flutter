// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:http/http.dart' as http;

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
import '../state/favorites_controller.dart';
import '../state/home_controller.dart';
import '../state/session_controller.dart';
import 'network/api_client.dart';
import 'storage/preferences_store.dart';
import 'storage/token_store.dart';

class AppServices {
  AppServices._({
    required this.mobileApi,
    required this.session,
    required this.home,
    required this.catalog,
    required this.favorites,
    required this.cart,
    required this.account,
  });

  final MobileApiService mobileApi;
  final SessionController session;
  final HomeController home;
  final CatalogController catalog;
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

    final services = AppServices._(
      mobileApi: mobileApi,
      session: SessionController(AuthRepository(mobileApi, tokenStore)),
      home: HomeController(mobileApi),
      catalog: CatalogController(CatalogRepository(mobileApi)),
      favorites: FavoritesController(
        FavoritesRepository(accountRepository, preferences),
      ),
      cart: CartController(CartRepository(storeApi)),
      account: AccountController(accountRepository),
    );

    await services.session.restore();
    await Future.wait([
      services.home.load(),
      services.catalog.initialize(),
      services.favorites.load(authenticated: services.session.authenticated),
      services.cart.load(),
    ]);
    return services;
  }

  Future<void> afterLogin() async {
    await Future.wait([
      home.load(),
      favorites.load(authenticated: true),
      cart.load(),
      account.loadOrders(),
    ]);
  }

  Future<void> afterLogout() async {
    await Future.wait([
      home.load(),
      favorites.load(authenticated: false),
      cart.load(),
    ]);
    account.clearOrders();
  }
}
