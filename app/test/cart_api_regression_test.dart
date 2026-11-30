// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:okean_market_app/core/network/api_client.dart';
import 'package:okean_market_app/core/storage/token_store.dart';
import 'package:okean_market_app/models/cart.dart';
import 'package:okean_market_app/repositories/cart_repository.dart';
import 'package:okean_market_app/services/store_api_service.dart';
import 'package:okean_market_app/state/cart_controller.dart';

Map<String, dynamic> line({
  String key = 'line-1',
  int id = 1,
  String name = 'Нори',
  int quantity = 2,
  int maximum = 10,
}) => {
  'key': key,
  'id': id,
  'name': name,
  'quantity': quantity,
  'prices': {
    'price': '45000',
    'currency_minor_unit': 0,
    'currency_symbol': '₽',
  },
  'totals': {'line_total': '${45000 * quantity}'},
  'quantity_limits': {
    'minimum': 1,
    'maximum': maximum,
    'multiple_of': 1,
    'editable': true,
  },
};

Map<String, dynamic> cartPayload({
  List<Map<String, dynamic>>? items,
  int total = 135000,
}) => {
  'items': items ?? [line(), line(key: 'line-2', id: 2, name: 'Икра')],
  'totals': {
    'total_price': '$total',
    'currency_minor_unit': 0,
    'currency_symbol': '₽',
  },
  'shipping_rates': <dynamic>[],
  'needs_shipping': true,
  'needs_payment': true,
};

