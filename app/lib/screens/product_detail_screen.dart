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
import '../widgets/buy_control.dart';
import '../widgets/pack_picker.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({required this.productId, super.key});
  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Future<Product>? future;
  int photo = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppScope.of(context);
    final owner = services.session.profile?.id;
    future ??= services.catalog.details(widget.productId).then((product) {
      if (mounted && owner == services.session.profile?.id)
        services.catalog.history?.record(
          'views',
          '${product.id}|${product.name}',
        );
      return product;
    });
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
        title: const Text('Океан.Маркет'),
        actions: [
          ListenableBuilder(
            listenable: services.favorites,
            builder: (context, _) => IconButton(
              tooltip: 'Избранное',
              onPressed: () async {
                try {
                  final p = await future!;
                  if (context.mounted)
                    await services.favorites.toggle(
                      p,
                      authenticated: services.session.authenticated,
                    );
                } on Exception {
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Не удалось обновить избранное"),
                      ),
                    );
                }
              },
              icon: Icon(
                services.favorites.contains(widget.productId)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
            ),
          ),
        ],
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
          final images = product.images;
          String price(num value) => formatMoney(
            value,
            symbol: product.currencySymbol,
            decimals: product.currencyDecimals,
          );
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: AspectRatio(
                        aspectRatio: 1.13,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (images.isEmpty)
                              const Icon(
                                Icons.restaurant_outlined,
                                size: 72,
                                color: AppTheme.ocean,
                              )
                            else
                              PageView.builder(
                                itemCount: images.length,
                                onPageChanged: (value) =>
                                    setState(() => photo = value),
                                itemBuilder: (context, index) =>
                                    InteractiveViewer(
                                      maxScale: 4,
                                      child: CachedNetworkImage(
                                        imageUrl: images[index].src,
                                        fit: BoxFit.contain,
                                        errorWidget: (_, _, _) => const Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      ),
                                    ),
                              ),
                            if (images.length > 1)
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: _Tag(
                                  label: '${photo + 1} / ${images.length}',
                                ),
                              ),
                            if (product.onSale)
                              const Positioned(
                                top: 12,
                                left: 12,
                                child: _Tag(label: 'Акция', highlighted: true),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final brand in product.brands)
                          _Tag(label: brand, highlighted: true),
                        for (final category in product.categories.take(2))
                          _Tag(label: category),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 23,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      children: [
                        Text(
                          product.inStock ? 'В наличии' : 'Нет в наличии',
                          style: TextStyle(
                            color: product.inStock
                                ? AppTheme.green
                                : AppTheme.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (product.sku.isNotEmpty)
                          SelectableText('Артикул: ${product.sku}'),
                      ],
                    ),
                    if (product.packing != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: PackPicker(product),
                      ),
                    if (product.shortDescription.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          product.shortDescription,
                          style: const TextStyle(height: 1.5),
                        ),
                      ),
                    if (product.description.isNotEmpty &&
                        product.description != product.shortDescription)
                      Card(
                        child: ExpansionTile(
                          initiallyExpanded: true,
                          title: const Text('Описание товара'),
                          childrenPadding: const EdgeInsets.all(16),
                          children: [
                            Text(
                              product.description,
                              style: const TextStyle(height: 1.5),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Material(
                color: Colors.white,
                elevation: 6,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((product.regularPrice ?? 0) > product.price)
                                Text(
                                  price(product.regularPrice!),
                                  style: const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: AppTheme.muted,
                                  ),
                                ),
                              FittedBox(
                                child: Text(
                                  price(product.price),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BuyControl(
                            product: product,
                            cart: services.cart,
                            onOpen: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Уточните условия покупки у менеджера',
                                    ),
                                  ),
                                ),
                            onAdd: () async {
                              final ok = await services.cart.add(product.id);
                              if (!ok && context.mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      services.cart.error ??
                                          'Не удалось добавить товар',
                                    ),
                                  ),
                                );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
