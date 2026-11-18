// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../widgets/brand_logo.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final login = TextEditingController();
  bool loading = false;
  bool sent = false;
  String? error;

  @override
  void dispose() {
    login.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = login.text.trim();
    if (value.isEmpty) {
      setState(() => error = 'Укажите email или логин.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await AppScope.of(context).mobileApi.requestPasswordReset(value);
      if (!mounted) return;
      setState(() => sent = true);
    } on Exception catch (exception) {
      if (!mounted) return;
      setState(() => error = exception.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Восстановление пароля')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const BrandLogo(
            size: 64,
            showText: true,
            subtitle: 'Безопасное восстановление доступа к аккаунту',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: AppTheme.stroke),
              boxShadow: AppTheme.cardShadow,
            ),
            child: sent
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.mark_email_read_outlined, size: 52),
                      const SizedBox(height: 16),
                      Text(
                        'Проверьте почту',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Если аккаунт с указанными данными существует, WordPress отправил письмо со ссылкой для создания нового пароля. Проверьте также папку «Спам».',
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Вернуться ко входу'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Забыли пароль?',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Укажите email или логин. Мы отправим стандартное письмо WordPress со ссылкой для смены пароля.',
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: login,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => loading ? null : _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Email или логин',
                          prefixIcon: Icon(Icons.alternate_email_rounded),
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Отправить письмо'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
