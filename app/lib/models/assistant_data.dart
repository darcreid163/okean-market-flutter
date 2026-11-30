// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/html_text.dart';
import '../core/utils/json_read.dart';
import 'manager_contact.dart';
import 'product.dart';

class AssistantHistoryItem {
  const AssistantHistoryItem({required this.role, required this.content});
  final String role;
  final String content;

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

class AssistantAction {
  const AssistantAction({
    required this.label,
    required this.url,
    this.type = 'secondary',
  });
  final String label;
  final String url;
  final String type;

  factory AssistantAction.fromJson(Map<String, dynamic> json) =>
      AssistantAction(
        label: decodeHtmlEntities(readString(json['label'])),
        url: readString(json['url']),
        type: readString(json['type'], 'secondary'),
      );
}

class AssistantResponseData {
  const AssistantResponseData({
    required this.answer,
    required this.sessionId,
    this.products = const [],
    this.contacts = const [],
    this.actions = const [],
  });

  final String answer;
  final String sessionId;
  final List<Product> products;
  final List<ManagerContact> contacts;
  final List<AssistantAction> actions;

  factory AssistantResponseData.fromJson(Map<String, dynamic> json) =>
      AssistantResponseData(
        answer: stripHtmlText(readString(json['answer'])),
        sessionId: readString(json['session_id']),
        products: readList(json['products'])
            .map((item) => Product.fromJson(readMap(item)))
            .toList(growable: false),
        contacts: readList(json['contacts'])
            .map((item) => ManagerContact.fromJson(readMap(item)))
            .toList(growable: false),
        actions: readList(json['actions'])
            .map((item) => AssistantAction.fromJson(readMap(item)))
            .where((item) => item.label.isNotEmpty && item.url.isNotEmpty)
            .toList(growable: false),
      );
}
