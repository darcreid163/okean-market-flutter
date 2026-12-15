// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/pagination.dart';
import '../services/mobile_api_service.dart';
import 'shop_history.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../repositories/catalog_repository.dart';

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository, {this.history});
  final ShopHistory? history;
  double? minPrice;
  double? maxPrice;
  final _pages = <(String, String, String, int), (DateTime, PagedProducts)>{};
  int _generation = 0;
  void resetFilters() {
    onlyStock = false;
    saleOnly = false;
    sort = 0;
    minPrice = null;
    maxPrice = null;
  }

  void invalidate() {
    _generation++;
    _requestId++;
    _pages.clear();
    products = [];
    pagination = const Pagination();
    onlyStock = false;
    saleOnly = false;
    sort = 0;
    minPrice = null;
    maxPrice = null;
    selectedCategory = '';
    selectedBrand = '';
    search = '';
    loading = false;
    loadingMore = false;
    notifyListeners();
  }

  Future<PagedProducts> _page(int number, {bool refresh = false}) async {
    final key = (search, selectedCategory, selectedBrand, number);
    final cached = _pages[key];
    final now = DateTime.now();
    if (!refresh &&
        cached != null &&
        now.difference(cached.$1) < const Duration(seconds: 60))
      return cached.$2;
    final version = _generation;
    final data = await _repository.products(
      page: number,
      search: search,
      category: selectedCategory,
      brand: selectedBrand,
    );
    if (version == _generation && data.pagination.page == number) {
      if (_pages.length >= 20) _pages.remove(_pages.keys.first);
      _pages[key] = (now, data);
    }
    return data;
  }

  Future<void> range(double? low, double? high, String brand) async {
    minPrice = low;
    maxPrice = high;
    if (brand != selectedBrand) {
      await reload(brand: brand);
    } else {
      await configure();
    }
  }

  final CatalogRepository _repository;

  List<ProductCategory> categories = const [];
  List<Product> products = const [];
  Pagination pagination = const Pagination();
  String selectedCategory = '';
  String selectedBrand = '';
  String search = '';
  bool loading = false;
  bool loadingMore = false;
  bool categoriesLoading = false;
  String? error;
  String? loadMoreError;
  String? categoriesError;

  bool onlyStock = false;
  bool saleOnly = false;
  int sort = 0;
  bool get filtered =>
      onlyStock ||
      saleOnly ||
      sort != 0 ||
      minPrice != null ||
      maxPrice != null;
  List<Product> get visible {
    final out = products
        .where(
          (p) =>
              (!onlyStock || p.inStock) &&
              (!saleOnly || p.onSale) &&
              (minPrice == null || p.price >= minPrice!) &&
              (maxPrice == null || p.price <= maxPrice!),
        )
        .toList();
    if (sort != 0)
      out.sort((a, b) {
        final result = switch (sort) {
          1 => a.price.compareTo(b.price),
          2 => b.price.compareTo(a.price),
          _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        };
        return result != 0 ? result : a.id.compareTo(b.id);
      });
    return out;
  }

  Future<void> configure({bool? stock, bool? sale, int? order}) async {
    onlyStock = stock ?? onlyStock;
    saleOnly = sale ?? saleOnly;
    sort = order ?? sort;
    notifyListeners();
    if (!loading && !loadingMore) await _complete(_requestId);
  }

  Future<void> _complete(int ticket) async {
    while (ticket == _requestId &&
        filtered &&
        !loading &&
        !loadingMore &&
        pagination.page < pagination.totalPages) {
      final previous = pagination.page;
      await loadMore();
      if (loadMoreError != null || previous >= pagination.page) break;
    }
  }

  /// Increments on every reload. Responses belonging to an older query are
  /// discarded so a slow request cannot overwrite newer search results.
  int _requestId = 0;

  Future<void> initialize() async {
    await Future.wait([loadCategories(), reload()]);
  }

  Future<void> loadCategories() async {
    categoriesLoading = true;
    categoriesError = null;
    notifyListeners();
    try {
      categories = await _repository.categories();
      if (categories.isEmpty) {
        categoriesError = 'Сервер вернул пустой список категорий.';
      }
    } on Exception catch (exception) {
      categoriesError = exception.toString();
    } finally {
      categoriesLoading = false;
      notifyListeners();
    }
  }

  Future<void> reload({
    String? query,
    String? category,
    String? brand,
    bool refresh = false,
  }) async {
    if (refresh) {
      _generation++;
      _pages.clear();
    }
    if (query != null) search = query.trim();
    if (category != null) {
      selectedCategory = category;
    }
    if (brand != null) {
      selectedBrand = brand;
    }
    final requestId = ++_requestId;
    loading = true;
    loadingMore = false;
    error = null;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await _page(1, refresh: refresh);
      if (requestId != _requestId) return;
      products = page.items;
      pagination = page.pagination;
    } on Exception catch (exception) {
      if (requestId != _requestId) return;
      error = exception.toString();
    } finally {
      if (requestId == _requestId) {
        loading = false;
        notifyListeners();
      }
    }
    if (error == null) await _complete(requestId);
  }

  Future<void> loadMore() async {
    if (loading || loadingMore || pagination.page >= pagination.totalPages) {
      return;
    }
    final requestId = _requestId;
    loadingMore = true;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await _page(pagination.page + 1);
      if (requestId != _requestId) return;
      final existing = products.map((item) => item.id).toSet();
      products = [
        ...products,
        ...page.items.where((item) => !existing.contains(item.id)),
      ];
      pagination = page.pagination;
    } on Exception catch (exception) {
      if (requestId != _requestId) return;
      loadMoreError = exception.toString();
    } finally {
      if (requestId == _requestId) {
        loadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<Product> details(int id) => _repository.product(id);
}
