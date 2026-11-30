// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/core/utils/html_text.dart';
import 'package:okean_market_app/models/product.dart';

void main() {
  test('decodes numeric and named HTML entities', () {
    expect(decodeHtmlEntities('Рыба &amp; соус &#8381;'), 'Рыба & соус ₽');
    expect(stripHtmlText('<p>Товар&nbsp;в наличии</p>'), 'Товар в наличии');
  });

  test('normalizes encoded WooCommerce currency symbol', () {
    final product = Product.fromJson({
      'id': 1,
      'name': 'Нори &amp; рис',
      'price': '125.00',
      'currency_symbol': '&#5351;',
      'in_stock': true,
      'purchasable': true,
      'images': [],
      'categories': [],
    });
    expect(product.currencySymbol, '₽');
    expect(product.name, 'Нори & рис');
  });
}
