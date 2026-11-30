// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'okean_access_token';
  static const _cartKey = 'okean_cart_token';

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);
  Future<void> writeAccessToken(String token) =>
      _storage.write(key: _accessKey, value: token);
  Future<void> clearAccessToken() => _storage.delete(key: _accessKey);

  Future<String?> readCartToken() => _storage.read(key: _cartKey);
  Future<void> writeCartToken(String token) =>
      _storage.write(key: _cartKey, value: token);
  Future<void> clearCartToken() => _storage.delete(key: _cartKey);
}
