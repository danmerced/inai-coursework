import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../state/app_scope.dart';
import '../../widgets/product_artwork.dart';
import '../../widgets/status_badge.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.orders, app.catalog]),
      builder: (context, _) {
        final lowStock = app.catalog.lowStockProducts;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.admin_panel_settings_rounded, size: 24),
                SizedBox(width: 10),
                Text('Панель управления'),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // KPI Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.42,
                children: [
                  _KpiCard(
                    title: 'Выручка',
                    value: AppFormatters.price(app.orders.totalRevenue),
                    icon: Icons.payments_rounded,
                    color: cs.primary,
                  ),
                  _KpiCard(
                    title: 'Активные заказы',
                    value: '${app.orders.activeOrdersCount}',
                    icon: Icons.local_shipping_rounded,
                    color: const Color(0xFF7C3AED),
                  ),
                  _KpiCard(
                    title: 'Средний чек',
                    value: AppFormatters.price(app.orders.averageCheck),
                    icon: Icons.analytics_rounded,
                    color: const Color(0xFF0D9488),
                  ),
                  _KpiCard(
                    title: 'Товаров в каталоге',
                    value: '${app.catalog.allProducts.length}',
                    icon: Icons.inventory_2_rounded,
                    color: const Color(0xFFD97706),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Low Stock Section
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: cs.error, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Заканчиваются на складе (${lowStock.length})',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (lowStock.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Все товары в достаточном количестве.',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...lowStock.map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              height: 56,
                              child: ProductArtwork(
                                product: product,
                                iconSize: 24,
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
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  StockBadge(stock: product.stock),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonalIcon(
                              onPressed: () {
                                app.catalog.restockProduct(product.id, 5);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Пополнено +5 шт.: ${product.title}',
                                    ),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('+5'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
