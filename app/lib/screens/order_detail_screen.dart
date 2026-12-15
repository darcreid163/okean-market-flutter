// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../models/order.dart';
import '../widgets/async_state.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({required this.orderId, super.key});
  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Future<OrderData>? future;
  bool repeating = false;
  Future<void> repeat(OrderData order) async {
    if (repeating) return;
    final services = AppScope.of(context);
    final user = services.session.profile?.id;
    if (user == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Повторить заказ?'),
        content: const Text(
          'Добавим позиции по текущим ценам к товарам в корзине. Заказ можно проверить перед оформлением.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || repeating) return;
    setState(() => repeating = true);
    final skipped = <String>[];
    int added = 0;
    try {
      for (final item in order.items) {
        if (!mounted || user != services.session.profile?.id) return;
        final id = item.variationId > 0 ? item.variationId : item.productId;
        if (id <= 0 ||
            item.quantity <= 0 ||
            !await services.cart.add(id, quantity: item.quantity)) {
          skipped.add(item.name);
        } else {
          added++;
        }
      }
      if (!mounted || user != services.session.profile?.id) return;
      final open = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Добавлено позиций: $added'),
          scrollable: true,
          content: Text(
            skipped.isEmpty
                ? 'Проверьте цены и количество в корзине.'
                : 'Не удалось добавить: ${skipped.join(", ")}. Проверьте корзину перед повтором.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Закрыть'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('В корзину'),
            ),
          ],
        ),
      );
      if (open == true && mounted)
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                Scaffold(appBar: AppBar(), body: const CartScreen()),
          ),
        );
    } finally {
      if (mounted) setState(() => repeating = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= AppScope.of(context).account.order(widget.orderId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Заказ')),
    body: FutureBuilder<OrderData>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return ErrorState(
            message: snapshot.error?.toString() ?? 'Заказ не найден.',
            onRetry: () => setState(
              () => future = AppScope.of(context).account.order(widget.orderId),
            ),
          );
        }
        final order = snapshot.data!;
        String money(num value) => formatMoney(
          value,
          symbol: order.currencySymbol,
          decimals: order.decimals,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (order.items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  onPressed: repeating ? null : () => repeat(order),
                  icon: const Icon(Icons.replay),
                  label: Text(repeating ? 'Добавляем…' : 'Повторить заказ'),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: BoxDecoration(
                gradient: AppTheme.headerGradient,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Заказ №${order.number}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      order.statusName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (order.shippingMethod.isNotEmpty)
                    Text(
                      'Доставка: ${order.shippingMethod}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  if (order.routeTitle.isNotEmpty)
                    Text(
                      'Маршрут: ${order.routeTitle}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  if (order.paymentTitle.isNotEmpty)
                    Text(
                      'Оплата: ${order.paymentTitle}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.white24, height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Итого',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        money(order.total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Состав заказа',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            if (order.items.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Состав заказа пока недоступен.'),
                ),
              )
            else
              ...order.items.map(
                (item) => Card(
                  child: ListTile(
                    onTap: item.productId > 0
                        ? () => Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ProductDetailScreen(
                                productId: item.productId,
                              ),
                            ),
                          )
                        : null,
                    leading: SizedBox.square(
                      dimension: 54,
                      child: item.image.isEmpty
                          ? const Icon(Icons.inventory_2_outlined)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: item.image,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) =>
                                    const Icon(Icons.inventory_2_outlined),
                              ),
                            ),
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      [
                        if (item.sku.isNotEmpty) 'Арт. ${item.sku}',
                        'Количество: ${item.quantity}',
                      ].join('\n'),
                    ),
                    trailing: Text(
                      money(item.total),
                      style: const TextStyle(fontWeight: FontWeight.w900),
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
