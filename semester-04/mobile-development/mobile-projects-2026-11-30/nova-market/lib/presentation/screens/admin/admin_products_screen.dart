import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/models/product_model.dart';
import '../../../state/app_scope.dart';
import '../../widgets/product_artwork.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  Future<void> _openProductForm(
    BuildContext context, {
    Product? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final brandCtrl = TextEditingController(text: existing?.brand ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.round().toString() : '',
    );
    final oldPriceCtrl = TextEditingController(
      text: existing?.oldPrice != null
          ? existing!.oldPrice!.round().toString()
          : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? existing.stock.toString() : '10',
    );
    final imageUrlCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    ProductCategory selectedCategory =
        existing?.category ?? ProductCategory.electronics;
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        existing == null
                            ? 'Новый товар'
                            : 'Редактировать товар',
                        style: Theme.of(ctx).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Название товара',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Введите название'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: brandCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Бренд',
                          prefixIcon: Icon(Icons.verified_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Введите бренд'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ProductCategory>(
                        value: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Категория',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: ProductCategory.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Row(
                                  children: [
                                    Icon(c.icon, size: 18),
                                    const SizedBox(width: 8),
                                    Text(c.label),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setSheetState(() => selectedCategory = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Цена (₽)',
                                prefixIcon: Icon(Icons.sell_outlined),
                              ),
                              validator: (v) {
                                final parsed = double.tryParse(v ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Укажите цену';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: oldPriceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Старая цена',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Остаток на складе (шт.)',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        validator: (v) {
                          final parsed = int.tryParse(v ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Укажите остаток';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Описание',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) => (v == null || v.trim().length < 5)
                            ? 'Добавьте описание'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: imageUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'URL фото (необязательно)',
                          hintText: 'Оставьте пустым для генеративной обложки',
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          final price = double.parse(priceCtrl.text.trim());
                          final oldPrice = double.tryParse(
                            oldPriceCtrl.text.trim(),
                          );
                          final stock = int.parse(stockCtrl.text.trim());
                          final catalog = AppScope.of(context).catalog;

                          if (existing == null) {
                            catalog.addProduct(
                              Product(
                                id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                                title: titleCtrl.text.trim(),
                                brand: brandCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                price: price,
                                oldPrice: (oldPrice != null && oldPrice > price)
                                    ? oldPrice
                                    : null,
                                category: selectedCategory,
                                stock: stock,
                                imageUrl: imageUrlCtrl.text.trim().isEmpty
                                    ? null
                                    : imageUrlCtrl.text.trim(),
                              ),
                            );
                          } else {
                            catalog.updateProduct(
                              existing.copyWith(
                                title: titleCtrl.text.trim(),
                                brand: brandCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                price: price,
                                oldPrice: (oldPrice != null && oldPrice > price)
                                    ? oldPrice
                                    : null,
                                clearOldPrice:
                                    oldPrice == null || oldPrice <= price,
                                category: selectedCategory,
                                stock: stock,
                                imageUrl: imageUrlCtrl.text.trim(),
                              ),
                            );
                          }
                          Navigator.of(ctx).pop(true);
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: Text(
                          existing == null ? 'Добавить товар' : 'Сохранить',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    brandCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    oldPriceCtrl.dispose();
    stockCtrl.dispose();
    imageUrlCtrl.dispose();

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? 'Товар добавлен в каталог' : 'Товар обновлён',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить товар?'),
        content: Text('«${product.title}» будет удалён из каталога.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
              minimumSize: const Size(0, 40),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      AppScope.of(context).catalog.deleteProduct(product.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = AppScope.of(context).catalog;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final products = catalog.allProducts;

        return Scaffold(
          appBar: AppBar(title: Text('Каталог (${products.length})')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openProductForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Товар'),
          ),
          body: products.isEmpty
              ? EmptyStateView(
                  icon: Icons.inventory_2_outlined,
                  title: 'Каталог пуст',
                  subtitle: 'Добавьте первый товар, чтобы покупатели могли его заказать.',
                  actionLabel: 'Добавить товар',
                  onAction: () => _openProductForm(context),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: ProductArtwork(
                                product: product,
                                iconSize: 26,
                                showBrandBadge: false,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${AppFormatters.price(product.price)} · ${product.category.label}',
                                    style: TextStyle(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  StockBadge(stock: product.stock),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Редактировать',
                              onPressed: () =>
                                  _openProductForm(context, existing: product),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Удалить',
                              onPressed: () => _confirmDelete(context, product),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: cs.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
