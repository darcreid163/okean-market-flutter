// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';

class OrderItemData {
  const OrderItemData({
    required this.name,
    required this.quantity,
    required this.total,
    this.sku = '',
    this.image = '',
    this.productId = 0,
    this.variationId = 0,
  });

  final String name;
  final String sku;
  final int quantity;
  final double total;
  final String image;
  final int productId;
  final int variationId;

  factory OrderItemData.fromJson(Map<String, dynamic> json) => OrderItemData(
    name: decodeHtmlEntities(readString(json['name'])),
    sku: readString(json['sku']),
    quantity: readInt(json['quantity']),
    total: readDouble(json['total']),
    image: readString(json['image']),
    productId: readInt(json['product_id']),
    variationId: readInt(json['variation_id']),
  );
}

class OrderData {
  const OrderData({
    required this.id,
    required this.number,
    required this.statusName,
    required this.total,
    required this.currency,
    this.currencyDecimals,
    this.dateCreated,
    this.paymentTitle = '',
    this.shippingMethod = '',
    this.routeTitle = '',
    this.items = const [],
  });

  final int id;
  final String number;
  final String statusName;
  final double total;
  final String currency;
  final int? currencyDecimals;
  final DateTime? dateCreated;
  final String paymentTitle;
  final String shippingMethod;
  final String routeTitle;
  final List<OrderItemData> items;

  /// Order endpoints do not always expose currency metadata. Prefer the
  /// server-provided precision and fall back to the known currency rules.
  int get decimals =>
      currencyDecimals ?? AppConfig.currencyDecimalsFor(currency);

  String get currencySymbol => switch (currency.toUpperCase()) {
    'RUB' => '₽',
    'USD' => r'$',
    'EUR' => '€',
    'KZT' => '₸',
    'BYN' => 'Br',
    _ => currency,
  };

  factory OrderData.fromJson(Map<String, dynamic> json) {
    final route = readMap(json['route']);
    return OrderData(
      id: readInt(json['id']),
      number: decodeHtmlEntities(readString(json['number'])),
      statusName: decodeHtmlEntities(readString(json['status_name'])),
      total: readDouble(json['total']),
      currency: readString(json['currency'], 'RUB'),
      currencyDecimals: json.containsKey('currency_decimals')
          ? readInt(json['currency_decimals'])
          : (json.containsKey('currency_minor_unit')
                ? readInt(json['currency_minor_unit'])
                : null),
      dateCreated: DateTime.tryParse(readString(json['date_created'])),
      paymentTitle: decodeHtmlEntities(readString(json['payment_title'])),
      shippingMethod: decodeHtmlEntities(readString(json['shipping_method'])),
      routeTitle: decodeHtmlEntities(readString(route['title'])),
      items: readList(json['items'])
          .map((item) => OrderItemData.fromJson(readMap(item)))
          .toList(growable: false),
    );
  }
}
