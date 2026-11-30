// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/order.dart';

void main() {
  group('OrderData currency', () {
    test('RUB without metadata uses zero decimals and rouble symbol', () {
      final order = OrderData.fromJson({
        'id': 10,
        'number': '10',
        'status_name': 'Выполнен',
        'total': '4520',
        'currency': 'RUB',
        'items': [
          {'name': 'Нори', 'quantity': 1, 'total': '4520'},
        ],
      });

      expect(order.decimals, 0);
      expect(order.currencySymbol, '₽');
      expect(order.items.single.name, 'Нори');
    });

    test('USD defaults to two decimals and dollar symbol', () {
      final order = OrderData.fromJson({
        'id': 11,
        'number': '11',
        'total': '10.50',
        'currency': 'USD',
      });

      expect(order.decimals, 2);
      expect(order.currencySymbol, r'$');
    });

    test('explicit server metadata wins over the currency fallback', () {
      final order = OrderData.fromJson({
        'id': 12,
        'number': '12',
        'total': '1.234',
        'currency': 'RUB',
        'currency_decimals': 3,
      });

      expect(order.decimals, 3);
      expect(order.currencySymbol, '₽');
    });
  });
}
