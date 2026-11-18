// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/storage/preferences_store.dart';
import '../models/product.dart';
import 'account_repository.dart';

class FavoritesRepository {
  FavoritesRepository(this._account, this._preferences);
  final AccountRepository _account;
  final PreferencesStore _preferences;

  Future<List<Product>> load({required bool authenticated}) => authenticated
      ? _account.favorites()
      : Future.value(_preferences.readGuestFavorites());

  Future<void> setFavorite(
    Product product, {
    required bool favorite,
    required bool authenticated,
    required List<Product> current,
  }) async {
    if (authenticated) {
      if (favorite) {
        await _account.addFavorite(product.id);
      } else {
        await _account.removeFavorite(product.id);
      }
      return;
    }

    final next = [...current]..removeWhere((item) => item.id == product.id);
    if (favorite) next.add(product);
    await _preferences.writeGuestFavorites(next);
  }
}
