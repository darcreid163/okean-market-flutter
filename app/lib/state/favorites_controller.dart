// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../repositories/favorites_repository.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController(this._repository);
  final FavoritesRepository _repository;

  List<Product> items = const [];
  bool loading = false;
  int _revision = 0;

  void reset() {
    _revision++;
    items = const [];
    loading = false;
    error = null;
    notifyListeners();
  }

  String? error;

  bool contains(int productId) => items.any((item) => item.id == productId);

  Future<void> load({required bool authenticated}) async {
    final revision = ++_revision;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final next = await _repository.load(authenticated: authenticated);
      if (revision == _revision) items = next;
    } on Exception catch (exception) {
      if (revision == _revision) error = exception.toString();
    } finally {
      if (revision == _revision) loading = false;
      notifyListeners();
    }
  }

  Future<void> toggle(Product product, {required bool authenticated}) async {
    if (loading) return;
    final revision = ++_revision;
    final favorite = !contains(product.id);
    final previous = items;
    items = favorite
        ? [...items, product]
        : items.where((item) => item.id != product.id).toList();
    notifyListeners();
    try {
      await _repository.setFavorite(
        product,
        favorite: favorite,
        authenticated: authenticated,
        current: previous,
      );
    } on Exception catch (exception) {
      if (revision != _revision) return;
      items = previous;
      if (revision == _revision) error = exception.toString();
      notifyListeners();
    }
  }
}
