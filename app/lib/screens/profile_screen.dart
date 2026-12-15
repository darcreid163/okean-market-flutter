// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/config/app_config.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../models/user_profile.dart';
import '../widgets/brand_logo.dart';
import 'favorites_screen.dart';
import 'contacts_screen.dart';
import 'delivery_lookup_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'register_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.session,
      builder: (context, _) {
        final profile = services.session.profile;
        return Scaffold(
          backgroundColor: AppTheme.surface,
          body: Column(
            children: [
              _ProfileHero(profile: profile),
              Expanded(
                child: profile == null
                    ? _GuestBody(
                        loading: services.session.loading,
                        onLogin: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        onRegister: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                      )
                    : _SignedInBody(
                        profile: profile,
                        loading: services.session.loading,
                        onOrders: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const OrdersScreen(),
                          ),
                        ),
                        onFavorites: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const FavoritesScreen(),
                          ),
                        ),
                        onLogout: () async {
                          await services.session.logout();
                          await services.afterLogout();
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final displayName = profile?.displayName.isNotEmpty == true
        ? profile!.displayName
        : 'Гость';
    final initial = displayName.isEmpty
        ? 'О'
        : displayName.characters.first.toUpperCase();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      decoration: const BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Личный кабинет',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: profile == null
                      ? const Icon(
                          Icons.person_outline_rounded,
                          color: AppTheme.purple,
                          size: 30,
                        )
                      : Text(
                          initial,
                          style: const TextStyle(
                            color: AppTheme.purple,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.displayName.isNotEmpty == true
                            ? profile!.displayName
                            : 'Личный кабинет',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile?.email.isNotEmpty == true
                            ? profile!.email
                            : 'Войдите, чтобы видеть заказы и избранное',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (profile != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      profile!.isWholesale ? 'Опт' : 'Розница',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestBody extends StatelessWidget {
  const _GuestBody({
    required this.loading,
    required this.onLogin,
    required this.onRegister,
  });

  final bool loading;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(color: AppTheme.stroke),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            const BrandLogo(
              size: 68,
              showText: true,
              subtitle: 'Личный кабинет покупателя',
            ),
            const SizedBox(height: 18),
            const Text(
              'Войдите или зарегистрируйтесь, чтобы видеть заказы, оптовые цены и серверное избранное.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: loading ? null : onLogin,
              icon: const Icon(Icons.login_rounded),
              label: const Text('Войти'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: loading ? null : onRegister,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Регистрация'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const _Shortcuts(),
    ],
  );
}

class _SignedInBody extends StatelessWidget {
  const _SignedInBody({
    required this.profile,
    required this.loading,
    required this.onOrders,
    required this.onFavorites,
    required this.onLogout,
  });

  final UserProfile profile;
  final bool loading;
  final VoidCallback onOrders;
  final VoidCallback onFavorites;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _WooSync(key: ValueKey(profile.id), profile: profile),
      if (profile.shipping.city.isNotEmpty || profile.billing.city.isNotEmpty)
        Card(
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Город доставки'),
            subtitle: Text(
              profile.shipping.city.isNotEmpty
                  ? profile.shipping.city
                  : profile.billing.city,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const DeliveryLookupScreen(),
              ),
            ),
          ),
        ),
      const _Shortcuts(),
      const SizedBox(height: 12),

      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: const CircleAvatar(
            backgroundColor: AppTheme.purpleLight,
            child: Icon(Icons.receipt_long_rounded, color: AppTheme.purple),
          ),
          title: const Text(
            'Мои заказы',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: const Text('История покупок и статусы доставки'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onOrders,
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: const CircleAvatar(
            backgroundColor: AppTheme.purpleLight,
            child: Icon(Icons.favorite_rounded, color: AppTheme.pink),
          ),
          title: const Text(
            'Избранное',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: const Text('Сохранённые товары'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onFavorites,
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: const CircleAvatar(
            backgroundColor: AppTheme.purpleLight,
            child: Icon(Icons.verified_user_outlined, color: AppTheme.purple),
          ),
          title: const Text(
            'Тип покупателя',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            profile.isWholesale ? 'Оптовый покупатель' : 'Розничный покупатель',
          ),
        ),
      ),
      const SizedBox(height: 18),
      OutlinedButton.icon(
        onPressed: loading ? null : onLogout,
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Выйти'),
      ),
    ],
  );
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final link in [
        (
          Icons.local_shipping_outlined,
          'Доставка',
          const DeliveryLookupScreen(),
        ),
        (Icons.support_agent, 'Менеджеры', const ContactsScreen()),
      ])
        Expanded(
          child: Card(
            margin: const EdgeInsets.all(4),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => link.$3),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Icon(link.$1, color: AppTheme.ocean),
                    const SizedBox(height: 6),
                    Text(link.$2, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _WooSync extends StatefulWidget {
  const _WooSync({super.key, required this.profile});
  final UserProfile profile;
  @override
  State<_WooSync> createState() => _WooSyncState();
}

class _WooSyncState extends State<_WooSync> with WidgetsBindingObserver {
  bool busy = false;
  bool external = false;
  String? status;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && external && mounted) {
      external = false;
      sync();
    }
  }

  Future<void> sync() async {
    if (busy) return;
    final services = AppScope.of(context);
    setState(() {
      busy = true;
      status = null;
    });
    try {
      await services.synchronize();
      if (mounted) setState(() => status = 'Данные обновлены');
    } on Exception {
      if (mounted)
        setState(
          () => status =
              'Не удалось обновить все данные. Повторите синхронизацию.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text('Мои данные'),
            subtitle: Text(
              [
                p.billing.phone,
                p.billing.company,
                p.billing.address1,
                p.shipping.address1,
              ].where((x) => x.isNotEmpty).toSet().join(' · '),
            ),
            trailing: IconButton(
              tooltip: 'Обновить данные',
              onPressed: busy ? null : sync,
              icon: const Icon(Icons.sync),
            ),
          ),
          if (busy) const LinearProgressIndicator(),
          if (status != null) Text(status!),
          TextButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Изменить данные на сайте'),
            onPressed: () async {
              external = true;
              try {
                if (!await launchUrl(
                  Uri.parse('${AppConfig.siteUrl}/my-account/'),
                  mode: LaunchMode.externalApplication,
                ))
                  throw Exception();
              } on Exception {
                external = false;
                if (mounted)
                  setState(() => status = 'Не удалось открыть кабинет');
              }
            },
          ),
        ],
      ),
    );
  }
}
