// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/app_services.dart';
import '../core/theme/app_theme.dart';
import '../widgets/async_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'catalog_options.dart';
import 'scan_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({this.searchFocus, super.key});

  final FocusNode? searchFocus;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const sorts = [
    'По умолчанию',
    'Сначала дешевле',
    'Сначала дороже',
    'По названию',
  ];
  final searchController = TextEditingController();

  void search(String value) {
    final c = AppScope.of(context).catalog;
    searchController.text = value;
    c.history?.record('queries', value);
    c.reload(query: value);
  }

  Future<void> scan() async {
    final services = AppScope.of(context);
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (!mounted || code == null) return;
    services.catalog.history?.record('queries', code);
    try {
      final id = await services.mobileApi.findCode(code);
      if (!mounted) return;
      if (id != null) {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailScreen(productId: id),
          ),
        );
        return;
      }
    } on Exception {
      if (!mounted) return;
    }
    searchController.text = code;
    services.catalog.resetFilters();
    await services.catalog.reload(query: code, category: '', brand: '');
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Точного совпадения нет. Проверьте результаты поиска.'),
        ),
      );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([services.catalog, services.favorites]),
      builder: (context, _) {
        final catalog = services.catalog;
        return Scaffold(
          backgroundColor: AppTheme.surface,
          body: Column(
            children: [
              _CatalogHeader(
                controller: searchController,
                focusNode: widget.searchFocus,
                onChanged: (_) => setState(() {}),
                onSubmitted: search,
                onScan: scan,
                onRecent: () => showRecent(context, search),
                onClear: () {
                  searchController.clear();
                  setState(() {});
                  catalog.reload(query: '');
                },
              ),
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  children: [
                    ChoiceChip(
                      label: const Text('Все'),
                      selected:
                          catalog.selectedCategory.isEmpty &&
                          catalog.selectedBrand.isEmpty,
                      onSelected: (_) =>
                          catalog.reload(category: '', brand: ''),
                    ),
                    const SizedBox(width: 8),
                    ...catalog.categories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category.name),
                          selected: catalog.selectedCategory == category.slug,
                          onSelected: (_) =>
                              catalog.reload(category: category.slug),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ActionChip(
                      label: Text(
                        catalog.minPrice != null || catalog.maxPrice != null
                            ? '${catalog.minPrice ?? 0} – ${catalog.maxPrice ?? "∞"} ₽'
                            : 'Цена и бренд',
                      ),
                      avatar: const Icon(Icons.tune, size: 18),
                      onPressed: () => showFilters(context),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<int>(
                      initialValue: catalog.sort,
                      onSelected: (value) => catalog.configure(order: value),
                      itemBuilder: (_) => [
                        for (final entry in sorts.asMap().entries)
                          PopupMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                      ],
                      child: Chip(
                        avatar: const Icon(Icons.sort, size: 18),
                        label: Text(sorts[catalog.sort]),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('В наличии'),
                      selected: catalog.onlyStock,
                      onSelected: (v) => catalog.configure(stock: v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Акции'),
                      selected: catalog.saleOnly,
                      onSelected: (v) => catalog.configure(sale: v),
                    ),
                    if (catalog.filtered)
                      TextButton(
                        onPressed: () async {
                          catalog.resetFilters();
                          await catalog.range(null, null, '');
                        },
                        child: const Text('Сбросить'),
                      ),
                  ],
                ),
              ),
              if (catalog.filtered && catalog.loadingMore)
                LinearProgressIndicator(
                  value:
                      catalog.pagination.page / catalog.pagination.totalPages,
                ),
              if (catalog.selectedBrand.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Бренд: ${catalog.selectedBrand}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => catalog.reload(brand: ''),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Сбросить'),
                      ),
                    ],
                  ),
                ),
              Expanded(child: _buildContent(context, services)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AppServices services) {
    final catalog = services.catalog;
    if (catalog.loading && catalog.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.error != null && catalog.products.isEmpty) {
      return ErrorState(
        message: catalog.error!,
        onRetry: () => catalog.reload(),
      );
    }
    final visible = catalog.visible;
    if (visible.isEmpty && catalog.loadingMore)
      return const Center(child: CircularProgressIndicator());
    if (visible.isEmpty && catalog.loadMoreError != null)
      return _buildFooter(context, services);
    if (visible.isEmpty) {
      return const EmptyState(
        title: 'Товары не найдены',
        subtitle: 'Измените запрос или выберите другую категорию.',
      );
    }

    return RefreshIndicator(
      color: AppTheme.purple,
      onRefresh: () => catalog.reload(refresh: true),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisExtent: ProductCard.height(context),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: visible.length + 1,
        itemBuilder: (context, index) {
          if (index == visible.length) {
            return _buildFooter(context, services);
          }
          final product = visible[index];
          return ProductCard(
            cart: services.cart,
            product: product,
            favorite: services.favorites.contains(product.id),
            onOpen: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProductDetailScreen(productId: product.id),
              ),
            ),
            onFavorite: () => services.favorites.toggle(
              product,
              authenticated: services.session.authenticated,
            ),
            onAdd: () async {
              final ok = await services.cart.add(product.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Товар добавлен в корзину'
                        : services.cart.error ?? 'Не удалось добавить товар',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AppServices services) {
    final catalog = services.catalog;
    if (catalog.loadMoreError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Не удалось загрузить ещё товары',
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: catalog.loadMore,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }
    if (catalog.pagination.page >= catalog.pagination.totalPages) {
      return const SizedBox.shrink();
    }
    return Center(
      child: catalog.loadingMore
          ? const CircularProgressIndicator()
          : FilledButton.tonal(
              onPressed: catalog.loadMore,
              child: const Text('Показать ещё'),
            ),
    );
  }
}

class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onScan,
    required this.onRecent,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onScan;
  final VoidCallback onRecent;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: AppTheme.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Каталог',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'История',
                  onPressed: onRecent,
                  icon: const Icon(Icons.history, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Сканировать',
                  onPressed: onScan,
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Название или артикул',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.purple,
                ),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Очистить',
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
