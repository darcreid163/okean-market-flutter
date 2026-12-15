import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/cart.dart';
import 'package:okean_market_app/models/user_profile.dart';
import 'package:okean_market_app/repositories/cart_repository.dart';
import 'package:okean_market_app/state/cart_controller.dart';

class _Orders extends Fake implements CartRepository {
  int calls = 0;
  final response = Completer<CheckoutResult>();

  @override
  Future<CartData> cart() async => const CartData();

  @override
  Future<CheckoutResult> checkout({
    required AddressData billing,
    required AddressData shipping,
    required String paymentMethod,
    String note = '',
  }) {
    calls++;
    return response.future;
  }
}

void main() {
  late _Orders orders;
  late CartController controller;

  setUp(() {
    orders = _Orders();
    controller = CartController(orders)
      ..cart = CartData.fromJson({
        'items': [
          {'id': 42, 'quantity': 1},
        ],
        'payment_methods': ['cod', 'unsupported'],
      });
  });

  Future<CheckoutResult> submit([String method = 'cod']) => controller.checkout(
    billing: const AddressData(),
    shipping: const AddressData(),
    paymentMethod: method,
  );

  test('double tap sends one order and clears the cart', () async {
    final first = submit();
    expect(controller.busy, isTrue);
    await expectLater(submit(), throwsException);
    orders.response.complete(const CheckoutResult(orderId: 7, status: 'ok'));
    expect((await first).orderId, 7);
    expect(orders.calls, 1);
    expect(controller.busy, isFalse);
    expect(controller.cart.isEmpty, isTrue);
    await expectLater(submit(), throwsException);
    expect(orders.calls, 1);
  });

  test('server restrictions and empty lists are respected', () async {
    expect(controller.cart.methods.single.id, 'cod');
    await expectLater(submit('bacs'), throwsException);
    expect(orders.calls, 0);
    expect(controller.busy, isFalse);
    expect(CartData.fromJson({'payment_methods': []}).methods, isEmpty);
    expect(CartData.fromJson({}).accepts('cod'), isTrue);
  });

  test('logout cancels queued checkout', () async {
    final first = submit();
    controller.clear();
    await expectLater(first, throwsException);
    expect(orders.calls, 0);
    expect(controller.error, isNull);
  });

  test('invalid order number does not report success', () async {
    orders.response.complete(const CheckoutResult(orderId: 0, status: ''));
    await expectLater(submit(), throwsException);
    expect(controller.busy, isFalse);
    expect(controller.cart.isEmpty, isFalse);
  });
}
