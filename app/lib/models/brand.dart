// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';

class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.slug,
    this.count = 0,
    this.image = '',
    this.description = '',
    this.taxonomy = '',
  });

  final int id;
  final String name;
  final String slug;
  final int count;
  final String image;
  final String description;
  final String taxonomy;

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: readInt(json['id']),
    name: decodeHtmlEntities(readString(json['name'])),
    slug: readString(json['slug']),
    count: readInt(json['count']),
    image: readString(json['image']),
    description: stripHtmlText(readString(json['description'])),
    taxonomy: readString(json['taxonomy']),
  );
}
