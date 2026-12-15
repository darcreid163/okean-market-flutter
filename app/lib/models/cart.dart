// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';
import '../core/utils/money.dart';

/// Quantity rules returned by WooCommerce Store API for every cart line.
///
/// The server is authoritative: the app may hide or disable steppers, but the
/// final quantity is always validated by WooCommerce. `maximum == null` means
/// there is no upper limit (for example untracked stock).
class QuantityLimitData {
  const QuantityLimitData({
    this.minimum = 1,
    this.maximum,
    this.multipleOf = 1,
    this.editable = true,
  });

  final int minimum;
  final int? maximum;
  final int multipleOf;
  final bool editable;

  factory QuantityLimitData.fromJson(Map<String, dynamic> json) {
    final rawMaximum = readInt(json['maximum'], 0);
    return QuantityLimitData(
      minimum: readInt(json['minimum'], 1).clamp(1, 1000000),
      maximum: rawMaximum > 0 ? rawMaximum : null,
      multipleOf: readInt(json['multiple_of'], 1).clamp(1, 1000),
      editable: readBool(json['editable'], true),
    );
  }

  /// Clamps an arbitrary requested quantity to the server rules.
  int clamp(int value) {
    var next = value < minimum ? minimum : value;
    final max = maximum;
    if (max != null && next > max) next = max;
    if (multipleOf > 1) {
      final steps = ((next - minimum) / multipleOf).floor();
      next = minimum + steps * multipleOf;
    }
    return next;
  }

  bool canIncrease(int quantity) =>
      editable && (maximum == null || quantity < maximum!);

  bool canDecrease(int quantity) => editable && quantity > minimum;

  bool get bounded => maximum != null;
}

class CartItemData {
  const CartItemData({
    required this.key,
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.lineTotal = 0,
    this.image = '',
    this.sku = '',
    this.currencySymbol = AppConfig.defaultCurrencySymbol,
    this.currencyDecimals = AppConfig.defaultCurrencyDecimals,
    this.quantityLimit = const QuantityLimitData(),
  });

  final String key;
  final int id;
  final String name;
  final int quantity;
  final double price;
  final double lineTotal;
  final String image;
  final String sku;
  final String currencySymbol;
  final int currencyDecimals;
  final QuantityLimitData quantityLimit;

  bool get canIncrease => quantityLimit.canIncrease(quantity);
  bool get canDecrease => quantityLimit.canDecrease(quantity);

  factory CartItemData.fromJson(
    Map<String, dynamic> json, {
    int fallbackDecimals = AppConfig.defaultCurrencyDecimals,
    String fallbackSymbol = AppConfig.defaultCurrencySymbol,
  }) {
    final prices = readMap(json['prices']);
    final minor = readInt(prices['currency_minor_unit'], fallbackDecimals);
    final images = readList(json['images']);
    final totals = readMap(json['totals']);
    final quantity = readInt(json['quantity'], 1);
    final unitPrice = fromMinorUnits(prices['price'], minor);
    final image = images.isEmpty
        ? ''
        : readString(
            readMap(images.first)['thumbnail'],
            readString(readMap(images.first)['src']),
          );
    return CartItemData(
      key: readString(json['key']),
      id: readInt(json['id']),
      name: decodeHtmlEntities(readString(json['name'])),
      quantity: quantity,
      price: unitPrice,
      lineTotal: totals['line_total'] == null
          ? unitPrice * quantity
          : fromMinorUnits(totals['line_total'], minor),
      image: image,
      sku: readString(json['sku']),
      currencySymbol: normalizeCurrencySymbol(
        readString(prices['currency_symbol'], fallbackSymbol),
      ),
      currencyDecimals: minor,
      quantityLimit: QuantityLimitData.fromJson(
        readMap(json['quantity_limits'] ?? json['quantity_limit']),
      ),
    );
  }
}

