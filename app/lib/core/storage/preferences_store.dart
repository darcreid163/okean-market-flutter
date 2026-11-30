// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/product.dart';

class PreferencesStore {
  PreferencesStore(this._preferences);

  static const _guestFavorites = 'okean_guest_favorites';
  final SharedPreferences _preferences;

  static Future<PreferencesStore> create() async =>
      PreferencesStore(await SharedPreferences.getInstance());

  List<Product> readGuestFavorites() {
    final values = _preferences.getStringList(_guestFavorites) ?? const [];
    return values
        .map((item) {
          try {
            return Product.fromJson(jsonDecode(item) as Map<String, dynamic>);
          } on Exception {
            return null;
          }
        })
        .whereType<Product>()
        .toList(growable: false);
  }

  Future<void> writeGuestFavorites(List<Product> products) async {
    await _preferences.setStringList(
      _guestFavorites,
      products.map((product) => jsonEncode(product.toJson())).toList(),
    );
  }
}
