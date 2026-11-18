// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/core/utils/money.dart';

void main() {
  test('formats Russian money', () {
    expect(formatMoney(12345.5), '12 345,50 ₽');
  });

  test('formats rouble prices without decimals', () {
    expect(formatMoney(452, decimals: 0), '452 ₽');
    expect(formatMoney(45200, decimals: 0), '45 200 ₽');
  });

  test('formats other currencies with their own symbol', () {
    expect(formatMoney(1234.5, symbol: r'$', decimals: 2), r'1 234,50 $');
  });

  test('clamps unsafe decimals', () {
    expect(formatMoney(1.234567, decimals: 9), '1,2346 ₽');
  });

  test('converts minor units', () {
    expect(fromMinorUnits('8256', 2), 82.56);
  });

  test('reads Store API price objects', () {
    expect(
      priceFromStorePrices({
        'price': '45200',
        'currency_minor_unit': 2,
      }, 'price'),
      452,
    );
  });
}
