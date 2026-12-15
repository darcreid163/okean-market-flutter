// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../models/product.dart';
import '../state/cart_controller.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.favorite,
    required this.onOpen,
    required this.onFavorite,
    required this.onAdd,
    this.cart,
    super.key,
  });

  final Product product;
  final bool favorite;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;
  final CartController? cart;

  static double height(BuildContext context) =>
      232 + MediaQuery.textScalerOf(context).scale(14) * 5;

  @override
  Widget build(BuildContext context) {
    final canBuy = product.inStock && product.purchasable;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.stroke),
        boxShadow: AppTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: AppTheme.purpleSoft,
                      padding: const EdgeInsets.all(12),
                      child: product.imageUrl == null
                          ? const Icon(
                              Icons.set_meal_outlined,
                              size: 48,
                              color: AppTheme.purpleAccent,
                            )
                          : CachedNetworkImage(
                              imageUrl: product.imageUrl!,
                              fit: BoxFit.contain,
                              errorWidget: (_, _, _) => const Icon(
                                Icons.broken_image_outlined,
                                color: AppTheme.purpleAccent,
                              ),
                            ),
                    ),
                    if (product.onSale)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFFB63F25),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'Акция',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Избранное',
                          onPressed: onFavorite,
                          icon: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            size: 19,
                            color: favorite ? AppTheme.red : AppTheme.muted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 26,
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatMoney(
                            product.price,
                            symbol: product.currencySymbol,
                            decimals: product.currencyDecimals,
                          ),
                          style: const TextStyle(
                            color: AppTheme.oceanDeep,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(14) * 2.5,
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListenableBuilder(
                      listenable: Listenable.merge([cart]),
                      builder: (context, _) {
                        final line = cart?.cart.items
                            .where((item) => item.id == product.id)
                            .firstOrNull;
                        final label = !product.inStock
                            ? 'Нет в наличии'
                            : !canBuy
                            ? 'Подробнее'
                            : line == null
                            ? 'В корзину'
                            : 'В корзине: ${line.quantity}';
                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              backgroundColor: line == null
                                  ? AppTheme.ocean
                                  : AppTheme.oceanLight,
                              foregroundColor: line == null
                                  ? Colors.white
                                  : AppTheme.oceanDeep,
                            ),
                            onPressed: !product.inStock
                                ? null
                                : !canBuy
                                ? onOpen
                                : cart?.busy == true ||
                                      line?.canIncrease == false
                                ? null
                                : onAdd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(label),
                                  if (canBuy && line?.canIncrease != false) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.add_rounded, size: 20),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
