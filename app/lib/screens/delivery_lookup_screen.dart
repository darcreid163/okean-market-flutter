import 'package:flutter/material.dart';
import 'contacts_screen.dart';

class DeliveryLookupScreen extends StatelessWidget {
  const DeliveryLookupScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Получение заказа')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ListTile(
          leading: Icon(Icons.local_shipping_outlined),
          title: Text('Доставка по адресу'),
          subtitle: Text(
            'Укажите город и адрес при оформлении. Стоимость и время согласует менеджер.',
          ),
        ),
        const ListTile(
          leading: Icon(Icons.storefront_outlined),
          title: Text('Самовывоз'),
          subtitle: Text(
            'Укажите самовывоз в комментарии и дождитесь подтверждения готовности заказа.',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ContactsScreen()),
          ),
          child: const Text('Связаться с менеджером'),
        ),
      ],
    ),
  );
}
