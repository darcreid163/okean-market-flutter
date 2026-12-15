// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';
import 'packing.dart';

class ProductImage {
  const ProductImage({required this.src, this.thumbnail = '', this.alt = ''});

  final String src;
  final String thumbnail;
  final String alt;

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
    src: readString(json['src']),
    thumbnail: readString(json['thumbnail']),
    alt: readString(json['alt']),
  );

  Map<String, dynamic> toJson() => {
    'src': src,
    'thumbnail': thumbnail,
    'alt': alt,
  };
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currencySymbol,
    this.currencyDecimals = AppConfig.defaultCurrencyDecimals,
    this.packing,
    this.sku = '',
    this.type = 'simple',
    this.regularPrice,
    this.salePrice,
    this.inStock = false,
    this.purchasable = false,
    this.onSale = false,
    this.stockQuantity,
    this.images = const [],
    this.categories = const [],
    this.brands = const [],
    this.shortDescription = '',
    this.description = '',
  });

  final int id;
  final String name;
  final Packing? packing;
  final String sku;
  final String type;
  final double price;
  final double? regularPrice;
  final double? salePrice;
  final String currencySymbol;
  final int currencyDecimals;
  final bool inStock;
  final bool purchasable;
  final bool onSale;
  final num? stockQuantity;
  final List<ProductImage> images;
  final List<String> categories;
  final List<String> brands;
  final String shortDescription;
  final String description;

  String? get imageUrl => images.isEmpty
      ? null
      : (images.first.thumbnail.isNotEmpty
            ? images.first.thumbnail
            : images.first.src);

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = readList(json['images'])
        .map((item) => ProductImage.fromJson(readMap(item)))
        .where((item) => item.src.isNotEmpty)
        .toList(growable: false);
    final categories = readList(json['categories'])
        .map((item) => decodeHtmlEntities(readString(readMap(item)['name'])))
        .where((item) => item.isNotEmpty)
        .toList(growable: false);

    final brands = readList(json['brands'])
        .map((item) => decodeHtmlEntities(readString(readMap(item)['name'])))
        .where((item) => item.isNotEmpty)
        .toList(growable: false);

    return Product(
      id: readInt(json['id']),
      name: decodeHtmlEntities(readString(json['name'])),
      packing: Packing.parse(readString(json['name']), json),
      sku: readString(json['sku']),
      type: readString(json['type'], 'simple'),
      price: readDouble(json['price']),
      regularPrice: json['regular_price'] == null
          ? null
          : readDouble(json['regular_price']),
      salePrice: json['sale_price'] == null
          ? null
          : readDouble(json['sale_price']),
      currencySymbol: normalizeCurrencySymbol(
        readString(json['currency_symbol'], '₽'),
      ),
      currencyDecimals: readInt(
        json['currency_decimals'],
        readInt(json['currency_minor_unit'], AppConfig.defaultCurrencyDecimals),
      ),
      inStock: readBool(json['in_stock']),
      purchasable: readBool(json['purchasable']),
      onSale: readBool(json['on_sale']),
      stockQuantity: _readStockQuantity(json['stock_quantity']),
      images: images,
      categories: categories,
      brands: brands,
      shortDescription: stripHtml(readString(json['short_description'])),
      description: stripHtml(readString(json['description'])),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (packing != null) ...{'weight': packing!.grams, 'weight_unit': 'g'},
    'sku': sku,
    'type': type,
    'price': price,
    'regular_price': regularPrice,
    'sale_price': salePrice,
    'currency_symbol': currencySymbol,
    'currency_decimals': currencyDecimals,
    'in_stock': inStock,
    'purchasable': purchasable,
    'on_sale': onSale,
    'stock_quantity': stockQuantity,
    'images': images.map((item) => item.toJson()).toList(),
    'categories': categories.map((name) => {'name': name}).toList(),
    'brands': brands.map((name) => {'name': name}).toList(),
    'short_description': shortDescription,
    'description': description,
  };
}

/// WooCommerce may return stock quantity as an int, a numeric string or
/// `null` (when stock management is disabled). Never cast blindly.
num? _readStockQuantity(Object? value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}
