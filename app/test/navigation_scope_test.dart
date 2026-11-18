// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:okean_market_app/core/app_scope.dart';
import 'package:okean_market_app/core/app_services.dart';
import 'package:okean_market_app/core/network/api_client.dart';
import 'package:okean_market_app/core/storage/preferences_store.dart';
import 'package:okean_market_app/core/storage/token_store.dart';
import 'package:okean_market_app/repositories/account_repository.dart';
import 'package:okean_market_app/repositories/auth_repository.dart';
import 'package:okean_market_app/repositories/cart_repository.dart';
import 'package:okean_market_app/repositories/catalog_repository.dart';
import 'package:okean_market_app/repositories/favorites_repository.dart';
import 'package:okean_market_app/services/mobile_api_service.dart';
import 'package:okean_market_app/services/store_api_service.dart';
import 'package:okean_market_app/state/account_controller.dart';
import 'package:okean_market_app/state/cart_controller.dart';
import 'package:okean_market_app/state/catalog_controller.dart';
import 'package:okean_market_app/state/discovery_controller.dart';
import 'package:okean_market_app/state/favorites_controller.dart';
import 'package:okean_market_app/state/home_controller.dart';
import 'package:okean_market_app/state/session_controller.dart';

void main() {
  testWidgets('AppScope remains available after Navigator push', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final tokenStore = TokenStore();
    final client = ApiClient(
      client: MockClient((_) async => throw UnimplementedError()),
      tokenStore: tokenStore,
    );
    final mobile = MobileApiService(client);
    final accountRepository = AccountRepository(mobile);
    final preferences = await PreferencesStore.create();
    final services = AppServices.forTesting(
      mobileApi: mobile,
      session: SessionController(AuthRepository(mobile, tokenStore)),
      home: HomeController(mobile),
      catalog: CatalogController(CatalogRepository(mobile)),
      discovery: DiscoveryController(mobile),
      favorites: FavoritesController(
        FavoritesRepository(accountRepository, preferences),
      ),
      cart: CartController(CartRepository(StoreApiService(client, tokenStore))),
      account: AccountController(accountRepository),
    );

    await tester.pumpWidget(
      AppScope(
        services: services,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) {
                      final same = identical(AppScope.of(context), services);
                      return Scaffold(
                        body: Text(same ? 'scope-ok' : 'scope-lost'),
                      );
                    },
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('scope-ok'), findsOneWidget);
  });
}
