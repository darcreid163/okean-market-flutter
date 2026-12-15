// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/config/app_config.dart';
import '../core/utils/money.dart';
import '../models/delivery_quote.dart';

class DeliveryLookupScreen extends StatefulWidget {
  const DeliveryLookupScreen({super.key});

  @override
  State<DeliveryLookupScreen> createState() => _DeliveryLookupScreenState();
}

class _DeliveryLookupScreenState extends State<DeliveryLookupScreen> {
  final city = TextEditingController();
  final subtotal = TextEditingController(text: '10000');
  DeliveryQuote? quote;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    city.dispose();
    subtotal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Проверка доставки')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TextField(
          controller: city,
          decoration: const InputDecoration(labelText: 'Город'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: subtotal,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Сумма заказа'),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: loading ? null : _lookup,
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('Проверить'),
        ),
        if (error != null) ...[
          const SizedBox(height: 14),
          Text(error!, style: const TextStyle(color: Colors.red)),
        ],
        if (quote != null) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote!.routeTitle.isEmpty
                        ? quote!.matchedCity
                        : quote!.routeTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    quote!.summary.isEmpty ? quote!.message : quote!.summary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Стоимость: ${formatMoney(quote!.cost, symbol: AppConfig.defaultCurrencySymbol, decimals: AppConfig.defaultCurrencyDecimals)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (quote!.routeDay.isNotEmpty)
                    Text('Обозначение маршрута: ${quote!.routeDay}'),
                  if (quote!.requiresConfirmation)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Точную дату подтверждает менеджер.',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Future<void> _lookup() async {
    setState(() {
      loading = true;
      error = null;
      quote = null;
    });
    try {
      final result = await AppScope.of(context).mobileApi.delivery(
        city.text.trim(),
        double.tryParse(subtotal.text.replaceAll(',', '.')) ?? 0,
      );
      if (mounted) setState(() => quote = result);
    } on Exception {
      if (!mounted) return;
      final hint = estimateThreshold(city.text, failed: true);
      setState(() {
        error = hint > 0
            ? 'Расчёт недоступен. Ориентир для бесплатной доставки — ${formatMoney(hint, decimals: 0)}. Уточните тариф у менеджера.'
            : 'Расчёт недоступен. Уточните условия у менеджера.';
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}
