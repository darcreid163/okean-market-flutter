import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/product.dart';
import '../state/cart_controller.dart';

class BuyControl extends StatelessWidget {
  const BuyControl({
    super.key,
    required this.product,
    required this.cart,
    required this.onOpen,
    required this.onAdd,
  });
  final Product product;
  final CartController? cart;
  final VoidCallback onAdd;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    width: double.infinity,
    child: ListenableBuilder(
      listenable: Listenable.merge([cart]),
      builder: (context, _) {
        final c = cart;
        final line = c?.cart.items.where((x) => x.id == product.id).firstOrNull;
        final available = product.inStock && product.purchasable;
        final busy = c?.busy == true;
        Future<void> change(bool add) async {
          if (c == null || line == null || c.busy) return;
          final step = line.quantityLimit.multipleOf;
          final ok = !add && !line.canDecrease
              ? await c.remove(line.key)
              : await c.update(line.key, line.quantity + (add ? step : -step));
          if (!ok && context.mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(c.error ?? 'Не удалось изменить количество'),
              ),
            );
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: line == null
              ? SizedBox(
                  key: const ValueKey('add'),
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    onPressed: !product.inStock
                        ? null
                        : !available
                        ? onOpen
                        : busy
                        ? null
                        : onAdd,
                    child: FittedBox(
                      child: Text(
                        !product.inStock
                            ? 'Нет в наличии'
                            : available
                            ? 'В корзину'
                            : 'Подробнее',
                      ),
                    ),
                  ),
                )
              : Material(
                  key: const ValueKey('step'),
                  color: AppTheme.oceanLight,
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: line.canDecrease
                              ? 'Уменьшить'
                              : 'Удалить из корзины',
                          onPressed: busy ? null : () => change(false),
                          icon: Icon(
                            line.canDecrease
                                ? Icons.remove
                                : Icons.delete_outline,
                            size: 20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 170),
                          child: FittedBox(
                            key: ValueKey(line.quantity),
                            child: Text(
                              '${line.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Увеличить',
                          onPressed:
                              busy ||
                                  !available ||
                                  !line.canIncrease ||
                                  line.quantityLimit.clamp(
                                        line.quantity +
                                            line.quantityLimit.multipleOf,
                                      ) <=
                                      line.quantity
                              ? null
                              : () => change(true),
                          icon: const Icon(Icons.add, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    ),
  );
}
