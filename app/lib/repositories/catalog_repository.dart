// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../models/product.dart';
import '../models/product_category.dart';
import '../services/mobile_api_service.dart';

class CatalogRepository {
  CatalogRepository(this._api);
  final MobileApiService _api;

  Future<List<ProductCategory>> categories() => _api.categories();
  Future<PagedProducts> products({
    int page = 1,
    String search = '',
    String category = '',
    String brand = '',
  }) => _api.products(
    page: page,
    search: search,
    category: category,
    brand: brand,
  );
  Future<Product> product(int id) => _api.product(id);
}
