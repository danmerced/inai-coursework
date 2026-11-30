import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../state/app_scope.dart';
import '../../widgets/product_artwork.dart';
import '../../widgets/state_views.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.onExploreCatalog});

  final VoidCallback onExploreCatalog;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoCtrl = TextEditingController();
  String? _promoError;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final err = AppScope.of(context).cart.applyPromo(_promoCtrl.text);
    setState(() => _promoError = err);
  }

  Future<void> _openCheckoutSheet() async {
    final app = AppScope.of(context);
    final user = app.auth.currentUser!;
    final addressCtrl = TextEditingController(text: user.defaultAddress);
    String paymentMethod = 'Картой онлайн';

    final confirmedOrder = await showModalBottomSheet<String>(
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
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Оформление заказа',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Адрес доставки',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Способ оплаты',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Картой онлайн',
                        label: Text('Картой'),
                        icon: Icon(Icons.credit_card_rounded),
                      ),
                      ButtonSegment(
                        value: 'При получении',
                        label: Text('При получении'),
                        icon: Icon(Icons.payments_outlined),
                      ),
                    ],
                    selected: {paymentMethod},
                    onSelectionChanged: (v) =>
                        setSheetState(() => paymentMethod = v.first),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'К оплате:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        AppFormatters.price(app.cart.total),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(ctx).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      if (addressCtrl.text.trim().isEmpty) return;
                      final order = app.orders.placeOrder(
                        user: user,
                        cart: app.cart,
                        catalog: app.catalog,
                        deliveryAddress: addressCtrl.text,
                        paymentMethod: paymentMethod,
                      );
                      Navigator.of(ctx).pop(order.id);
                    },
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text('Подтвердить заказ'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    addressCtrl.dispose();

    if (confirmedOrder != null && mounted) {
      _promoCtrl.clear();
      setState(() => _promoError = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Заказ $confirmedOrder успешно оформлен!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = AppScope.of(context).cart;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Корзина'),
            actions: [
              if (!cart.isEmpty)
                IconButton(
                  tooltip: 'Очистить корзину',
                  onPressed: cart.clear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: cart.isEmpty
              ? EmptyStateView(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Корзина пока пуста',
                  subtitle:
                      'Добавьте товары из каталога, чтобы оформить заказ.',
                  actionLabel: 'Перейти в каталог',
                  onAction: widget.onExploreCatalog,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    ...cart.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 74,
                                  height: 74,
                                  child: ProductArtwork(
                                    product: item.product,
                                    iconSize: 28,
                                    showBrandBadge: false,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        AppFormatters.price(item.totalPrice),
                                        style: TextStyle(
                                          color: cs.primary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton.filledTonal(
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              cart.decrementProduct(
                                                item.product.id,
                                              ),
                                          icon: const Icon(
                                            Icons.remove_rounded,
                                            size: 18,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        IconButton.filled(
                                          visualDensity: VisualDensity.compact,
                                          onPressed:
                                              item.quantity < item.product.stock
                                              ? () => cart.addProduct(
                                                  item.product,
                                                )
                                              : null,
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Promo Code
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promoCtrl,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: InputDecoration(
                                      hintText: 'Промокод (NOVA10 / STUDENT20)',
                                      prefixIcon: const Icon(
                                        Icons.confirmation_number_outlined,
                                      ),
                                      errorText: _promoError,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                FilledButton.tonal(
                                  onPressed: _applyPromo,
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(96, 50),
                                  ),
                                  child: const Text('Применить'),
                                ),
                              ],
                            ),
                            if (cart.promoCode != null) ...[
                              const SizedBox(height: 10),
                              InputChip(
                                avatar: const Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  'Промокод ${cart.promoCode} (-${(cart.promoDiscountRate * 100).round()}%)',
                                ),
                                onDeleted: () {
                                  _promoCtrl.clear();
                                  cart.clearPromo();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Totals
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _SummaryRow(
                              'Товары (${cart.totalCount})',
                              AppFormatters.price(cart.subtotal),
                            ),
                            if (cart.discount > 0) ...[
                              const SizedBox(height: 8),
                              _SummaryRow(
                                'Скидка по промокоду',
                                '-${AppFormatters.price(cart.discount)}',
                                valueColor: const Color(0xFF16A34A),
                              ),
                            ],
                            const Divider(height: 22),
                            _SummaryRow(
                              'Итого',
                              AppFormatters.price(cart.total),
                              isBold: true,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _openCheckoutSheet,
                              icon: const Icon(Icons.shopping_bag_rounded),
                              label: const Text('Оформить заказ'),
                            ),
                          ],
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
    this.label,
    this.value, {
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color:
                valueColor ??
                (isBold ? Theme.of(context).colorScheme.primary : null),
          ),
        ),
      ],
    );
  }
}
