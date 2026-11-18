// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../models/user_profile.dart';
import '../widgets/brand_logo.dart';
import 'favorites_screen.dart';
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
    final initial = displayName.isEmpty ? 'О' : displayName[0].toUpperCase();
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
              'Профиль',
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
      const _InfoTile(
        icon: Icons.local_shipping_outlined,
        title: 'Доставка и самовывоз',
        subtitle: 'Проверяйте маршруты и стоимость доставки.',
      ),
      const SizedBox(height: 10),
      const _InfoTile(
        icon: Icons.support_agent_rounded,
        title: 'Менеджеры',
        subtitle: 'Помогут с ассортиментом и оптовыми условиями.',
      ),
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppTheme.stroke),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppTheme.purple),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: AppTheme.muted, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
