// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme/app_theme.dart';
import '../widgets/async_state.dart';
import 'blog_post_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({required this.onOpenCatalog, super.key});

  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Разделы'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Категории'),
              Tab(text: 'Бренды'),
              Tab(text: 'Блог'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListenableBuilder(
              listenable: services.catalog,
              builder: (context, _) {
                final catalog = services.catalog;
                final items = catalog.categories;
                if (catalog.categoriesLoading && items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (catalog.categoriesError != null && items.isEmpty) {
                  return ErrorState(
                    message: catalog.categoriesError!,
                    onRetry: catalog.loadCategories,
                  );
                }
                if (items.isEmpty) {
                  return ErrorState(
                    message: 'Категории пока не найдены.',
                    onRetry: catalog.loadCategories,
                  );
                }
                return RefreshIndicator(
                  onRefresh: catalog.loadCategories,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 82,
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
                          await services.catalog.reload(category: item.slug);
                          onOpenCatalog();
                        },
                      );
                    },
                  ),
                );
              },
            ),
            ListenableBuilder(
              listenable: services.discovery,
              builder: (context, _) {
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
                    subtitle:
                        'Проверьте настройку таксономии брендов в App Console.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: controller.loadBrands,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 82,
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
                          await services.catalog.reload(brand: item.slug);
                          onOpenCatalog();
                        },
                      );
                    },
                  ),
                );
              },
            ),
            ListenableBuilder(
              listenable: services.discovery,
              builder: (context, _) {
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
                  onRefresh: controller.loadPosts,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 112,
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
              },
            ),
          ],
        ),
      ),
    );
  }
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
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x1406172F)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 62,
                  height: double.infinity,
                  child: image.isEmpty
                      ? ColoredBox(
                          color: const Color(0xFFF0F4F9),
                          child: Icon(icon, color: AppTheme.blue, size: 28),
                        )
                      : CachedNetworkImage(
                          imageUrl: image,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => ColoredBox(
                            color: const Color(0xFFF0F4F9),
                            child: Icon(icon, color: AppTheme.blue, size: 28),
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
                            color: AppTheme.navy,
                            fontSize: 12.5,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF687587),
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
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x1406172F)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  height: double.infinity,
                  child: image.isEmpty
                      ? const ColoredBox(
                          color: Color(0xFFF0F4F9),
                          child: Icon(
                            Icons.article_outlined,
                            color: AppTheme.blue,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: image,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => const ColoredBox(
                            color: Color(0xFFF0F4F9),
                            child: Icon(
                              Icons.article_outlined,
                              color: AppTheme.blue,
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
                            color: AppTheme.navy,
                            fontSize: 11.7,
                            height: 1.08,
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
                              color: Color(0xFF687587),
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
