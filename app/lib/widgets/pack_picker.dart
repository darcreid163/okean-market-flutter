import 'package:flutter/material.dart';
import '../models/product.dart';
import '../core/app_scope.dart';
import '../core/utils/money.dart';

class PackPicker extends StatefulWidget {
  const PackPicker(this.product, {super.key});
  final Product product;
  @override
  State<PackPicker> createState() => _PackPickerState();
}

class _PackPickerState extends State<PackPicker> {
  int? target;
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final pack = product.packing!;
    final count = pack.packs(target ?? pack.grams);
    final cart = AppScope.of(context).cart;
    String money(double price) => formatMoney(
      price,
      decimals: product.currencyDecimals,
      symbol: product.currencySymbol,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Упаковка ${pack.weight(1)} · ${money(product.price * 1000 / pack.grams)} за кг',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Нужный вес, кг',
                hintText: 'Например, 1,5',
              ),
              onChanged: (v) {
                final amount = double.tryParse(v.trim().replaceAll(',', '.'));
                setState(
                  () => target =
                      amount == null ||
                          !amount.isFinite ||
                          amount <= 0 ||
                          amount > 10000
                      ? null
                      : (amount * 1000).ceil(),
                );
              },
            ),
            if (target != null) ...[
              const SizedBox(height: 8),
              Text(
                'Добавить целыми упаковками: $count × ${pack.weight(1)} = ${pack.weight(count)}',
              ),
              OutlinedButton(
                onPressed:
                    busy ||
                        !product.purchasable ||
                        !product.inStock ||
                        product.type != 'simple'
                    ? null
                    : () async {
                        if (cart.busy) return;
                        setState(() => busy = true);
                        final ok = await cart.add(product.id, quantity: count);
                        if (!context.mounted) return;
                        setState(() => busy = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Упаковки добавлены'
                                  : cart.error ??
                                        'Проверьте доступное количество',
                            ),
                          ),
                        );
                      },
                child: Text('В корзину · ${money(product.price * count)}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
