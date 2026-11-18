// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../models/cart.dart';
import '../models/user_profile.dart';
import '../services/store_api_service.dart';

class CartRepository {
  CartRepository(this._api);
  final StoreApiService _api;

  Future<CartData> cart() => _api.cart();
  Future<CartData> add(int productId, int quantity) =>
      _api.addItem(productId, quantity);
  Future<CartData> update(String key, int quantity) =>
      _api.updateItem(key, quantity);
  Future<CartData> remove(String key) => _api.removeItem(key);
  Future<CartData> updateCustomer(AddressData billing, AddressData shipping) =>
      _api.updateCustomer(billing: billing, shipping: shipping);
  Future<CartData> selectShipping(String rateId) => _api.selectShipping(rateId);
  Future<CheckoutResult> checkout({
    required AddressData billing,
    required AddressData shipping,
    required String paymentMethod,
    String note = '',
  }) => _api.checkout(
    billing: billing,
    shipping: shipping,
    paymentMethod: paymentMethod,
    note: note,
  );
}
