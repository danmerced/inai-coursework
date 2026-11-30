import 'package:flutter/material.dart';

import 'cart_item_model.dart';

enum OrderStatus {
  created(
    label: 'Новый',
    icon: Icons.fiber_new_rounded,
    color: Color(0xFF2563EB),
  ),
  packing(
    label: 'В сборке',
    icon: Icons.inventory_2_rounded,
    color: Color(0xFFD97706),
  ),
  shipping(
    label: 'В пути',
    icon: Icons.local_shipping_rounded,
    color: Color(0xFF7C3AED),
  ),
  delivered(
    label: 'Доставлен',
    icon: Icons.check_circle_rounded,
    color: Color(0xFF16A34A),
  ),
  cancelled(
    label: 'Отменён',
    icon: Icons.cancel_rounded,
    color: Color(0xFFDC2626),
  );

  const OrderStatus({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class MarketOrder {
  const MarketOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.promoCode,
  });

  final String id;
  final String userId;
  final String customerName;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double total;
  final String deliveryAddress;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final String? promoCode;

  int get totalItemsCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  MarketOrder copyWith({OrderStatus? status}) {
    return MarketOrder(
      id: id,
      userId: userId,
      customerName: customerName,
      items: items,
      subtotal: subtotal,
      discount: discount,
      total: total,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
      promoCode: promoCode,
    );
  }
}
