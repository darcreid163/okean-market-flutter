// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

class PaymentMethodOption {
  const PaymentMethodOption({required this.id, required this.title});

  final String id;
  final String title;
}

abstract final class AppConfig {
  static const String siteUrl = 'https://okean.market';
  static const String mobileApiBase = '$siteUrl/wp-json/okean-mobile/v1/';
  static const String storeApiBase = '$siteUrl/wp-json/wc/store/v1/';
  static const String deviceName = 'Океан.Маркет Flutter';
  static const int catalogPageSize = 20;

  /// Fallback display settings when an endpoint does not return currency
  /// metadata. The store operates in RUB; other currencies always come from
  /// the API and override these values.
  static const String defaultCurrencySymbol = '₽';
  static const int defaultCurrencyDecimals = 0;

  static int currencyDecimalsFor(String currencyCode) =>
      switch (currencyCode.toUpperCase()) {
        'RUB' || 'JPY' || 'KRW' || 'VND' || 'CLP' => 0,
        _ => 2,
      };

  // Оставляйте только реально включённые в WooCommerce способы.
  static const List<PaymentMethodOption> paymentMethods = [
    PaymentMethodOption(id: 'cod', title: 'Оплата при получении'),
    PaymentMethodOption(id: 'bacs', title: 'Банковский перевод'),
    PaymentMethodOption(id: 'okean_invoice', title: 'Оплата по счёту'),
  ];
}
