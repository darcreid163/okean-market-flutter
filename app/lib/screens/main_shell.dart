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

  final searchFocus = FocusNode();

  @override
  void dispose() {
    searchFocus.dispose();
    super.dispose();
  }

  void openSearch() {
    openTab(1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && index == 1) searchFocus.requestFocus();
    });
  }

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
    searchFocus.unfocus();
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
        onSearch: openSearch,
        assistantVisible: assistantVisible,
        onAssistantVisibilityChanged: setAssistantVisible,
        onOpenDiscoverTab: openDiscoverTab,
      ),
      ListenableBuilder(
        listenable: services.session,
        builder: (context, _) => CatalogScreen(
          key: ValueKey(services.session.profile?.id),
          searchFocus: searchFocus,
        ),
      ),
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
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              selectedIcon: Badge.count(
                count: services.cart.cart.itemCount,
                isLabelVisible: services.cart.cart.itemCount > 0,
                child: const Icon(Icons.shopping_bag_rounded),
              ),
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
