// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/json_read.dart';

class ManagerContact {
  const ManagerContact({
    required this.id,
    required this.name,
    this.role = 'Менеджер',
    this.phone = '',
    this.phoneDisplay = '',
    this.email = '',
    this.telegram = '',
    this.telegramLabel = '',
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final String phoneDisplay;
  final String email;
  final String telegram;
  final String telegramLabel;

  factory ManagerContact.fromJson(Map<String, dynamic> json) => ManagerContact(
    id: readString(json['id']),
    name: readString(json['name']),
    role: readString(json['role'], 'Менеджер'),
    phone: readString(json['phone']),
    phoneDisplay: readString(json['phone_display']),
    email: readString(json['email']),
    telegram: readString(json['telegram']),
    telegramLabel: readString(json['telegram_label']),
  );
}
