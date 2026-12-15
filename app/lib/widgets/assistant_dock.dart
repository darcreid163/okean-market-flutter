// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../models/assistant_data.dart';
import 'brand_logo.dart';
import '../screens/product_detail_screen.dart';

class AssistantDock extends StatefulWidget {
  const AssistantDock({super.key});

  @override
  State<AssistantDock> createState() => _AssistantDockState();
}

class _ChatLine {
  const _ChatLine({required this.text, required this.user});
  final String text;
  final bool user;
}

class _AssistantDockState extends State<AssistantDock> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final lines = <_ChatLine>[
    const _ChatLine(
      text:
          'Здравствуйте! Я Океан.Ассистент. Помогу найти товар, узнать условия доставки, заказ или связаться с менеджером.',
      user: false,
    ),
  ];
  final history = <AssistantHistoryItem>[];

  bool expanded = false;
  bool busy = false;
  String sessionId = '';
  AssistantResponseData? lastResponse;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = input.text.trim();
    if (message.isEmpty || busy) return;
    final api = AppScope.of(context).mobileApi;
    setState(() {
      busy = true;
      lines.add(_ChatLine(text: message, user: true));
      input.clear();
    });
    _scrollBottom();

    try {
      final response = await api.assistantChat(
        message: message,
        history: history.take(12).toList(growable: false),
        sessionId: sessionId,
      );
      if (!mounted) return;
      sessionId = response.sessionId;
      history
        ..add(AssistantHistoryItem(role: 'user', content: message))
        ..add(
          AssistantHistoryItem(role: 'assistant', content: response.answer),
        );
      if (history.length > 16) history.removeRange(0, history.length - 16);
      setState(() {
        lastResponse = response;
        lines.add(_ChatLine(text: response.answer, user: false));
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        lines.add(
          _ChatLine(text: 'Не удалось получить ответ: $error', user: false),
        );
      });
    } finally {
      if (mounted) {
        setState(() => busy = false);
        _scrollBottom();
      }
    }
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final enabled = AppScope.of(context).runtime.feature('assistant');
    if (!enabled) return const SizedBox.shrink();

    if (!expanded) {
      return Positioned(
        right: 12,
        bottom: 86,
        child: FloatingActionButton.small(
          heroTag: 'okean-assistant',
          tooltip: 'Океан.Ассистент',
          onPressed: () => setState(() => expanded = true),
          child: const Icon(Icons.forum_outlined, size: 21),
        ),
      );
    }

    final height = math.min(MediaQuery.sizeOf(context).height * .68, 610.0);
    return Positioned(
      left: 12,
      right: 12,
      bottom: 84,
      height: height,
      child: Material(
        elevation: 18,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.navy, AppTheme.blue],
                ),
              ),
              child: Row(
                children: [
                  const BrandLogo(size: 42),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Океан.Ассистент',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Товары, доставка, заказы и менеджеры',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Свернуть',
                    onPressed: () => setState(() => expanded = false),
                    icon: const Icon(Icons.remove_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.all(12),
                itemCount: lines.length + (lastResponse == null ? 0 : 1),
                itemBuilder: (context, index) {
                  if (index == lines.length && lastResponse != null) {
                    return _AssistantExtras(response: lastResponse!);
                  }
                  final line = lines[index];
                  return Align(
                    alignment: line.user
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 330),
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: line.user
                            ? AppTheme.purpleLight
                            : AppTheme.purpleSoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.stroke),
                      ),
                      child: Text(
                        line.text,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                10,
                8,
                8,
                8 + MediaQuery.paddingOf(context).bottom * .2,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0x1407516D))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Напишите вопрос…',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  IconButton.filled(
                    onPressed: busy ? null : _send,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantExtras extends StatelessWidget {
  const _AssistantExtras({required this.response});
  final AssistantResponseData response;

  @override
  Widget build(BuildContext context) {
    if (response.products.isEmpty && response.actions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (response.products.isNotEmpty) ...[
          const Text(
            'Подходящие товары',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          ...response.products
              .take(4)
              .map(
                (product) => Card(
                  child: ListTile(
                    dense: true,
                    title: Text(product.name, maxLines: 2),
                    subtitle: Text(
                      product.sku.isEmpty
                          ? 'Открыть товар'
                          : 'Арт. ${product.sku}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProductDetailScreen(productId: product.id),
                      ),
                    ),
                  ),
                ),
              ),
        ],
        if (response.actions.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: response.actions
                .take(4)
                .map(
                  (action) => OutlinedButton(
                    onPressed: () async {
                      final uri = Uri.tryParse(action.url);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    child: Text(action.label),
                  ),
                )
                .toList(growable: false),
          ),
      ],
    );
  }
}
