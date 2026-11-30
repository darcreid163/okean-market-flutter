// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/money.dart';
import '../models/home_content.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import 'contacts_screen.dart';
import 'delivery_lookup_screen.dart';
import 'favorites_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onOpenTab,
    required this.assistantVisible,
    required this.onAssistantVisibilityChanged,
    this.onOpenDiscoverTab,
    super.key,
  });

  final ValueChanged<int> onOpenTab;
  final bool assistantVisible;
  final ValueChanged<bool> onAssistantVisibilityChanged;

  /// Opens the "Разделы" tab with a concrete inner tab:
  /// 0 — categories, 1 — brands, 2 — blog.
  final void Function(int initialTab)? onOpenDiscoverTab;

  void _openDiscover(int initialTab) {
    if (onOpenDiscoverTab != null) {
      onOpenDiscoverTab!(initialTab);
    } else {
      onOpenTab(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.home,
      builder: (context, _) => ListenableBuilder(
        listenable: services.catalog,
        builder: (context, _) {
          final content = services.home.content;
          final products = services.catalog.products;
          final saleProducts = products.where((item) => item.onSale).toList();
          final firstSection = saleProducts.isEmpty ? products : saleProducts;

          return RefreshIndicator(
            color: AppTheme.purple,
            onRefresh: () async {
              await Future.wait([
                services.home.load(),
                services.catalog.reload(),
              ]);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    appName: content.appName,
                    onSearch: () => onOpenTab(1),
                    onCart: () => onOpenTab(3),
                    assistantVisible: assistantVisible,
                    onAssistantVisibilityChanged: onAssistantVisibilityChanged,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _BannerCarousel(
                    banners: content.banners,
                    settings: content.bannerSettings,
                    onTap: (banner) => _handleAction(
                      context,
                      banner.actionType,
                      banner.actionValue,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _QuickActions(
                    items: content.quickActions,
                    onTap: (item) => _handleAction(
                      context,
                      item.actionType,
                      item.actionValue,
                    ),
                  ),
                ),
                if (services.catalog.categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _CategoryStrip(
                      categories: services.catalog.categories,
                      onTap: (category) async {
                        await services.catalog.reload(category: category.slug);
                        onOpenTab(1);
                      },
                      onOpenAll: () => _openDiscover(0),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: _ProductShelf(
                    title: content.sections.isEmpty
                        ? 'Выгодно сейчас'
                        : content.sections.first.title,
                    subtitle: content.sections.isEmpty
                        ? 'Актуальные предложения каталога'
                        : content.sections.first.subtitle,
                    products: firstSection.take(10).toList(growable: false),
                    onOpenAll: () => onOpenTab(1),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ProductShelf(
                    title: content.sections.length > 1
                        ? content.sections[1].title
                        : 'Популярное',
                    subtitle: content.sections.length > 1
                        ? content.sections[1].subtitle
                        : 'Часто выбирают покупатели',
                    products: products.skip(4).take(10).toList(growable: false),
                    onOpenAll: () => onOpenTab(1),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ServiceBlock(
                    supportText: content.supportText,
                    onDelivery: () => _handleAction(context, 'delivery', ''),
                    onManagers: () => _handleAction(context, 'managers', ''),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    String type,
    String value,
  ) async {
    final services = AppScope.of(context);
    switch (type) {
      case 'category':
        await services.catalog.reload(category: value);
        onOpenTab(1);
        return;
      case 'product':
        final productId = int.tryParse(value);
        if (productId != null && context.mounted) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailScreen(productId: productId),
            ),
          );
        }
        return;
      case 'delivery':
        if (context.mounted) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const DeliveryLookupScreen(),
            ),
          );
        }
        return;
      case 'managers':
        if (context.mounted) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const ContactsScreen()),
          );
        }
        return;
      case 'categories':
        _openDiscover(0);
        return;
      case 'brands':
        _openDiscover(1);
        return;
      case 'blog':
        _openDiscover(2);
        return;
      case 'favorites':
        if (context.mounted) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const FavoritesScreen()),
          );
        }
        return;
      case 'cart':
        onOpenTab(3);
        return;
      case 'orders':
        if (context.mounted) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
          );
        }
        return;
      case 'assistant':
        if (!assistantVisible) {
          onAssistantVisibilityChanged(true);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Океан.Ассистент доступен справа внизу.'),
          ),
        );
        return;
      case 'profile':
        onOpenTab(4);
        return;
      case 'url':
        final uri = Uri.tryParse(value);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return;
      case 'catalog':
      default:
        onOpenTab(1);
        return;
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.appName,
    required this.onSearch,
    required this.onCart,
    required this.assistantVisible,
    required this.onAssistantVisibilityChanged,
  });

  final String appName;
  final VoidCallback onSearch;
  final VoidCallback onCart;
  final bool assistantVisible;
  final ValueChanged<bool> onAssistantVisibilityChanged;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: AppTheme.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/okean_logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        'ОМ',
                        style: TextStyle(
                          color: AppTheme.purple,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Продукты для дома и бизнеса',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _HeaderIcon(
                    icon: Icons.shopping_bag_outlined,
                    tooltip: 'Корзина',
                    onTap: onCart,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Меню главного экрана',
                  color: Colors.white,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: Colors.white,
                  ),
                  onSelected: (value) {
                    if (value == 'assistant') {
                      onAssistantVisibilityChanged(!assistantVisible);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            assistantVisible
                                ? 'Кнопка Океан.Ассистента скрыта.'
                                : 'Кнопка Океан.Ассистента показана.',
                          ),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      value: 'assistant',
                      child: Row(
                        children: [
                          Icon(
                            assistantVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppTheme.purple,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              assistantVisible
                                  ? 'Скрыть Океан.Ассистент'
                                  : 'Показать Океан.Ассистент',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSearch,
                child: const SizedBox(
                  height: 54,
                  child: Row(
                    children: [
                      SizedBox(width: 16),
                      Icon(Icons.search_rounded, color: AppTheme.purple),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Найти товар или артикул',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppTheme.purpleAccent,
                      ),
                      SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                _HeaderChip(
                  icon: Icons.local_shipping_outlined,
                  label: 'Доставка по городу',
                ),
                SizedBox(width: 8),
                _HeaderChip(
                  icon: Icons.verified_outlined,
                  label: 'Оптовые цены',
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon, color: Colors.white),
  );
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({
    required this.banners,
    required this.settings,
    required this.onTap,
  });

  final List<HomeBanner> banners;
  final HomeBannerSettings settings;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.92);
    _configureTimer();
  }

  @override
  void didUpdateWidget(covariant _BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length ||
        oldWidget.settings.autoplay != widget.settings.autoplay ||
        oldWidget.settings.intervalSeconds != widget.settings.intervalSeconds) {
      if (_index >= widget.banners.length) _index = 0;
      _configureTimer();
    }
  }

  void _configureTimer() {
    _timer?.cancel();
    if (!widget.settings.autoplay || widget.banners.length < 2) return;
    _timer = Timer.periodic(
      Duration(seconds: widget.settings.intervalSeconds),
      (_) {
        if (!mounted || !_controller.hasClients || widget.banners.isEmpty) {
          return;
        }
        final next = (_index + 1) % widget.banners.length;
        _controller.animateToPage(
          next,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 196,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (value) {
                if (!mounted) return;
                setState(() => _index = value);
              },
              itemBuilder: (context, index) {
                final banner = widget.banners[index];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 10, 4),
                  child: _BannerCard(
                    banner: banner,
                    onTap: () => widget.onTap(banner),
                  ),
                );
              },
            ),
          ),
          if (widget.settings.showIndicators && widget.banners.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.banners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: index == _index ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == _index
                          ? AppTheme.purple
                          : const Color(0xFFD9CFF0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.onTap});

  final HomeBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final custom = _hexColor(banner.background, AppTheme.purpleDark);
    final useBrandGradient =
        banner.background.isEmpty || banner.background == '#06172F';
    final colors = useBrandGradient
        ? const [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFA855F7)]
        : [custom, Color.lerp(custom, AppTheme.purpleAccent, 0.45)!, custom];
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (banner.imageUrl.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.52,
                    child: CachedNetworkImage(
                      imageUrl: banner.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.first.withValues(alpha: 0.96),
                      colors.first.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                right: -28,
                top: -34,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: 44,
                bottom: -54,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 238),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (banner.badge.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              banner.badge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          banner.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            height: 1.03,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (banner.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            banner.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                        if (banner.buttonLabel.isNotEmpty) ...[
                          const SizedBox(height: 13),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              banner.buttonLabel,
                              style: const TextStyle(
                                color: AppTheme.purple,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.items, required this.onTap});

  final List<HomeActionItem> items;
  final ValueChanged<HomeActionItem> onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.take(8).length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onTap(item),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.stroke),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A2E1065),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.purpleLight,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(_iconFor(item.icon), color: AppTheme.purple),
                ),
                const SizedBox(height: 7),
                Text(
                  item.title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.categories,
    required this.onTap,
    required this.onOpenAll,
  });

  final List<ProductCategory> categories;
  final ValueChanged<ProductCategory> onTap;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      children: [
        _SectionHeader(
          title: 'Категории',
          subtitle: 'Выберите раздел каталога',
          actionLabel: 'Все',
          onAction: onOpenAll,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 116,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 11),
            itemBuilder: (context, index) {
              final category = categories[index];
              return SizedBox(
                width: 82,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(category),
                  child: Column(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppTheme.stroke),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0F2E1065),
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: category.image == null
                            ? const Icon(
                                Icons.set_meal_outlined,
                                color: AppTheme.purple,
                              )
                            : CachedNetworkImage(
                                imageUrl: category.image!,
                                fit: BoxFit.contain,
                                errorWidget: (_, _, _) => const Icon(
                                  Icons.set_meal_outlined,
                                  color: AppTheme.purple,
                                ),
                              ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        category.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
            ],
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.purple,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(actionLabel),
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ProductShelf extends StatelessWidget {
  const _ProductShelf({
    required this.title,
    required this.subtitle,
    required this.products,
    required this.onOpenAll,
  });

  final String title;
  final String subtitle;
  final List<Product> products;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        children: [
          _SectionHeader(
            title: title,
            subtitle: subtitle,
            actionLabel: 'Смотреть все',
            onAction: onOpenAll,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 292,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _ShelfProductCard(product: products[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShelfProductCard extends StatelessWidget {
  const _ShelfProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return SizedBox(
      width: 172,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.stroke),
          boxShadow: AppTheme.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProductDetailScreen(productId: product.id),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: AppTheme.purpleSoft,
                        padding: const EdgeInsets.all(10),
                        child: product.imageUrl == null
                            ? const Icon(
                                Icons.set_meal_outlined,
                                size: 46,
                                color: AppTheme.purpleAccent,
                              )
                            : CachedNetworkImage(
                                imageUrl: product.imageUrl!,
                                fit: BoxFit.contain,
                                errorWidget: (_, _, _) => const Icon(
                                  Icons.broken_image_outlined,
                                  color: AppTheme.purpleAccent,
                                ),
                              ),
                      ),
                      if (product.onSale)
                        const Positioned(left: 8, top: 8, child: _SaleBadge()),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: ListenableBuilder(
                          listenable: services.favorites,
                          builder: (context, _) => Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            child: IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Избранное',
                              onPressed: () => services.favorites.toggle(
                                product,
                                authenticated: services.session.authenticated,
                              ),
                              icon: Icon(
                                services.favorites.contains(product.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 19,
                                color: services.favorites.contains(product.id)
                                    ? AppTheme.pink
                                    : AppTheme.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              formatMoney(
                                product.price,
                                symbol: product.currencySymbol,
                                decimals: product.currencyDecimals,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.purpleDeep,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          ListenableBuilder(
                            listenable: services.cart,
                            builder: (context, _) => _AddButton(
                              enabled:
                                  product.purchasable &&
                                  product.inStock &&
                                  !services.cart.mutating,
                              onTap: () async {
                                final ok = await services.cart.add(product.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'Товар добавлен в корзину.'
                                          : services.cart.error ??
                                                'Не удалось добавить товар.',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: enabled ? AppTheme.purple : AppTheme.purpleLight,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          Icons.add_shopping_cart_rounded,
          size: 18,
          color: enabled ? Colors.white : AppTheme.purpleAccent,
        ),
      ),
    ),
  );
}

class _SaleBadge extends StatelessWidget {
  const _SaleBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.orange,
      borderRadius: BorderRadius.circular(99),
    ),
    child: const Text(
      'Выгодно',
      style: TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _ServiceBlock extends StatelessWidget {
  const _ServiceBlock({
    required this.supportText,
    required this.onDelivery,
    required this.onManagers,
  });

  final String supportText;
  final VoidCallback onDelivery;
  final VoidCallback onManagers;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.promoGradient,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Океан.Маркет рядом',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            supportText,
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ServiceButton(
                  icon: Icons.local_shipping_outlined,
                  label: 'Доставка',
                  onTap: onDelivery,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ServiceButton(
                  icon: Icons.support_agent,
                  label: 'Менеджеры',
                  onTap: onManagers,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ServiceButton extends StatelessWidget {
  const _ServiceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.16),
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

IconData _iconFor(String value) => switch (value) {
  'truck' => Icons.local_shipping_outlined,
  'discount' => Icons.local_offer_outlined,
  'business' => Icons.business_outlined,
  'support' => Icons.support_agent,
  'favorite' => Icons.favorite_border,
  'cart' => Icons.shopping_cart_outlined,
  'orders' => Icons.receipt_long_outlined,
  'profile' => Icons.person_outline,
  'categories' => Icons.category_outlined,
  'brands' => Icons.sell_outlined,
  'blog' => Icons.article_outlined,
  'assistant' => Icons.forum_outlined,
  _ => Icons.grid_view_rounded,
};

Color _hexColor(String value, Color fallback) {
  final normalized = value.replaceAll('#', '').trim();
  if (normalized.length != 6) return fallback;
  final parsed = int.tryParse('FF$normalized', radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
