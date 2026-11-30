import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/models/order_model.dart';
import '../../../state/app_scope.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  OrderStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final ordersCtrl = AppScope.of(context).orders;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ordersCtrl,
      builder: (context, _) {
        final orders = _statusFilter == null
            ? ordersCtrl.allOrders
            : ordersCtrl.allOrders
                  .where((o) => o.status == _statusFilter)
                  .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('Заказы (${ordersCtrl.allOrders.length})'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Все'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...OrderStatus.values.map(
                      (st) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(st.icon, size: 16, color: st.color),
                          label: Text(st.label),
                          selected: _statusFilter == st,
                          onSelected: (selected) => setState(
                            () => _statusFilter = selected ? st : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: orders.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'Заказов не найдено',
                        subtitle: 'С выбранным статусом пока нет заказов.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${order.id} · ${order.customerName}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      OrderStatusBadge(status: order.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${AppFormatters.dateTime(order.createdAt)} · ${order.totalItemsCount} шт. · ${order.paymentMethod}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.deliveryAddress,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const Divider(height: 18),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppFormatters.price(order.total),
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          color: cs.primary,
                                        ),
                                      ),
                                      PopupMenuButton<OrderStatus>(
                                        onSelected: (newStatus) {
                                          ordersCtrl.updateStatus(
                                            order.id,
                                            newStatus,
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Статус ${order.id}: ${newStatus.label}',
                                              ),
                                            ),
                                          );
                                        },
                                        itemBuilder: (_) => OrderStatus.values
                                            .map(
                                              (st) => PopupMenuItem(
                                                value: st,
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      st.icon,
                                                      size: 18,
                                                      color: st.color,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(st.label),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.secondaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Сменить статус',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  color:
                                                      cs.onSecondaryContainer,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_drop_down_rounded,
                                                color: cs.onSecondaryContainer,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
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
      },
    );
  }
}