class ShippingRateData {
  const ShippingRateData({
    required this.rateId,
    required this.name,
    required this.price,
    this.selected = false,
    this.description = '',
    this.currencyDecimals = AppConfig.defaultCurrencyDecimals,
  });

  final String rateId;
  final String name;
  final double price;
  final bool selected;
  final String description;
  final int currencyDecimals;

  factory ShippingRateData.fromJson(
    Map<String, dynamic> json, {
    int fallbackDecimals = 2,
  }) {
    final minor = readInt(json['currency_minor_unit'], fallbackDecimals);
    return ShippingRateData(
      rateId: readString(json['rate_id']),
      name: decodeHtmlEntities(readString(json['name'])),
      price: fromMinorUnits(json['price'], minor),
      selected: readBool(json['selected']),
      description: stripHtmlText(readString(json['description'])),
      currencyDecimals: minor,
    );
  }
}

class CartData {
  const CartData({
    this.items = const [],
    this.shippingRates = const [],
    this.total = 0,
    this.currencySymbol = AppConfig.defaultCurrencySymbol,
    this.currencyDecimals = AppConfig.defaultCurrencyDecimals,
    this.needsShipping = true,
    this.needsPayment = true,
    this.paymentIds,
  });

  final List<CartItemData> items;
  final List<ShippingRateData> shippingRates;
  final double total;
  final String currencySymbol;
  final int currencyDecimals;
  final bool needsShipping;
  final bool needsPayment;
  final List<String>? paymentIds;

  List<PaymentMethodOption> get methods => AppConfig.paymentMethods
      .where((method) => paymentIds?.contains(method.id) ?? true)
      .toList();

  bool accepts(String id) => methods.any((method) => method.id == id);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  /// Store API `POST /cart/update-item` returns the whole cart, while
  /// `PUT /cart/items/{key}` returns a single item. Never trust a response
  /// without an `items` array: it would silently replace the cart with an
  /// empty one and make products disappear after a quantity change.
  static bool looksLikeCart(Object? data) {
    if (data is! Map) return false;
    return data['items'] is List;
  }

  factory CartData.fromJson(Map<String, dynamic> json) {
    final totals = readMap(json['totals']);
    final minor = readInt(
      totals['currency_minor_unit'],
      AppConfig.defaultCurrencyDecimals,
    );
    final symbol = normalizeCurrencySymbol(
      readString(totals['currency_symbol'], AppConfig.defaultCurrencySymbol),
    );
    final rates = <ShippingRateData>[];
    for (final package in readList(json['shipping_rates'])) {
      for (final rate in readList(readMap(package)['shipping_rates'])) {
        rates.add(
          ShippingRateData.fromJson(readMap(rate), fallbackDecimals: minor),
        );
      }
    }
    return CartData(
      items: readList(json['items'])
          .map(
            (item) => CartItemData.fromJson(
              readMap(item),
              fallbackDecimals: minor,
              fallbackSymbol: symbol,
            ),
          )
          .toList(growable: false),
      shippingRates: rates,
      total: fromMinorUnits(totals['total_price'], minor),
      currencySymbol: symbol,
      currencyDecimals: minor,
      needsShipping: readBool(json['needs_shipping'], true),
      paymentIds: json.containsKey('payment_methods')
          ? readList(json['payment_methods']).whereType<String>().toList()
          : null,
      needsPayment: readBool(json['needs_payment'], true),
    );
  }
}

class CheckoutResult {
  const CheckoutResult({
    required this.orderId,
    required this.status,
    this.redirectUrl = '',
  });

  final int orderId;
  final String status;
  final String redirectUrl;

  factory CheckoutResult.fromJson(Map<String, dynamic> json) {
    final payment = readMap(json['payment_result']);
    return CheckoutResult(
      orderId: readInt(json['order_id']),
      status: readString(json['status']),
      redirectUrl: readString(payment['redirect_url']),
    );
  }
}
