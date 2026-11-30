import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../state/app_scope.dart';
import '../../widgets/product_artwork.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.catalog, app.cart]),
      builder: (context, _) {
        final product = app.catalog.getById(productId);
        if (product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyStateView(
              icon: Icons.inventory_2_outlined,
              title: 'Товар не найден',
              subtitle: 'Возможно, он был удалён администратором.',
            ),
          );
        }

        final isFav = app.catalog.isFavorite(product.id);
        final qtyInCart = app.cart.quantityOf(product.id);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                actions: [
                  IconButton.filledTonal(
                    onPressed: () => app.catalog.toggleFavorite(product.id),
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? cs.error : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'product_art_${product.id}',
                    child: ProductArtwork(
                      product: product,
                      borderRadius: BorderRadius.zero,
                      iconSize: 82,
                      showBrandBadge: false,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & Brand & Rating
                      Row(
                        children: [
                          Chip(
                            avatar: Icon(product.category.icon, size: 16),
                            label: Text(product.category.label),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(product.brand),
                            visualDensity: VisualDensity.compact,
                          ),
                          const Spacer(),
                          Icon(
                            Icons.star_rounded,
                            size: 20,
                            color: Colors.amber.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${product.rating.toStringAsFixed(1)} (${product.reviewsCount})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Title
                      Text(
                        product.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 12),

                      // Price & Stock
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            AppFormatters.price(product.price),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: cs.primary,
                                ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 10),
                            Text(
                              AppFormatters.price(product.oldPrice!),
                              style: TextStyle(
                                fontSize: 16,
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.errorContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '-${product.discountPercent}%',
                                style: TextStyle(
                                  color: cs.onErrorContainer,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          StockBadge(stock: product.stock),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Description
                      Text(
                        'Описание',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),

                      // Specs
                      if (product.specs.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Характеристики',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: product.specs.entries.map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          entry.key,
                                          style: TextStyle(
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          entry.value,
                                          textAlign: TextAlign.end,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: !product.inStock
                  ? FilledButton.tonalIcon(
                      onPressed: null,
                      icon: const Icon(Icons.remove_shopping_cart_rounded),
                      label: const Text('Нет в наличии'),
                    )
                  : qtyInCart == 0
                  ? FilledButton.icon(
                      onPressed: () => app.cart.addProduct(product),
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: Text(
                        'В корзину · ${AppFormatters.price(product.price)}',
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            'В корзине: $qtyInCart шт.',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () =>
                              app.cart.decrementProduct(product.id),
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            '$qtyInCart',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton.filled(
                          onPressed: qtyInCart < product.stock
                              ? () => app.cart.addProduct(product)
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
