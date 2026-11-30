// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../models/product.dart';
import '../widgets/async_state.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({required this.productId, super.key});
  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Future<Product>? future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= AppScope.of(context).catalog.details(widget.productId);
  }

  void _retry() {
    setState(() {
      future = AppScope.of(context).catalog.details(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Карточка товара'),
        backgroundColor: AppTheme.purple,
      ),
      body: FutureBuilder<Product>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return ErrorState(
              message: snapshot.error?.toString() ?? 'Товар не найден.',
              onRetry: _retry,
            );
          }
          final product = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
            children: [
              AspectRatio(
                aspectRatio: 1.15,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppTheme.stroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  padding: const EdgeInsets.all(18),
                  child: product.images.isEmpty
                      ? const Icon(
                          Icons.set_meal_outlined,
                          size: 80,
                          color: AppTheme.purpleAccent,
                        )
                      : CachedNetworkImage(
                          imageUrl: product.images.first.src,
                          fit: BoxFit.contain,
                          errorWidget: (_, _, _) => const Icon(
                            Icons.broken_image_outlined,
                            size: 64,
                            color: AppTheme.purpleAccent,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              if (product.brands.isNotEmpty || product.categories.isNotEmpty)
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    ...product.brands
                        .take(2)
                        .map((item) => _Tag(label: item, highlighted: true)),
                    ...product.categories
                        .take(3)
                        .map((item) => _Tag(label: item)),
                  ],
                ),
              const SizedBox(height: 12),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -0.3,
                ),
              ),
              if (product.sku.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Артикул: ${product.sku}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(
                      product.price,
                      symbol: product.currencySymbol,
                      decimals: product.currencyDecimals,
                    ),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.purpleDeep,
                    ),
                  ),
                  if (product.regularPrice != null &&
                      product.regularPrice! > product.price) ...[
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        formatMoney(
                          product.regularPrice!,
                          symbol: product.currencySymbol,
                          decimals: product.currencyDecimals,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    product.inStock
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 17,
                    color: product.inStock
                        ? AppTheme.green
                        : const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    product.inStock ? 'В наличии' : 'Нет в наличии',
                    style: TextStyle(
                      color: product.inStock
                          ? AppTheme.green
                          : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (product.shortDescription.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.stroke),
                  ),
                  child: Text(
                    product.shortDescription,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                ),
              ],
              if (product.description.isNotEmpty &&
                  product.description != product.shortDescription) ...[
                const SizedBox(height: 20),
                const Text(
                  'Описание',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(product.description, style: const TextStyle(height: 1.58)),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: FutureBuilder<Product>(
        future: future,
        builder: (context, snapshot) {
          final product = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done ||
              product == null) {
            return const SizedBox.shrink();
          }
          final canBuy = product.purchasable && product.inStock;
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppTheme.stroke)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1407516D),
                  blurRadius: 20,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    ListenableBuilder(
                      listenable: services.favorites,
                      builder: (context, _) => Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.purpleSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          tooltip: 'Избранное',
                          onPressed: () => services.favorites.toggle(
                            product,
                            authenticated: services.session.authenticated,
                          ),
                          icon: Icon(
                            services.favorites.contains(product.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: services.favorites.contains(product.id)
                                ? AppTheme.pink
                                : AppTheme.purple,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: services.cart,
                        builder: (context, _) => FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: !canBuy || services.cart.mutating
                              ? null
                              : () async {
                                  final ok = await services.cart.add(
                                    product.id,
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ok
                                            ? 'Товар добавлен в корзину'
                                            : services.cart.error ??
                                                  'Не удалось добавить товар',
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.add_shopping_cart_rounded),
                          label: const Text('Добавить в корзину'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: highlighted ? AppTheme.purple : Colors.white,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(
        color: highlighted ? AppTheme.purple : AppTheme.stroke,
      ),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: highlighted ? Colors.white : AppTheme.purpleDeep,
      ),
    ),
  );
}
