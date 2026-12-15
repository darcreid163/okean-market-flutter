import 'package:flutter/material.dart';
import '../core/app_scope.dart';
import '../core/utils/money.dart';
import '../models/cart.dart';
import '../models/delivery_quote.dart';

class DeliveryProgress extends StatefulWidget {
  const DeliveryProgress(this.cart, {super.key});
  final CartData cart;
  @override
  State<DeliveryProgress> createState() => _DeliveryProgressState();
}

class _DeliveryProgressState extends State<DeliveryProgress> {
  String? chosen;
  String city = '';
  double subtotal = -1;
  Future<DeliveryQuote>? quote;
  int? owner;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    refresh();
  }

  @override
  void didUpdateWidget(DeliveryProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    refresh();
  }

  void refresh() {
    final services = AppScope.of(context);
    final profile = services.session.profile;
    if (owner != profile?.id) chosen = null;
    owner = profile?.id;
    final shipping = profile?.shipping.city.trim() ?? '';
    final billing = profile?.billing.city.trim() ?? '';
    final next = chosen ?? (shipping.isNotEmpty ? shipping : billing);
    final amount = widget.cart.items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );
    if (next == city && amount == subtotal) return;
    city = next;
    subtotal = amount;
    quote = city.isEmpty ? null : services.mobileApi.delivery(city, subtotal);
  }

  Future<void> edit() async {
    var name = city;
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Город для расчёта'),
        content: TextFormField(
          initialValue: city,
          autofocus: true,
          onChanged: (v) => name = v,
          onFieldSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, name),
            child: const Text('Рассчитать'),
          ),
        ],
      ),
    );
    if (!mounted || value == null || value.trim().isEmpty) return;
    setState(() {
      chosen = value.trim();
      subtotal = -1;
      refresh();
    });
  }

  @override
  Widget build(BuildContext context) => Card(
    child: FutureBuilder<DeliveryQuote>(
      future: quote,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final estimate = estimateThreshold(city, failed: snapshot.hasError);
        final threshold = data?.freeThreshold ?? estimate;
        final show =
            snapshot.connectionState == ConnectionState.done &&
            (data?.found == true || estimate > 0) &&
            threshold > 0;
        final remaining = threshold - subtotal;
        final message = city.isEmpty
            ? 'Укажите город для расчёта'
            : snapshot.connectionState == ConnectionState.waiting
            ? 'Проверяем условия…'
            : !show
            ? 'Уточните условия у менеджера'
            : estimate > 0
            ? 'Ориентир — ${formatMoney(threshold, decimals: 0)}. ${remaining > 0 ? "Осталось ${formatMoney(remaining, decimals: widget.cart.currencyDecimals)}." : "Сумма достигнута."} Тариф недоступен, уточните у менеджера.'
            : remaining > 0
            ? 'До бесплатной доставки ${formatMoney(remaining, decimals: widget.cart.currencyDecimals, symbol: widget.cart.currencySymbol)}'
            : data?.available == true
            ? 'Порог достигнут. Проверьте тариф при оформлении'
            : 'Порог достигнут. Уточните доступность доставки';
        return ListTile(
          onTap: edit,
          leading: const Icon(Icons.local_shipping_outlined),
          trailing: const Icon(Icons.edit_outlined),
          title: Text(city.isEmpty ? 'Бесплатная доставка' : 'Расчёт · $city'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              if (show)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(
                    value: (subtotal / threshold).clamp(0.0, 1.0),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
