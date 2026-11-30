// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

/// Formats a major-unit amount using the store currency settings.
///
/// WooCommerce returns a different `currency_minor_unit` per currency:
/// RUB uses 0 decimals, USD/EUR use 2. Always pass the value returned by the
/// API instead of relying on the default, otherwise prices are shown as
/// `452,00 ₽` instead of `452 ₽`.
String formatMoney(num value, {String symbol = '₽', int decimals = 2}) {
  final safeDecimals = decimals.clamp(0, 4);
  final fixed = value.toStringAsFixed(safeDecimals);
  final parts = fixed.split('.');
  final digits = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(' ');
    }
  }
  final fraction = safeDecimals > 0 && parts.length > 1 ? ',${parts[1]}' : '';
  return '${buffer.toString()}$fraction $symbol';
}

/// Parses a WooCommerce Store API price object.
///
/// Store API returns integer strings in minor units, for example `"45200"`
/// with `currency_minor_unit: 2` means 452.00. The helper keeps every model
/// consistent and covers malformed or missing values safely.
double priceFromStorePrices(Map<String, dynamic> prices, String key) {
  final minorUnit = int.tryParse('${prices['currency_minor_unit'] ?? 2}') ?? 2;
  final raw = prices[key];
  if (raw == null) return 0;
  return fromMinorUnits(raw, minorUnit);
}

double fromMinorUnits(Object? value, int minorUnit) {
  final raw = double.tryParse(value?.toString() ?? '') ?? 0;
  var divisor = 1.0;
  for (var i = 0; i < minorUnit; i++) {
    divisor *= 10;
  }
  return raw / divisor;
}
