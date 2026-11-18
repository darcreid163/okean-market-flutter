// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';

class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.image,
    this.count = 0,
    this.description = '',
    this.parent = 0,
  });

  final int id;
  final String name;
  final String slug;
  final String? image;
  final int count;
  final String description;
  final int parent;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    final imageData = readMap(json['image']);
    final imageUrl = imageData.isNotEmpty
        ? readString(imageData['src'])
        : readString(json['image'], readString(json['image_url']));

    return ProductCategory(
      id: readInt(json['id']),
      name: decodeHtmlEntities(readString(json['name'])),
      slug: readString(json['slug']),
      image: imageUrl.isEmpty ? null : imageUrl,
      count: readInt(json['count']),
      description: stripHtmlText(readString(json['description'])),
      parent: readInt(json['parent']),
    );
  }
}
