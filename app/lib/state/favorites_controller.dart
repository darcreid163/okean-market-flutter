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
  String? error;

  bool contains(int productId) => items.any((item) => item.id == productId);

  Future<void> load({required bool authenticated}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.load(authenticated: authenticated);
    } on Exception catch (exception) {
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> toggle(Product product, {required bool authenticated}) async {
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
      items = previous;
      error = exception.toString();
      notifyListeners();
    }
  }
}
