import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/cart.dart';
import 'package:okean_market_app/models/product.dart';
import 'package:okean_market_app/repositories/cart_repository.dart';
import 'package:okean_market_app/state/cart_controller.dart';
import 'package:okean_market_app/widgets/buy_control.dart';

class _Basket extends Fake implements CartRepository {
  CartData snapshot(int quantity) => CartData(
    items: [
      CartItemData(
        key: 'fish',
        id: 8,
        name: 'Филе',
        quantity: quantity,
        price: 250,
        quantityLimit: const QuantityLimitData(maximum: 5, multipleOf: 2),
      ),
    ],
  );

  @override
  Future<CartData> update(String key, int quantity) async => snapshot(quantity);

  @override
  Future<CartData> remove(String key) async => const CartData();
}

void main() {
  testWidgets('quantity uses server step, limit and removal', (tester) async {
    final basket = _Basket();
    final cart = CartController(basket)..cart = basket.snapshot(3);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 110,
            child: BuyControl(
              cart: cart,
              product: const Product(
                id: 8,
                name: 'Филе',
                price: 250,
                currencySymbol: '₽',
                inStock: true,
                purchasable: true,
              ),
              onOpen: () {},
              onAdd: () {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Увеличить'));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    final plus = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.add),
    );
    expect(plus.onPressed, isNull);
    for (final expected in ['3', '1']) {
      await tester.tap(find.byTooltip('Уменьшить'));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Удалить из корзины'));
    await tester.pumpAndSettle();
    expect(cart.cart.isEmpty, isTrue);
    expect(find.text('В корзину'), findsOneWidget);
  });
}
