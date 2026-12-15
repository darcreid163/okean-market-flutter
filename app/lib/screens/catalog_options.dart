import 'package:flutter/material.dart';
import '../core/app_scope.dart';
import 'product_detail_screen.dart';

Future<void> showFilters(BuildContext context) async {
  final services = AppScope.of(context);
  final catalog = services.catalog;
  final low = TextEditingController(text: catalog.minPrice?.toString() ?? '');
  final high = TextEditingController(text: catalog.maxPrice?.toString() ?? '');
  String brand = catalog.selectedBrand;
  String? error;
  double? parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
  final names = {
    for (final b in services.discovery.brands)
      if (b.slug.isNotEmpty) b.slug: b.name,
  };
  if (brand.isNotEmpty) names.putIfAbsent(brand, () => brand);
  final result = await showDialog<(double?, double?, String)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        scrollable: true,
        title: const Text('Цена и бренд'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: brand,
              items: [
                const DropdownMenuItem(value: '', child: Text('Все бренды')),
                for (final entry in names.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => brand = v ?? '',
            ),
            const SizedBox(height: 12),
            for (final pair in [(low, 'От, ₽'), (high, 'До, ₽')])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: pair.$1,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: pair.$2),
                ),
              ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, (null, null, '')),
            child: const Text('Сбросить'),
          ),
          FilledButton(
            onPressed: () {
              final a = parse(low.text);
              final b = parse(high.text);
              if ([low, high].any(
                    (c) =>
                        c.text.isNotEmpty &&
                        (!(parse(c.text)?.isFinite ?? false) ||
                            parse(c.text)! < 0),
                  ) ||
                  (a != null && b != null && a > b)) {
                update(() => error = 'Проверьте диапазон цен');
                return;
              }
              Navigator.pop(ctx, (a, b, brand));
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    ),
  );
  if (result != null && context.mounted)
    await catalog.range(result.$1, result.$2, result.$3);
}

Future<void> showRecent(
  BuildContext context,
  ValueChanged<String> search,
) async {
  final history = AppScope.of(context).catalog.history;
  if (history == null) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        children: [
          ListTile(
            title: const Text('История на этом устройстве'),
            trailing: TextButton(
              onPressed: () async {
                await history.clear();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Очистить'),
            ),
          ),
          if (history.searches.isEmpty && history.viewed.isEmpty)
            const ListTile(
              title: Text('Здесь появятся запросы и просмотренные товары'),
            ),
          for (final query in history.searches)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(query),
              onTap: () {
                Navigator.pop(ctx);
                search(query);
              },
            ),
          for (final item in history.viewed)
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: Text(item.substring(item.indexOf('|') + 1)),
              onTap: () {
                final id = int.tryParse(item.split('|').first);
                if (id != null) {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(productId: id),
                    ),
                  );
                }
              },
            ),
        ],
      ),
    ),
  );
}
