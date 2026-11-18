// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/mobile_api_service.dart';

class AccountRepository {
  AccountRepository(this._api);
  final MobileApiService _api;

  Future<UserProfile> profile() => _api.me();
  Future<PagedOrders> orders({int page = 1}) => _api.orders(page: page);
  Future<OrderData> order(int id) => _api.order(id);
  Future<List<Product>> favorites() => _api.favorites();
  Future<void> addFavorite(int id) => _api.addFavorite(id);
  Future<void> removeFavorite(int id) => _api.removeFavorite(id);
}
