import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([app.catalog, app.cart]),
      builder: (context, _) {
        final favs = app.catalog.favoriteProducts;

        return Scaffold(
          appBar: AppBar(title: const Text('Избранное')),
          body: favs.isEmpty
              ? const EmptyStateView(
                  icon: Icons.favorite_border_rounded,
                  title: 'Список избранного пуст',
                  subtitle: 'Нажимайте на сердечко в карточке товара, чтобы сохранить понравившиеся позиции.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: favs.length,
                  itemBuilder: (context, index) {
                    final product = favs[index];
                    return ProductCard(
                      product: product,
                      isFavorite: true,
                      cartQuantity: app.cart.quantityOf(product.id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductDetailScreen(productId: product.id),
                        ),
                      ),
                      onToggleFavorite: () =>
                          app.catalog.toggleFavorite(product.id),
                      onAddToCart: () => app.cart.addProduct(product),
                    );
                  },
                ),
        );
      },
    );
  }
}
