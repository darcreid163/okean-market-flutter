// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/product.dart';

void main() {
  test('Product parses Mobile API payload', () {
    final product = Product.fromJson({
      'id': 123,
      'name': 'Нори',
      'sku': 'OM-0000123',
      'price': '999.50',
      'currency_symbol': '₽',
      'in_stock': true,
      'purchasable': true,
      'images': [
        {'src': 'https://example.test/nori.jpg', 'thumbnail': ''},
      ],
      'categories': [
        {'name': 'Суши'},
      ],
    });

    expect(product.id, 123);
    expect(product.price, 999.5);
    expect(product.inStock, isTrue);
    expect(product.categories, ['Суши']);
  });
}
