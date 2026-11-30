import 'package:flutter/foundation.dart';

import '../data/local_market_repository.dart';
import '../domain/models/cart_item_model.dart';
import '../domain/models/order_model.dart';
import '../domain/models/user_model.dart';
import 'cart_controller.dart';
import 'catalog_controller.dart';

class OrdersController extends ChangeNotifier {
  OrdersController(this._repository);

  final LocalMarketRepository _repository;

  List<MarketOrder> get allOrders => _repository.orders;

  List<MarketOrder> ordersForUser(String userId) =>
      _repository.orders.where((o) => o.userId == userId).toList();

  double get totalRevenue => _repository.orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold<double>(0.0, (sum, o) => sum + o.total);

  int get activeOrdersCount => _repository.orders
      .where(
        (o) =>
            o.status == OrderStatus.created ||
            o.status == OrderStatus.packing ||
            o.status == OrderStatus.shipping,
      )
      .length;

  double get averageCheck {
    final valid = _repository.orders
        .where((o) => o.status != OrderStatus.cancelled)
        .toList();
    if (valid.isEmpty) return 0.0;
    return totalRevenue / valid.length;
  }

  MarketOrder placeOrder({
    required AppUser user,
    required CartController cart,
    required CatalogController catalog,
    required String deliveryAddress,
    required String paymentMethod,
  }) {
    final orderNumber = 1043 + _repository.orders.length;
    final itemsSnapshot = List<CartItem>.from(cart.items);

    final order = MarketOrder(
      id: 'NM-$orderNumber',
      userId: user.id,
      customerName: user.name,
      items: itemsSnapshot,
      subtotal: cart.subtotal,
      discount: cart.discount,
      total: cart.total,
      deliveryAddress: deliveryAddress.trim(),
      paymentMethod: paymentMethod,
      status: OrderStatus.created,
      createdAt: DateTime.now(),
      promoCode: cart.promoCode,
    );

    for (final item in itemsSnapshot) {
      catalog.decrementStock(item.product.id, item.quantity);
    }

    _repository.addOrder(order);
    cart.clear();
    notifyListeners();
    return order;
  }

  void updateStatus(String orderId, OrderStatus newStatus) {
    _repository.updateOrderStatus(orderId, newStatus);
    notifyListeners();
  }
}
