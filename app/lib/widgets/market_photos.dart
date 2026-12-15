import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';

int? foodIndex(String title) {
  final value = title.toLowerCase();
  const groups = [
    'кревет|морепродукт|кальмар|мидии',
    'рыб|лосос|форел|семг|сёмг',
    'ази|суши|япон|рам[еэ]н',
    'бакале|макарон|круп|оливков',
    'упаков|контейнер|однораз',
    'мяс|говя|стейк',
    'овощ|зелен|зелён',
    'торт|десерт|кондитер|чизкейк',
    'молоч|сыр|молок',
  ];
  final index = groups.indexWhere((pattern) => RegExp(pattern).hasMatch(value));
  return index < 0 ? null : index;
}

class MarketPhoto extends StatelessWidget {
  const MarketPhoto(this.title, this.url, {super.key});
  final String title;
  final String? url;
  @override
  Widget build(BuildContext context) {
    final index = foodIndex(title);
    final fallback = index == null
        ? const Icon(Icons.restaurant_menu_rounded)
        : Image.asset('assets/images/food$index.webp', fit: BoxFit.cover);
    if (index != null || url == null || url!.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

List<Product> suggested(
  Iterable<Product> products,
  Iterable<Product> saved,
  Set<int> basket,
) {
  final favorites = saved.toList();
  final pool = products.toList();
  final seeds = [...favorites, ...pool.where((p) => basket.contains(p.id))];
  final tags = seeds.expand((p) => p.categories).toSet();
  final brands = seeds.expand((p) => p.brands).toSet();
  int score(Product p) =>
      p.categories.where(tags.contains).length * 2 +
      p.brands.where(brands.contains).length;
  final matches = pool
      .where(
        (p) =>
            p.inStock &&
            !basket.contains(p.id) &&
            !favorites.any((f) => f.id == p.id) &&
            score(p) > 0,
      )
      .toList();
  matches.sort((a, b) => score(b).compareTo(score(a)));
  return matches.take(10).toList();
}
