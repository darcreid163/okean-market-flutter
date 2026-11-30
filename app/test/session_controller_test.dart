// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:okean_market_app/core/network/api_client.dart';
import 'package:okean_market_app/core/network/api_exception.dart';
import 'package:okean_market_app/core/storage/token_store.dart';
import 'package:okean_market_app/models/user_profile.dart';
import 'package:okean_market_app/repositories/auth_repository.dart';
import 'package:okean_market_app/services/mobile_api_service.dart';
import 'package:okean_market_app/state/session_controller.dart';

class _OfflineAuthRepository extends AuthRepository {
  _OfflineAuthRepository()
    : super(
        MobileApiService(
          ApiClient(
            client: MockClient(
              (_) async => http.Response(
                '{}',
                503,
                headers: {'content-type': 'application/json; charset=utf-8'},
              ),
            ),
            tokenStore: TokenStore(),
          ),
        ),
        TokenStore(),
      );

  @override
  Future<void> logout() async => throw const ApiException('Нет связи');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'logout leaves the authenticated state even when the API fails',
    () async {
      final controller = SessionController(_OfflineAuthRepository());
      controller
        ..profile = const UserProfile(
          id: 1,
          displayName: 'Покупатель',
          email: 'buyer@example.test',
        )
        ..loading = false;

      await controller.logout();

      expect(controller.profile, isNull);
      expect(controller.authenticated, isFalse);
      expect(controller.loading, isFalse);
    },
  );
}
