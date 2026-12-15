// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../widgets/market_photos.dart';

import '../core/app_scope.dart';
import '../core/app_services.dart';
import '../core/theme/app_theme.dart';
import '../widgets/async_state.dart';
import 'blog_post_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    required this.onOpenCatalog,
    this.initialTab = 0,
    super.key,
  });

  final VoidCallback onOpenCatalog;
  final int initialTab;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      initialIndex: widget.initialTab.clamp(0, 2),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tabs.animateTo(widget.initialTab.clamp(0, 2));
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          _DiscoverHeader(controller: _tabs),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _buildCategories(context, services),
                _buildBrands(context, services),
                _buildPosts(context, services),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(BuildContext context, AppServices services) {
    final catalog = services.catalog;
    if (catalog.categoriesLoading && catalog.categories.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.categoriesError != null && catalog.categories.isEmpty) {
      return ErrorState(
        message: catalog.categoriesError!,
        onRetry: catalog.loadCategories,
      );
    }
    final items = catalog.categories;
    if (items.isEmpty) {
      return ErrorState(
        message: 'Категории пока не найдены.',
        onRetry: catalog.loadCategories,
      );
    }
    return RefreshIndicator(
      color: AppTheme.purple,
      onRefresh: catalog.loadCategories,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 92,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _CompactImageTile(
            title: item.name,
            subtitle: '${item.count} товаров',
            image: item.image ?? '',
            icon: Icons.category_outlined,
            onTap: () async {
              await services.catalog.reload(
                category: item.slug,
                brand: '',
                query: '',
              );
              widget.onOpenCatalog();
            },
          );
        },
      ),
    );
  }

  Widget _buildBrands(BuildContext context, AppServices services) {
    final controller = services.discovery;
    if (controller.loadingBrands && controller.brands.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.brandsError != null && controller.brands.isEmpty) {
      return ErrorState(
        message: controller.brandsError!,
        onRetry: controller.loadBrands,
      );
    }
    if (controller.brands.isEmpty) {
      return const EmptyState(
        title: 'Бренды пока не найдены',
        subtitle: 'Проверьте настройку таксономии брендов в App Console.',
      );
    }
    return RefreshIndicator(
      color: AppTheme.purple,
      onRefresh: controller.loadBrands,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 92,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: controller.brands.length,
        itemBuilder: (context, index) {
          final item = controller.brands[index];
          return _CompactImageTile(
            title: item.name,
            subtitle: '${item.count} товаров',
            image: item.image,
            icon: Icons.sell_outlined,
            onTap: () async {
              await services.catalog.reload(
                brand: item.slug,
                category: '',
                query: '',
              );
              widget.onOpenCatalog();
            },
          );
        },
      ),
    );
  }

  Widget _buildPosts(BuildContext context, AppServices services) {
    final controller = services.discovery;
    if (controller.loadingPosts && controller.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.postsError != null && controller.posts.isEmpty) {
      return ErrorState(
        message: controller.postsError!,
        onRetry: controller.loadPosts,
      );
    }
    if (controller.posts.isEmpty) {
      return const EmptyState(title: 'Статей пока нет');
    }
    return RefreshIndicator(
      color: AppTheme.purple,
      onRefresh: controller.loadPosts,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 118,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: controller.posts.length,
        itemBuilder: (context, index) {
          final post = controller.posts[index];
          return _CompactPostTile(
            title: post.title,
            excerpt: post.excerpt,
            image: post.image,
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => BlogPostScreen(postId: post.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DiscoverHeader extends StatelessWidget {
  const _DiscoverHeader({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: AppTheme.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
    ),
    child: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Разделы',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Категории, бренды и полезные статьи',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          TabBar(
            controller: controller,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
            tabs: const [
              Tab(height: 40, text: 'Категории'),
              Tab(height: 40, text: 'Бренды'),
              Tab(height: 40, text: 'Блог'),
            ],
          ),
        ],
      ),
    ),
  );
}

class _CompactImageTile extends StatelessWidget {
  const _CompactImageTile({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.stroke),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: double.infinity,
              child: ColoredBox(
                color: AppTheme.purpleSoft,
                child: icon == Icons.category_outlined
                    ? MarketPhoto(title, image)
                    : image.isEmpty
                    ? Icon(icon, color: AppTheme.purple, size: 28)
                    : CachedNetworkImage(
                        imageUrl: image,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) =>
                            Icon(icon, color: AppTheme.purple, size: 28),
                      ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.purpleDeep,
                        fontSize: 12.5,
                        height: 1.08,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CompactPostTile extends StatelessWidget {
  const _CompactPostTile({
    required this.title,
    required this.excerpt,
    required this.image,
    required this.onTap,
  });

  final String title;
  final String excerpt;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.stroke),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: double.infinity,
              child: ColoredBox(
                color: AppTheme.purpleSoft,
                child: image.isEmpty
                    ? const Icon(Icons.article_outlined, color: AppTheme.purple)
                    : CachedNetworkImage(
                        imageUrl: image,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const Icon(
                          Icons.article_outlined,
                          color: AppTheme.purple,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 9, 8, 9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.purpleDeep,
                        fontSize: 11.7,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (excerpt.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        excerpt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 9.8,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
