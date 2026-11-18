// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_store.dart';
import '../core/utils/json_read.dart';
import '../models/cart.dart';
import '../models/user_profile.dart';

class StoreApiService {
  StoreApiService(this._client, this._tokenStore);

  final ApiClient _client;
  final TokenStore _tokenStore;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse(AppConfig.storeApiBase).resolve(path);
    if (query == null) return base;
    return base.replace(
      queryParameters: query.map((key, value) => MapEntry(key, '$value')),
    );
  }

  Future<Map<String, String>> _headers() async {
    final cartToken = await _tokenStore.readCartToken();
    return {
      if (cartToken != null && cartToken.isNotEmpty) 'Cart-Token': cartToken,
    };
  }

  Future<CartData> _cartRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
  }) async {
    final response = await _client.request(
      method,
      _uri(path, query),
      body: body,
      headers: await _headers(),
    );
    final token = response.headers['cart-token'];
    if (token != null && token.isNotEmpty) {
      await _tokenStore.writeCartToken(token);
    }
    if (CartData.looksLikeCart(response.data)) {
      return CartData.fromJson(readMap(response.data));
    }

    // Defensive compatibility: some WooCommerce versions/routes return only
    // the mutated line (or an empty payload). Re-read the authoritative cart
    // instead of replacing the local cart with an empty one.
    return cart();
  }

  Future<CartData> cart() async {
    final response = await _client.request(
      'GET',
      _uri('cart'),
      headers: await _headers(),
    );
    final token = response.headers['cart-token'];
    if (token != null && token.isNotEmpty) {
      await _tokenStore.writeCartToken(token);
    }
    if (!CartData.looksLikeCart(response.data)) {
      throw const FormatException(
        'WooCommerce вернул неожиданный ответ корзины.',
      );
    }
    return CartData.fromJson(readMap(response.data));
  }

  Future<CartData> addItem(int productId, int quantity) => _cartRequest(
    'POST',
    'cart/add-item',
    body: {'id': productId, 'quantity': quantity},
  );

  /// Store API applies cart line updates through `POST cart/update-item`.
  /// `PUT cart/items/{key}` returns only the changed item object in current
  /// WooCommerce versions, which used to wipe the local cart.
  Future<CartData> updateItem(String key, int quantity) => _cartRequest(
    'POST',
    'cart/update-item',
    body: {'key': key, 'quantity': quantity},
  );

  /// Store API removes lines through `POST cart/remove-item`.
  Future<CartData> removeItem(String key) =>
      _cartRequest('POST', 'cart/remove-item', body: {'key': key});

  Future<CartData> updateCustomer({
    required AddressData billing,
    required AddressData shipping,
  }) => _cartRequest(
    'POST',
    'cart/update-customer',
    body: {
      'billing_address': billing.toJson(),
      'shipping_address': shipping.toJson(includeEmail: false),
    },
  );

  Future<CartData> selectShipping(String rateId) => _cartRequest(
    'POST',
    'cart/select-shipping-rate',
    query: {'package_id': 0, 'rate_id': rateId},
  );

  Future<CheckoutResult> checkout({
    required AddressData billing,
    required AddressData shipping,
    required String paymentMethod,
    String note = '',
  }) async {
    final response = await _client.request(
      'POST',
      _uri('checkout'),
      headers: await _headers(),
      body: {
        'billing_address': billing.toJson(),
        'shipping_address': shipping.toJson(includeEmail: false),
        'customer_note': note,
        'payment_method': paymentMethod,
        'payment_data': <Map<String, dynamic>>[],
      },
    );
    final token = response.headers['cart-token'];
    if (token != null && token.isNotEmpty) {
      await _tokenStore.writeCartToken(token);
    }
    return CheckoutResult.fromJson(readMap(response.data));
  }
}
