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

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final searchController = TextEditingController();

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
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) => catalog.reload(query: value),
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
    if (catalog.products.isEmpty) {
      return const EmptyState(
        title: 'Товары не найдены',
        subtitle: 'Измените запрос или выберите другую категорию.',
      );
    }

    return RefreshIndicator(
      color: AppTheme.purple,
      onRefresh: () => catalog.reload(),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          childAspectRatio: .62,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: catalog.products.length + 1,
        itemBuilder: (context, index) {
          if (index == catalog.products.length) {
            return _buildFooter(context, services);
          }
          final product = catalog.products[index];
          return ProductCard(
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
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: AppTheme.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Каталог',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Свежие продукты и товары для бизнеса',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.grid_view_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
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
