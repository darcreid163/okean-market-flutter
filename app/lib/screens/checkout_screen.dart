// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_scope.dart';
import '../core/utils/money.dart';
import '../models/user_profile.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> fields;
  bool initialized = false;
  String? paymentMethod;

  String? get selectedPayment {
    final cart = AppScope.of(context).cart.cart;
    if (!cart.needsPayment) return '';
    if (cart.accepts(paymentMethod ?? '')) return paymentMethod;
    return cart.methods.firstOrNull?.id;
  }
  bool calculating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final profile = AppScope.of(context).session.profile;
    final address = profile?.billing ?? const AddressData();
    fields = {
      'first_name': TextEditingController(text: address.firstName),
      'last_name': TextEditingController(text: address.lastName),
      'company': TextEditingController(text: address.company),
      'address_1': TextEditingController(text: address.address1),
      'city': TextEditingController(text: address.city),
      'state': TextEditingController(text: address.state),
      'postcode': TextEditingController(text: address.postcode),
      'email': TextEditingController(
        text: address.email.isEmpty ? profile?.email : address.email,
      ),
      'phone': TextEditingController(text: address.phone),
      'note': TextEditingController(),
    };
  }

  @override
  void dispose() {
    if (initialized) {
      for (final controller in fields.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  AddressData get address => AddressData(
    firstName: fields['first_name']!.text.trim(),
    lastName: fields['last_name']!.text.trim(),
    company: fields['company']!.text.trim(),
    address1: fields['address_1']!.text.trim(),
    city: fields['city']!.text.trim(),
    state: fields['state']!.text.trim(),
    postcode: fields['postcode']!.text.trim(),
    country: 'RU',
    email: fields['email']!.text.trim(),
    phone: fields['phone']!.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: ListenableBuilder(
        listenable: services.cart,
        builder: (context, _) => Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field('first_name', 'Имя'),
              _field('last_name', 'Фамилия'),
              _field('company', 'Компания', required: false),
              _field('phone', 'Телефон', keyboard: TextInputType.phone),
              _field('email', 'Email', keyboard: TextInputType.emailAddress),
              _field('city', 'Город'),
              _field('address_1', 'Адрес'),
              _field('state', 'Регион', required: false),
              _field('postcode', 'Индекс', required: false),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: calculating || services.cart.busy
                    ? null
                    : _calculateDelivery,
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('Рассчитать доставку'),
              ),
              if (services.cart.cart.shippingRates.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'Способ доставки',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                ...services.cart.cart.shippingRates.map(
                  (rate) => RadioListTile<String>(
                    value: rate.rateId,
                    groupValue:
                        services.cart.cart.shippingRates
                            .where((item) => item.selected)
                            .map((item) => item.rateId)
                            .firstOrNull,
                    title: Text(rate.name),
                    subtitle: Text(
                      formatMoney(
                        rate.price,
                        symbol: services.cart.cart.currencySymbol,
                        decimals: services.cart.cart.currencyDecimals,
                      ),
                    ),
                    onChanged: (value) async {
                      if (value == null || services.cart.busy) return;
                      await services.cart.selectShipping(value);
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (services.cart.cart.needsPayment)
                if (selectedPayment == null)
                  const Text('Нет доступных способов оплаты. Свяжитесь с нами.')
                else
                  DropdownButtonFormField<String>(
                    key: ValueKey(selectedPayment),
                    initialValue: selectedPayment,
                    decoration: const InputDecoration(labelText: 'Оплата'),
                    items: services.cart.cart.methods
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text(item.title),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => paymentMethod = value),
                  ),
              const SizedBox(height: 12),
              TextField(
                controller: fields['note'],
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Комментарий'),
              ),
              if (services.cart.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  services.cart.error!,
                  style: const TextStyle(color: Color(0xFFDC2626)),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed:
                    services.cart.busy ||
                        calculating ||
                        services.cart.cart.isEmpty ||
                        selectedPayment == null
                    ? null
                    : _placeOrder,
                child: services.cart.busy
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Оформить на ${formatMoney(services.cart.cart.total, symbol: services.cart.cart.currencySymbol, decimals: services.cart.cart.currencyDecimals)}',
                      ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Данные карты приложение не запрашивает и не хранит. Карточные платежи будут подключаться отдельным официальным SDK.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String key,
    String label, {
    bool required = true,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: fields[key],
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (value) =>
                value == null || value.trim().isEmpty ? 'Заполните поле' : null
          : null,
    ),
  );

  Future<void> _calculateDelivery() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => calculating = true);
    try {
      await AppScope.of(context).cart.updateCustomer(address, address);
    } finally {
      if (mounted) setState(() => calculating = false);
    }
  }

  Future<void> _placeOrder() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final services = AppScope.of(context);
    try {
      final method = selectedPayment;
      if (services.cart.busy || calculating || method == null) return;
      final result = await services.cart.checkout(
        billing: address,
        shipping: address,
        paymentMethod: method,
        note: fields['note']!.text.trim(),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Заказ оформлен'),
          content: Text(
            'Номер заказа: ${result.orderId}\nСтатус: ${result.status}',
          ),
          actions: [
            if (result.redirectUrl.isNotEmpty)
              TextButton(
                onPressed: () => launchUrl(Uri.parse(result.redirectUrl)),
                child: const Text('Продолжить оплату'),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Готово'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on Exception catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(exception.toString())));
      }
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
