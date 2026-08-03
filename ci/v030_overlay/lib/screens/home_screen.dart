// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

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
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onOpenTab, super.key});

  final ValueChanged<int> onOpenTab;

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
                  ),
                ),
                SliverToBoxAdapter(
                  child: _BannerCarousel(
                    banners: content.banners,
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
                if (content.banners.length > 1)
                  SliverToBoxAdapter(
                    child: _WidePromo(
                      banner: content.banners[1],
                      onTap: () => _handleAction(
                        context,
                        content.banners[1].actionType,
                        content.banners[1].actionValue,
                      ),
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
            MaterialPageRoute<void>(
              builder: (_) => const ContactsScreen(),
            ),
          );
        }
        return;
      case 'favorites':
        onOpenTab(2);
        return;
      case 'cart':
        onOpenTab(3);
        return;
      case 'profile':
      case 'orders':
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
  const _Header({required this.appName, required this.onSearch});

  final String appName;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    'assets/images/okean_logo.png',
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appName,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'Продукты для дома и бизнеса',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Центр уведомлений добавим следующим этапом.',
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: onSearch,
              child: Ink(
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F8),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Row(
                  children: [
                    SizedBox(width: 16),
                    Icon(Icons.search_rounded, color: AppTheme.blue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Найти товар или артикул',
                        style: TextStyle(color: Color(0xFF677386)),
                      ),
                    ),
                    Icon(Icons.qr_code_scanner_rounded),
                    SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _BannerCarousel extends StatelessWidget {
  const _BannerCarousel({required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 190,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.92),
        itemCount: banners.length,
        itemBuilder: (context, index) {
          final banner = banners[index];
          return Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 10, 4),
            child: _BannerCard(banner: banner, onTap: () => onTap(banner)),
          );
        },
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
    final color = _hexColor(banner.background, AppTheme.navy);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (banner.imageUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: banner.imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.96),
                    color.withValues(alpha: 0.62),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 235),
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
                          fontSize: 23,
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
                        Text(
                          banner.buttonLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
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
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.items, required this.onTap});

  final List<HomeActionItem> items;
  final ValueChanged<HomeActionItem> onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.take(8).length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.88,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onTap(item),
              child: Ink(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x1206172F)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(_iconFor(item.icon), color: AppTheme.blue),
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
  const _CategoryStrip({required this.categories, required this.onTap});

  final List<ProductCategory> categories;
  final ValueChanged<ProductCategory> onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Категории',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 112,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.take(10).length,
                separatorBuilder: (_, _) => const SizedBox(width: 11),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return SizedBox(
                    width: 78,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => onTap(category),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F4F9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: category.image == null
                                ? const Icon(Icons.set_meal_outlined)
                                : CachedNetworkImage(
                                    imageUrl: category.image!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, _, _) =>
                                        const Icon(Icons.set_meal_outlined),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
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
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                TextButton(onPressed: onOpenAll, child: const Text('Все')),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 294,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _CompactProductCard(
                product: products[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactProductCard extends StatelessWidget {
  const _CompactProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return SizedBox(
      width: 168,
      child: Card(
        clipBehavior: Clip.antiAlias,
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
                    ColoredBox(
                      color: const Color(0xFFF1F4F8),
                      child: product.imageUrl == null
                          ? const Icon(Icons.set_meal_outlined, size: 44)
                          : CachedNetworkImage(
                              imageUrl: product.imageUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) =>
                                  const Icon(Icons.broken_image_outlined),
                            ),
                    ),
                    if (product.onSale)
                      const Positioned(
                        left: 8,
                        top: 8,
                        child: _SaleBadge(),
                      ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: ListenableBuilder(
                        listenable: services.favorites,
                        builder: (context, _) => IconButton.filledTonal(
                          visualDensity: VisualDensity.compact,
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
                                ? Colors.red
                                : null,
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
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatMoney(
                        product.price,
                        symbol: product.currencySymbol,
                      ),
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: product.purchasable && product.inStock
                            ? () async {
                                await services.cart.add(product.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Товар добавлен в корзину.',
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.add_shopping_cart, size: 17),
                        label: const Text('В корзину'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class _WidePromo extends StatelessWidget {
  const _WidePromo({required this.banner, required this.onTap});

  final HomeBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: SizedBox(
          height: 126,
          child: _BannerCard(banner: banner, onTap: onTap),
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
            color: AppTheme.navy,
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
                    child: FilledButton.tonalIcon(
                      onPressed: onDelivery,
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: const Text('Доставка'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onManagers,
                      icon: const Icon(Icons.support_agent),
                      label: const Text('Менеджеры'),
                    ),
                  ),
                ],
              ),
            ],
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
      _ => Icons.grid_view_rounded,
    };

Color _hexColor(String value, Color fallback) {
  final normalized = value.replaceAll('#', '').trim();
  if (normalized.length != 6) return fallback;
  final parsed = int.tryParse('FF$normalized', radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
