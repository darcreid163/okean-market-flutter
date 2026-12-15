import 'package:flutter_test/flutter_test.dart';
import 'package:okean_market_app/models/delivery_quote.dart';
import 'package:okean_market_app/models/order.dart';
import 'package:okean_market_app/models/product.dart';
import 'package:okean_market_app/widgets/market_photos.dart';

void main() {
  test('delivery estimate is limited to failed Tolyatti requests', () {
    expect(estimateThreshold(' ТОЛЬЯТТИ ', failed: true), 3000);
    expect(estimateThreshold('Тольятти', failed: false), 0);
    expect(estimateThreshold('Самара', failed: true), 0);
  });
  test('matching items exclude favorites, cart and unavailable products', () {
    Product item(int id) => Product(
      id: id,
      name: 'Test',
      price: 100,
      currencySymbol: '₽',
      categories: ['Рыба'],
      inStock: id != 4,
    );
    final pool = [for (int i = 1; i <= 4; i++) item(i)];
    expect(suggested(pool, [item(1)], {2}).single.id, 3);
    expect(suggested(pool, [], {}), isEmpty);
  });
  test('preserve variation ID for reorder', () {
    final item = OrderItemData.fromJson({
      'product_id': 1,
      'variation_id': 2,
      'quantity': 3,
    });
    expect(item.variationId, 2);
    expect(item.quantity, 3);
  });
  test('fallback category mapping', () {
    expect(foodIndex('Морепродукты'), 0);
    expect(foodIndex('Паназия'), 2);
    expect(foodIndex('Прочее'), isNull);
  });
}