http.Response jsonResponse(
  Object data, {
  int status = 200,
  Map<String, String> headers = const {},
}) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json', ...headers},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<http.Request> requests;

  StoreApiService apiWith(MockClient client, [TokenStore? store]) {
    final tokenStore = store ?? TokenStore();
    return StoreApiService(
      ApiClient(client: client, tokenStore: tokenStore),
      tokenStore,
    );
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    requests = <http.Request>[];
  });

  group('Store API cart endpoints', () {
    test(
      'updateItem posts to cart/update-item and keeps the whole cart',
      () async {
        final api = apiWith(
          MockClient((request) async {
            requests.add(request);
            return jsonResponse(cartPayload(items: [line(quantity: 5)]));
          }),
        );

        final result = await api.updateItem('line-1', 5);

        expect(result.items, hasLength(1));
        expect(result.items.single.quantity, 5);
        final request = requests.single;
        expect(request.method, 'POST');
        expect(request.url.path, '/wp-json/wc/store/v1/cart/update-item');
        expect(jsonDecode(request.body), {'key': 'line-1', 'quantity': 5});
      },
    );

    test('removeItem posts to cart/remove-item', () async {
      final api = apiWith(
        MockClient((request) async {
          requests.add(request);
          return jsonResponse(cartPayload(items: []));
        }),
      );

      final result = await api.removeItem('line-1');

      expect(result.items, isEmpty);
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/wp-json/wc/store/v1/cart/remove-item');
      expect(jsonDecode(requests.single.body), {'key': 'line-1'});
    });

    test(
      'a single-item response falls back to GET cart instead of wiping it',
      () async {
        final api = apiWith(
          MockClient((request) async {
            requests.add(request);
            if (request.url.path.endsWith('/cart/update-item')) {
              // Emulates WooCommerce PUT /cart/items/{key} payload, which has
              // no `items` array. The old code replaced the cart with this.
              return jsonResponse(line(quantity: 3));
            }
            if (request.url.path.endsWith('/cart')) {
              return jsonResponse(cartPayload());
            }
            fail('Unexpected request ${request.method} ${request.url}');
          }),
        );

        final result = await api.updateItem('line-1', 3);

        expect(result.items, hasLength(2));
        expect(result.items.first.quantity, 2);
        expect(requests.map((request) => request.method), ['POST', 'GET']);
      },
    );

    test('Cart-Token from a response is sent with the next request', () async {
      final api = apiWith(
        MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/cart')) {
            return jsonResponse(
              cartPayload(),
              headers: {'cart-token': 'cart-token-1'},
            );
          }
          return jsonResponse(cartPayload());
        }),
      );

      await api.cart();
      await api.addItem(7, 2);

      final addRequest = requests.last;
      final token =
          addRequest.headers['Cart-Token'] ?? addRequest.headers['cart-token'];
      expect(token, 'cart-token-1');
    });
  });

  group('CartController', () {
    test('clamps the requested quantity to server limits', () async {
      int? sentQuantity;
      final api = apiWith(
        MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/cart')) {
            return jsonResponse(cartPayload(items: [line()]));
          }
          sentQuantity =
              (jsonDecode(request.body) as Map<String, dynamic>)['quantity']
                  as int;
          return jsonResponse(cartPayload(items: [line(quantity: 10)]));
        }),
      );
      final controller = CartController(CartRepository(api));

      await controller.load();
      final ok = await controller.update('line-1', 99);

      expect(ok, isTrue);
      expect(sentQuantity, 10);
      expect(controller.cart.items.single.quantity, 10);
    });

    test(
      'a failed update keeps the current cart and reports the error',
      () async {
        final api = apiWith(
          MockClient((request) async {
            requests.add(request);
            if (request.url.path.endsWith('/cart')) {
              return jsonResponse(cartPayload());
            }
            return jsonResponse({
              'message': 'Товара недостаточно',
            }, status: 400);
          }),
        );
        final controller = CartController(CartRepository(api));

        await controller.load();
        final ok = await controller.update('line-1', 5);

        expect(ok, isFalse);
        expect(controller.error, contains('Товара недостаточно'));
        expect(controller.cart.items, hasLength(2));
        expect(controller.mutating, isFalse);
        expect(controller.isBusy('line-1'), isFalse);
      },
    );

    test('quantity zero removes the line', () async {
      final api = apiWith(
        MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/cart')) {
            return jsonResponse(cartPayload(items: [line()]));
          }
          if (request.url.path.endsWith('/cart/remove-item')) {
            return jsonResponse(cartPayload(items: []));
          }
          fail('Unexpected request ${request.method} ${request.url}');
        }),
      );
      final controller = CartController(CartRepository(api));

      await controller.load();
      final ok = await controller.update('line-1', 0);

      expect(ok, isTrue);
      expect(controller.cart.items, isEmpty);
      expect(requests.last.url.path, '/wp-json/wc/store/v1/cart/remove-item');
    });
  });

  group('QuantityLimitData', () {
    test('clamps to minimum, maximum and multiple', () {
      const limit = QuantityLimitData(minimum: 2, maximum: 10, multipleOf: 2);

      expect(limit.clamp(0), 2);
      expect(limit.clamp(5), 4);
      expect(limit.clamp(9), 8);
      expect(limit.clamp(99), 10);
      expect(limit.canIncrease(10), isFalse);
      expect(limit.canDecrease(2), isFalse);
    });

    test('editable false blocks steppers', () {
      const limit = QuantityLimitData(editable: false);
      expect(limit.canIncrease(1), isFalse);
      expect(limit.canDecrease(5), isFalse);
    });
  });

  group('CartData.looksLikeCart', () {
    test('accepts a cart and rejects a single line object', () {
      expect(CartData.looksLikeCart(cartPayload()), isTrue);
      expect(CartData.looksLikeCart(line()), isFalse);
      expect(CartData.looksLikeCart(null), isFalse);
      expect(CartData.looksLikeCart({'items': 'nope'}), isFalse);
    });
  });

  group('ShippingRateData', () {
    test('inherits the cart currency precision when the rate omits it', () {
      final cart = CartData.fromJson({
        'items': <dynamic>[],
        'totals': {
          'total_price': '0',
          'currency_minor_unit': 0,
          'currency_symbol': '₽',
        },
        'shipping_rates': [
          {
            'shipping_rates': [
              {
                'rate_id': 'flat_rate:1',
                'name': 'Доставка',
                'price': '500',
                'selected': true,
              },
            ],
          },
        ],
      });

      expect(cart.shippingRates.single.price, 500);
      expect(cart.shippingRates.single.currencyDecimals, 0);
    });
  });
}
