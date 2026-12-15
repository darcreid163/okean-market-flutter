import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:okean_market_app/models/packing.dart';
import 'package:okean_market_app/state/shop_history.dart';

void main() {
  test('fixed packages round up and ambiguous weights are excluded', () {
    final pack = Packing.parse('Рыба (0,45 кг)', {})!;
    expect(pack.grams, 450);
    expect(pack.packs(901), 3);
    expect(pack.packs(900), 2);
    expect(Packing.parse('Филе 2 х 500 г', {}), isNull);
    expect(Packing.parse('Рыба весовая за кг', {}), isNull);
    expect(Packing.parse('Сыр 250 г', {})!.grams, 250);
  });

  test('history is scoped, deduplicated and bounded', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ShopHistory(await SharedPreferences.getInstance());
    await store.record('queries', 'Лосось');
    await store.record('queries', 'лосось');
    expect(store.searches, ['лосось']);
    store.switchUser(2);
    expect(store.searches, isEmpty);
    for (var i = 0; i < 22; i++) {
      await store.record('views', '$i|Сыр');
    }
    expect(store.viewed.length, 20);
    expect(store.viewed.first, '21|Сыр');
    await store.clear();
    expect(store.viewed, isEmpty);
    store.switchUser(null);
    expect(store.searches, ['лосось']);
  });
}
