// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:okean_market_app/core/network/api_client.dart';
import 'package:okean_market_app/core/storage/token_store.dart';
import 'package:okean_market_app/repositories/auth_repository.dart';
import 'package:okean_market_app/services/mobile_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'okean_access_token': 'access-token',
      'okean_cart_token': 'cart-token',
    });
  });

  AuthRepository repositoryWith(http.Client client, TokenStore store) =>
      AuthRepository(
        MobileApiService(ApiClient(client: client, tokenStore: store)),
        store,
      );

  test('logout clears the access token and the cart token', () async {
    final store = TokenStore();
    final repository = repositoryWith(
      MockClient(
        (_) async => http.Response(
          '{}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
      store,
    );

    await repository.logout();

    expect(await store.readAccessToken(), isNull);
    expect(await store.readCartToken(), isNull);
  });

  test('logout clears local tokens even when the API call fails', () async {
    final store = TokenStore();
    final repository = repositoryWith(
      MockClient(
        (_) async => http.Response(
          '{"message":"Сервер недоступен"}',
          500,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
      store,
    );

    await expectLater(repository.logout(), throwsA(isA<Exception>()));

    expect(await store.readAccessToken(), isNull);
    expect(await store.readCartToken(), isNull);
  });

  test('an expired session also clears the cart token', () async {
    final store = TokenStore();
    final repository = repositoryWith(
      MockClient(
        (_) async => http.Response(
          '{"message":"Недействительный токен"}',
          401,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
      store,
    );

    final profile = await repository.restore();

    expect(profile, isNull);
    expect(await store.readAccessToken(), isNull);
    expect(await store.readCartToken(), isNull);
  });
}
