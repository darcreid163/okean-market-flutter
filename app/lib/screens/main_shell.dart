// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_scope.dart';
import '../widgets/assistant_dock.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _assistantVisibleKey = 'okean_assistant_visible';

  int index = 0;
  int discoverTab = 0;
  bool assistantVisible = true;

  @override
  void initState() {
    super.initState();
    _restoreAssistantVisibility();
  }

  Future<void> _restoreAssistantVisibility() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(
      () =>
          assistantVisible = preferences.getBool(_assistantVisibleKey) ?? true,
    );
  }

  Future<void> setAssistantVisible(bool value) async {
    if (assistantVisible == value) return;
    setState(() => assistantVisible = value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_assistantVisibleKey, value);
  }

  void openTab(int value) {
    if (value < 0 || value > 4) return;
    setState(() => index = value);
  }

  void openDiscoverTab(int initialTab) {
    if (initialTab < 0 || initialTab > 2) return;
    setState(() {
      discoverTab = initialTab;
      index = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final pages = [
      HomeScreen(
        onOpenTab: openTab,
        assistantVisible: assistantVisible,
        onAssistantVisibilityChanged: setAssistantVisible,
        onOpenDiscoverTab: openDiscoverTab,
      ),
      const CatalogScreen(),
      DiscoverScreen(initialTab: discoverTab, onOpenCatalog: () => openTab(1)),
      const CartScreen(),
      const ProfileScreen(),
    ];

    return ListenableBuilder(
      listenable: services.cart,
      builder: (context, _) => Scaffold(
        body: Stack(
          children: [
            SafeArea(
              child: IndexedStack(index: index, children: pages),
            ),
            if (assistantVisible) const AssistantDock(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: openTab,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Главная',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Каталог',
            ),
            const NavigationDestination(
              icon: Icon(Icons.widgets_outlined),
              selectedIcon: Icon(Icons.widgets_rounded),
              label: 'Разделы',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: services.cart.cart.itemCount > 0,
                label: Text('${services.cart.cart.itemCount}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: const Icon(Icons.shopping_cart),
              label: 'Корзина',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Профиль',
            ),
          ],
        ),
      ),
    );
  }
}
