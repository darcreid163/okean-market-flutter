// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:okean_market_app/core/network/api_client.dart';
import 'package:okean_market_app/core/storage/token_store.dart';
import 'package:okean_market_app/repositories/catalog_repository.dart';
import 'package:okean_market_app/services/mobile_api_service.dart';
import 'package:okean_market_app/state/catalog_controller.dart';

Map<String, dynamic> product(int id, [String? name]) => {
  'id': id,
  'name': name ?? 'Товар $id',
  'price': '100',
  'currency_symbol': '₽',
  'currency_decimals': 0,
  'in_stock': true,
  'purchasable': true,
};

Map<String, dynamic> page(
  List<Map<String, dynamic>> items, {
  required int number,
  required int totalPages,
}) => {
  'items': items,
  'pagination': {
    'page': number,
    'per_page': 20,
    'total': 40,
    'total_pages': totalPages,
  },
};

http.Response jsonResponse(Object data, {int status = 200}) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json'},
);

CatalogController controllerWith(MockClient client) {
  final tokenStore = TokenStore();
  final api = MobileApiService(
    ApiClient(client: client, tokenStore: tokenStore),
  );
  return CatalogController(CatalogRepository(api));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('loadMore reports an error and keeps the loaded products', () async {
    var failSecondPage = true;
    final controller = controllerWith(
      MockClient((request) async {
        final number = int.parse(request.url.queryParameters['page'] ?? '1');
        if (number == 1) {
          return jsonResponse(
            page([product(1), product(2)], number: 1, totalPages: 2),
          );
        }
        if (failSecondPage) {
          return jsonResponse({'message': 'Временная ошибка'}, status: 500);
        }
        return jsonResponse(
          page([product(2), product(3)], number: 2, totalPages: 2),
        );
      }),
    );

    await controller.reload();
    expect(controller.products, hasLength(2));

    await controller.loadMore();
    expect(controller.loadingMore, isFalse);
    expect(controller.loadMoreError, contains('Временная ошибка'));
    expect(controller.products, hasLength(2));

    failSecondPage = false;
    await controller.loadMore();
    expect(controller.loadMoreError, isNull);
    expect(controller.products.map((item) => item.id), [1, 2, 3]);
  });

  test('a slow older reload cannot overwrite newer search results', () async {
    final slow = Completer<http.Response>();
    final controller = controllerWith(
      MockClient((request) async {
        if (request.url.queryParameters['search'] == 'slow') {
          return slow.future;
        }
        return jsonResponse(
          page([product(99, 'Быстрый результат')], number: 1, totalPages: 1),
        );
      }),
    );

    final older = controller.reload(query: 'slow');
    final newer = controller.reload(query: 'fast');
    await newer;

    slow.complete(
      jsonResponse(
        page([product(1, 'Устаревший результат')], number: 1, totalPages: 1),
      ),
    );
    await older;

    expect(controller.search, 'fast');
    expect(controller.products.single.id, 99);
    expect(controller.loading, isFalse);
  });

  test('sorting spans pages and combines with stock filters', () async {
    final catalog = controllerWith(
      MockClient((request) async {
        final n = int.parse(request.url.queryParameters['page']!);
        return jsonResponse(
          page(
            n == 1
                ? [product(1)]
                : [
                    {...product(2), 'price': '12'},
                    {...product(3), 'price': '5', 'in_stock': false},
                  ],
            number: n,
            totalPages: 2,
          ),
        );
      }),
    );
    await catalog.reload();
    await catalog.configure(stock: true, order: 1);
    expect(catalog.visible.map((p) => p.id), [2, 1]);
    await catalog.configure(stock: false, order: 2);
    expect(catalog.visible.map((p) => p.id), [1, 2, 3]);
  });

  test('cache is isolated by brand, range and account switch', () async {
    var calls = 0;
    final catalog = controllerWith(
      MockClient((request) async {
        calls++;
        return jsonResponse(
          page(
            [
              product(1),
              {...product(2), 'price': '50'},
            ],
            number: 1,
            totalPages: 1,
          ),
        );
      }),
    );
    await catalog.reload(category: 'fish');
    await catalog.reload(category: 'fish');
    expect(calls, 1);
    await catalog.range(20, 50, 'sea');
    expect(catalog.selectedCategory, 'fish');
    expect(catalog.visible.single.id, 2);
    expect(calls, 2);
    await catalog.reload(refresh: true);
    expect(calls, 3);
    catalog.invalidate();
    expect(catalog.products, isEmpty);
    await catalog.reload(category: 'fish', brand: 'sea');
    expect(calls, 4);
  });
}
