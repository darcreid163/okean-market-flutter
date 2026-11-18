// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/app_scope.dart';
import 'core/app_services.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';

class OkeanMarketApp extends StatefulWidget {
  const OkeanMarketApp({super.key});

  @override
  State<OkeanMarketApp> createState() => _OkeanMarketAppState();
}

class _OkeanMarketAppState extends State<OkeanMarketApp> {
  late Future<AppServices> _future;

  @override
  void initState() {
    super.initState();
    _future = AppServices.create();
  }

  void _retry() {
    setState(() => _future = AppServices.create());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppServices>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _material(const SplashScreen());
        }
        if (snapshot.hasError || snapshot.data == null) {
          return _material(
            _StartupErrorScreen(
              message:
                  snapshot.error?.toString() ??
                  'Не удалось подготовить приложение.',
              onRetry: _retry,
            ),
          );
        }

        final services = snapshot.data!;
        final runtime = services.runtime;
        Widget home = const MainShell();
        if (runtime.maintenance) {
          home = _BlockedScreen(
            icon: Icons.construction_rounded,
            title: 'Технические работы',
            message: runtime.message.isEmpty
                ? 'Приложение временно недоступно. Мы скоро вернёмся.'
                : runtime.message,
            buttonLabel: 'Проверить снова',
            onPressed: _retry,
          );
        } else if (runtime.requiresUpdate) {
          home = _BlockedScreen(
            icon: Icons.system_update_alt_rounded,
            title: 'Нужно обновление',
            message: runtime.message.isEmpty
                ? 'Установите новую версию Океан.Маркет, чтобы продолжить.'
                : runtime.message,
            buttonLabel: 'Скачать обновление',
            onPressed: runtime.downloadUrl.isEmpty
                ? _retry
                : () async {
                    final uri = Uri.tryParse(runtime.downloadUrl);
                    if (uri != null) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
          );
        }

        // AppScope расположен над MaterialApp и Navigator. Поэтому все новые
        // маршруты — карточки товаров, заказы и статьи — получают те же сервисы.
        return AppScope(services: services, child: _material(home));
      },
    );
  }

  MaterialApp _material(Widget home) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Океан.Маркет',
    theme: AppTheme.light(),
    home: home,
  );
}

class _BlockedScreen extends StatelessWidget {
  const _BlockedScreen({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF9FBFF), Color(0xFFEAF2FF)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 72, color: AppTheme.blue),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 22),
                  FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 64),
              const SizedBox(height: 16),
              Text(
                'Не удалось открыть Океан.Маркет',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
