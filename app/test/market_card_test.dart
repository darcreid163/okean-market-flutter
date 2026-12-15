import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/core/theme/app_theme.dart';
import 'package:okean_market_app/models/product.dart';
import 'package:okean_market_app/widgets/product_card.dart';

void main() {
  for (final available in [true, false]) {
    testWidgets('Compact product card, available: $available', (tester) async {
      var added = 0;
      var favorites = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: Builder(
                builder: (context) => SizedBox(
                  width: 138,
                  height: ProductCard.height(context),
                  child: ProductCard(
                    product: Product(
                      id: 1,
                      name: 'Филе рыбы свежемороженое в упаковке 1,5 кг',
                      price: 123456,
                      currencySymbol: '₽',
                      inStock: available,
                      purchasable: true,
                      onSale: true,
                    ),
                    favorite: false,
                    onOpen: () {},
                    onFavorite: () => favorites++,
                    onAdd: () => added++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Избранное'));
      expect(favorites, 1);
      final button = find.byType(FilledButton);
      expect(tester.widget<FilledButton>(button).enabled, available);
      if (available) await tester.tap(button);
      expect(added, available ? 1 : 0);
    });
  }
}
