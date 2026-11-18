// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';

class BlogPostData {
  const BlogPostData({
    required this.id,
    required this.title,
    this.excerpt = '',
    this.content = '',
    this.image = '',
    this.url = '',
    this.author = '',
    this.date,
    this.categories = const [],
  });

  final int id;
  final String title;
  final String excerpt;
  final String content;
  final String image;
  final String url;
  final String author;
  final DateTime? date;
  final List<String> categories;

  factory BlogPostData.fromJson(Map<String, dynamic> json) => BlogPostData(
    id: readInt(json['id']),
    title: decodeHtmlEntities(readString(json['title'])),
    excerpt: stripHtmlText(readString(json['excerpt'])),
    content: stripHtmlText(readString(json['content'])),
    image: readString(json['image']),
    url: readString(json['url']),
    author: decodeHtmlEntities(readString(json['author'])),
    date: DateTime.tryParse(readString(json['date'])),
    categories: readList(json['categories'])
        .map((item) => decodeHtmlEntities(readString(item)))
        .where((item) => item.isNotEmpty)
        .toList(growable: false),
  );
}
