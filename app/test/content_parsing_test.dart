// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/assistant_data.dart';
import 'package:okean_market_app/models/blog_post.dart';
import 'package:okean_market_app/models/brand.dart';

void main() {
  test('parses brand and blog payloads', () {
    final brand = Brand.fromJson({
      'id': 2,
      'name': 'Тай &amp; Шеф',
      'slug': 'thai-chef',
      'count': 15,
    });
    final post = BlogPostData.fromJson({
      'id': 3,
      'title': 'Доставка &amp; оплата',
      'excerpt': '<p>Полезная статья</p>',
      'content': '<p>Подробный текст</p>',
    });
    expect(brand.name, 'Тай & Шеф');
    expect(post.title, 'Доставка & оплата');
    expect(post.content, 'Подробный текст');
  });

  test('parses assistant response', () {
    final response = AssistantResponseData.fromJson({
      'answer': 'Нашёл &amp; проверил',
      'session_id': 'abc',
      'products': [],
      'contacts': [],
      'actions': [],
    });
    expect(response.answer, 'Нашёл & проверил');
    expect(response.sessionId, 'abc');
  });
}
