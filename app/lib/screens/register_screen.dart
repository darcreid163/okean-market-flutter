// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../widgets/brand_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  bool hiddenPassword = true;
  bool hiddenConfirm = true;
  bool agreed = true;
  String? formError;

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final services = AppScope.of(context);
    FocusScope.of(context).unfocus();

    final emailValue = email.text.trim();
    final passwordValue = password.text;
    final confirmValue = confirmPassword.text;

    if (emailValue.isEmpty || !emailValue.contains('@')) {
      setState(() => formError = 'Укажите корректный email.');
      return;
    }
    if (passwordValue.length < 8) {
      setState(() => formError = 'Пароль должен содержать минимум 8 символов.');
      return;
    }
    if (passwordValue != confirmValue) {
      setState(() => formError = 'Пароли не совпадают.');
      return;
    }
    if (!agreed) {
      setState(() => formError = 'Подтвердите согласие на обработку данных.');
      return;
    }

    setState(() => formError = null);
    final ok = await services.session.register(
      firstName: firstName.text.trim(),
      lastName: lastName.text.trim(),
      email: emailValue,
      phone: phone.text.trim(),
      password: passwordValue,
    );

    if (!mounted) return;

    if (ok) {
      await services.afterLogin();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Регистрация завершена. Добро пожаловать в Океан.Маркет!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Регистрация')),
      body: ListenableBuilder(
        listenable: services.session,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const BrandLogo(
              size: 64,
              showText: true,
              subtitle:
                  'Создайте аккаунт для заказов, избранного и персональных условий',
              alignment: CrossAxisAlignment.start,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(color: AppTheme.stroke),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Новый аккаунт Океан.Маркет',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'После регистрации можно оформлять заказы, видеть историю покупок и работать с избранным. Оптовый статус назначается отдельно после согласования с менеджером.',
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: firstName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Имя'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lastName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Фамилия'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Телефон'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: hiddenPassword,
                    decoration: InputDecoration(
                      labelText: 'Пароль *',
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => hiddenPassword = !hiddenPassword),
                        icon: Icon(
                          hiddenPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPassword,
                    obscureText: hiddenConfirm,
                    decoration: InputDecoration(
                      labelText: 'Повторите пароль *',
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => hiddenConfirm = !hiddenConfirm),
                        icon: Icon(
                          hiddenConfirm
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  CheckboxListTile(
                    value: agreed,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) =>
                        setState(() => agreed = value ?? false),
                    title: const Text(
                      'Согласен на обработку контактных данных для оформления заказов и обратной связи.',
                      style: TextStyle(fontSize: 13.5),
                    ),
                  ),
                  if (formError != null || services.session.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      formError ?? services.session.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: services.session.loading ? null : _submit,
                    child: services.session.loading
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Создать аккаунт'),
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
