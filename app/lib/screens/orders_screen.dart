// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../widgets/async_state.dart';
import 'login_screen.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool loadRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loadRequested) return;
    loadRequested = true;
    final services = AppScope.of(context);
    if (services.session.authenticated &&
        services.account.orders.isEmpty &&
        !services.account.loading) {
      services.account.loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Мои заказы')),
      body: !services.session.authenticated
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.receipt_long_outlined, size: 64),
                    const SizedBox(height: 14),
                    const Text(
                      'Войдите, чтобы посмотреть историю заказов.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () async {
                        await Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                        if (context.mounted && services.session.authenticated) {
                          await services.account.loadOrders();
                        }
                      },
                      child: const Text('Войти'),
                    ),
                  ],
                ),
              ),
            )
          : ListenableBuilder(
              listenable: services.account,
              builder: (context, _) {
                final controller = services.account;
                if (controller.loading && controller.orders.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.error != null && controller.orders.isEmpty) {
                  return ErrorState(
                    message: controller.error!,
                    onRetry: controller.loadOrders,
                  );
                }
                if (controller.orders.isEmpty) {
                  return const EmptyState(title: 'Заказов пока нет');
                }
                return RefreshIndicator(
                  onRefresh: controller.loadOrders,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        controller.orders.length + (controller.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == controller.orders.length)
                        return OutlinedButton(
                          onPressed: controller.loading
                              ? null
                              : controller.more,
                          child: Text(
                            controller.error == null
                                ? 'Показать ещё'
                                : 'Повторить загрузку',
                          ),
                        );
                      final order = controller.orders[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            12,
                            8,
                            16,
                            8,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.purpleLight,
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: AppTheme.purple,
                            ),
                          ),
                          title: Text(
                            'Заказ №${order.number}',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          subtitle: Text(
                            [
                              order.statusName,
                              if (order.shippingMethod.isNotEmpty)
                                order.shippingMethod,
                            ].join('\n'),
                          ),
                          isThreeLine: order.shippingMethod.isNotEmpty,
                          trailing: Text(
                            formatMoney(
                              order.total,
                              symbol: order.currencySymbol,
                              decimals: order.decimals,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.purpleDeep,
                            ),
                          ),
                          onTap: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OrderDetailScreen(orderId: order.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
