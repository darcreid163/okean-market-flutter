// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/storage/token_store.dart';
import '../models/user_profile.dart';
import '../services/mobile_api_service.dart';

class AuthRepository {
  AuthRepository(this._api, this._tokenStore);
  final MobileApiService _api;
  final TokenStore _tokenStore;

  Future<UserProfile> login(String login, String password) async {
    final result = await _api.login(login, password);
    await _tokenStore.writeAccessToken(result.token);
    return _api.me();
  }

  Future<UserProfile> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final result = await _api.register(
      RegisterRequest(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
      ),
    );
    await _tokenStore.writeAccessToken(result.token);
    return _api.me();
  }

  Future<UserProfile?> restore() async {
    final token = await _tokenStore.readAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      return await _api.me();
    } on Exception {
      await _tokenStore.clearAccessToken();
      // Do not keep a cart that belonged to the expired session. Otherwise the
      // next guest session could see the previous user's cart.
      await _tokenStore.clearCartToken();
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } finally {
      await _tokenStore.clearAccessToken();
      // The WooCommerce cart is bound to the Cart-Token. Keeping it after
      // logout would expose the previous user's cart to the next session.
      await _tokenStore.clearCartToken();
    }
  }
}
