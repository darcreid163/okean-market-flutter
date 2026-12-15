// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../widgets/async_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.favorites,
      builder: (context, _) {
        final controller = services.favorites;
        return Scaffold(
          appBar: AppBar(title: const Text('Избранное')),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : controller.items.isEmpty
              ? const EmptyState(
                  title: 'Избранное пусто',
                  subtitle: 'Сохраняйте товары сердечком.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: ProductCard.height(context),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: controller.items.length,
                  itemBuilder: (context, index) {
                    final product = controller.items[index];
                    return ProductCard(
                      cart: services.cart,
                      product: product,
                      favorite: true,
                      onOpen: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductDetailScreen(productId: product.id),
                        ),
                      ),
                      onFavorite: () => controller.toggle(
                        product,
                        authenticated: services.session.authenticated,
                      ),
                      onAdd: () => services.cart.add(product.id),
                    );
                  },
                ),
        );
      },
    );
  }
}
