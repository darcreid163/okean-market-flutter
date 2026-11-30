// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/pagination.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../repositories/catalog_repository.dart';

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);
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

  Future<void> reload({String? query, String? category, String? brand}) async {
    if (query != null) search = query.trim();
    if (category != null) {
      selectedCategory = category;
      if (category.isNotEmpty) selectedBrand = '';
    }
    if (brand != null) {
      selectedBrand = brand;
      if (brand.isNotEmpty) selectedCategory = '';
    }
    final requestId = ++_requestId;
    loading = true;
    loadingMore = false;
    error = null;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await _repository.products(
        search: search,
        category: selectedCategory,
        brand: selectedBrand,
      );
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
      final page = await _repository.products(
        page: pagination.page + 1,
        search: search,
        category: selectedCategory,
        brand: selectedBrand,
      );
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
