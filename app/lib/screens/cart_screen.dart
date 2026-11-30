// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../models/cart.dart';
import '../state/cart_controller.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.cart,
      builder: (context, _) {
        final controller = services.cart;
        final cart = controller.cart;
        return Scaffold(
          backgroundColor: AppTheme.surface,
          body: Column(
            children: [
              _CartHeader(itemCount: cart.itemCount),
              if (controller.error != null)
                _CartErrorBanner(
                  message: controller.error!,
                  onRetry: controller.load,
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.load,
                  child: _buildBody(context, controller, cart),
                ),
              ),
              if (cart.items.isNotEmpty)
                _CheckoutBar(cart: cart, controller: controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CartController controller,
    CartData cart,
  ) {
    if (controller.loading && cart.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }
    if (cart.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 90, 24, 24),
        children: const [_EmptyCart()],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      itemCount: cart.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = cart.items[index];
        return _CartLine(
          item: item,
          cart: cart,
          busy: controller.isBusy(item.key),
          onIncrement: () => _change(
            context,
            controller,
            item,
            item.quantity + item.quantityLimit.multipleOf,
          ),
          onDecrement: () => _change(
            context,
            controller,
            item,
            item.quantity - item.quantityLimit.multipleOf,
          ),
          onRemove: () async {
            final ok = await controller.remove(item.key);
            if (!ok && context.mounted) _showError(context, controller.error);
          },
        );
      },
    );
  }

  Future<void> _change(
    BuildContext context,
    CartController controller,
    CartItemData item,
    int next,
  ) async {
    final ok = await controller.update(item.key, next);
    if (!ok && context.mounted) _showError(context, controller.error);
  }

  void _showError(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ?? 'Не удалось обновить корзину. Попробуйте ещё раз.',
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: AppTheme.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Корзина',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    itemCount == 0
                        ? 'Пока пусто — самое время наполнить'
                        : '$itemCount ${_itemsWord(itemCount)} к оформлению',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            if (itemCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$itemCount',
                  style: const TextStyle(
                    color: AppTheme.purple,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

String _itemsWord(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return 'товар';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'товара';
  }
  return 'товаров';
}

class _CartErrorBanner extends StatelessWidget {
  const _CartErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1F2),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x33DC2626)),
    ),
    child: Row(
      children: [
        const Icon(Icons.wifi_off_rounded, color: Color(0xFFDC2626)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Повторить')),
      ],
    ),
  );
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.item,
    required this.cart,
    required this.busy,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItemData item;
  final CartData cart;
  final bool busy;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final symbol = cart.currencySymbol;
    final decimals = cart.currencyDecimals;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.stroke),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 84,
              height: 96,
              child: item.image.isEmpty
                  ? const ColoredBox(
                      color: AppTheme.purpleSoft,
                      child: Icon(
                        Icons.set_meal_outlined,
                        color: AppTheme.purpleAccent,
                      ),
                    )
                  : CachedNetworkImage(
                      imageUrl: item.image,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const ColoredBox(
                        color: AppTheme.purpleSoft,
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Удалить',
                        onPressed: busy ? null : onRemove,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppTheme.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.sku.isNotEmpty)
                  Text(
                    'Артикул ${item.sku}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                  ),
                const SizedBox(height: 6),
                Text(
                  '${formatMoney(item.price, symbol: symbol, decimals: decimals)} / шт.',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (busy)
                      const SizedBox(
                        width: 108,
                        height: 36,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    else
                      _QuantityStepper(
                        quantity: item.quantity,
                        canDecrease: item.canDecrease,
                        canIncrease: item.canIncrease,
                        onDecrease: onDecrement,
                        onIncrease: onIncrement,
                      ),
                    const Spacer(),
                    Text(
                      formatMoney(
                        item.lineTotal,
                        symbol: symbol,
                        decimals: decimals,
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.purpleDeep,
                      ),
                    ),
                  ],
                ),
                if (item.quantityLimit.bounded)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Максимум ${item.quantityLimit.maximum} шт. в заказе',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppTheme.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppTheme.purpleSoft,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: const Color(0x1F087FA3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          enabled: canDecrease,
          onTap: onDecrease,
        ),
        SizedBox(
          width: 34,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          enabled: canIncrease,
          onTap: onIncrease,
        ),
      ],
    ),
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(99),
    onTap: enabled ? onTap : null,
    child: SizedBox(
      width: 34,
      height: 34,
      child: Icon(
        icon,
        size: 18,
        color: enabled
            ? AppTheme.purple
            : AppTheme.muted.withValues(alpha: 0.4),
      ),
    ),
  );
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart, required this.controller});

  final CartData cart;
  final CartController controller;

  @override
  Widget build(BuildContext context) => Container(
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Итого',
                    style: TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                  Text(
                    formatMoney(
                      cart.total,
                      symbol: cart.currencySymbol,
                      decimals: cart.currencyDecimals,
                    ),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.purpleDeep,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: const StadiumBorder(),
              ),
              onPressed: controller.mutating
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Оформить'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 132,
        height: 132,
        decoration: const BoxDecoration(
          color: AppTheme.purpleLight,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.shopping_cart_outlined,
          size: 58,
          color: AppTheme.purple,
        ),
      ),
      const SizedBox(height: 22),
      const Text(
        'В корзине пока пусто',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 8),
      const Text(
        'Добавляйте товары из каталога — они сохранятся,\nдаже если закрыть приложение.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.muted, height: 1.4),
      ),
    ],
  );
}
