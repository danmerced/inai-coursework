import 'package:flutter/material.dart';

import '../../../domain/models/product_model.dart';
import '../../../state/app_scope.dart';
import '../../../state/catalog_controller.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetails(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(productId: product.id),
      ),
    );
  }

  void _addToCart(Product product) {
    final cart = AppScope.of(context).cart;
    final added = cart.addProduct(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Добавлено в корзину: ${product.title}'
                : 'Достигнут лимит остатка на складе (${product.stock} шт.)',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final catalog = app.catalog;
    final cart = app.cart;

    return ListenableBuilder(
      listenable: Listenable.merge([catalog, cart]),
      builder: (context, _) {
        final products = catalog.filteredProducts;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.storefront_rounded, size: 24),
                SizedBox(width: 10),
                Text('NovaMarket'),
              ],
            ),
            actions: [
              PopupMenuButton<CatalogSort>(
                tooltip: 'Сортировка',
                icon: const Icon(Icons.sort_rounded),
                initialValue: catalog.sort,
                onSelected: catalog.setSort,
                itemBuilder: (_) => CatalogSort.values
                    .map(
                      (s) => PopupMenuItem<CatalogSort>(
                        value: s,
                        child: Row(
                          children: [
                            if (catalog.sort == s)
                              Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            else
                              const SizedBox(width: 18),
                            const SizedBox(width: 8),
                            Text(s.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: catalog.refresh,
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: SearchBar(
                    controller: _searchCtrl,
                    hintText: 'Поиск товаров, брендов...',
                    leading: const Icon(Icons.search_rounded),
                    trailing: [
                      if (_searchCtrl.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            catalog.setSearchQuery('');
                          },
                        ),
                    ],
                    elevation: const WidgetStatePropertyAll(0),
                    backgroundColor: WidgetStatePropertyAll(
                      Theme.of(context).colorScheme.surfaceContainerHigh,
                    ),
                    onChanged: catalog.setSearchQuery,
                  ),
                ),

                // Category & Stock Filter Chips
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      FilterChip(
                        label: const Text('Все'),
                        selected: catalog.selectedCategory == null,
                        onSelected: (_) => catalog.selectCategory(null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        avatar: const Icon(
                          Icons.inventory_2_outlined,
                          size: 17,
                        ),
                        label: const Text('В наличии'),
                        selected: catalog.onlyInStock,
                        onSelected: (_) => catalog.toggleOnlyInStock(),
                      ),
                      const SizedBox(width: 8),
                      ...ProductCategory.values.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(cat.icon, size: 17),
                            label: Text(cat.label),
                            selected: catalog.selectedCategory == cat,
                            onSelected: (selected) =>
                                catalog.selectCategory(selected ? cat : null),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Content Grid
                Expanded(
                  child: catalog.isLoading
                      ? const LoadingStateView(message: 'Обновляем каталог...')
                      : products.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'Ничего не найдено',
                          subtitle: 'Попробуйте изменить поисковый запрос или сбросить фильтры.',
                          actionLabel: 'Сбросить фильтры',
                          onAction: () {
                            _searchCtrl.clear();
                            catalog.resetFilters();
                          },
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return ProductCard(
                              product: product,
                              isFavorite: catalog.isFavorite(product.id),
                              cartQuantity: cart.quantityOf(product.id),
                              onTap: () => _openDetails(product),
                              onToggleFavorite: () =>
                                  catalog.toggleFavorite(product.id),
                              onAddToCart: () => _addToCart(product),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
