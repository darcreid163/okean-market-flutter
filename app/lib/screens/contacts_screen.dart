// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_scope.dart';
import '../models/manager_contact.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).mobileApi;
    return Scaffold(
      appBar: AppBar(title: const Text('Менеджеры')),
      body: FutureBuilder<List<ManagerContact>>(
        future: api.managers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final manager = snapshot.data![index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        manager.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(manager.role),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (manager.phone.isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(
                                Uri(scheme: 'tel', path: manager.phone),
                              ),
                              icon: const Icon(Icons.phone),
                              label: Text(manager.phoneDisplay),
                            ),
                          if (manager.email.isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(
                                Uri(scheme: 'mailto', path: manager.email),
                              ),
                              icon: const Icon(Icons.email_outlined),
                              label: const Text('Email'),
                            ),
                          if (manager.telegram.isNotEmpty)
                            FilledButton.tonalIcon(
                              onPressed: () =>
                                  launchUrl(Uri.parse(manager.telegram)),
                              icon: const Icon(Icons.send_outlined),
                              label: Text(manager.telegramLabel),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
