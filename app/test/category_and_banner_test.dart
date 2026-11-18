// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/home_content.dart';
import 'package:okean_market_app/models/product_category.dart';

void main() {
  test('ProductCategory parses Mobile API and Store API images', () {
    final mobile = ProductCategory.fromJson({
      'id': 10,
      'name': 'Рыба &amp; морепродукты',
      'slug': 'fish',
      'image': 'https://example.test/fish.jpg',
      'count': 25,
    });
    final store = ProductCategory.fromJson({
      'id': 11,
      'name': 'Бакалея',
      'slug': 'bakaleya',
      'image': {'src': 'https://example.test/grocery.jpg'},
      'count': 17,
    });

    expect(mobile.name, 'Рыба & морепродукты');
    expect(mobile.image, 'https://example.test/fish.jpg');
    expect(store.image, 'https://example.test/grocery.jpg');
  });

  test('HomeContent parses banner carousel settings', () {
    final home = HomeContent.fromJson({
      'branding': {'name': 'Океан.Маркет'},
      'banner_settings': {
        'autoplay': true,
        'interval_seconds': 7,
        'show_indicators': false,
      },
      'banners': [
        {
          'id': 'promo',
          'title': 'Акция недели',
          'image_url': 'https://example.test/banner.jpg',
          'action_type': 'url',
          'action_value': 'https://okean.market/promo',
        },
      ],
      'quick_actions': [],
      'sections': [],
    });

    expect(home.banners.single.title, 'Акция недели');
    expect(home.bannerSettings.autoplay, isTrue);
    expect(home.bannerSettings.intervalSeconds, 7);
    expect(home.bannerSettings.showIndicators, isFalse);
  });
}
