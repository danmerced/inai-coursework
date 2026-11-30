import 'package:flutter/foundation.dart';

import '../domain/models/cart_item_model.dart';
import '../domain/models/product_model.dart';

class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _promoCode;
  double _promoDiscountRate = 0.0;

  static const Map<String, double> _availablePromos = {
    'NOVA10': 0.10,
    'STUDENT20': 0.20,
  };

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  String? get promoCode => _promoCode;
  double get promoDiscountRate => _promoDiscountRate;

  int get totalCount =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  double get discount => subtotal * _promoDiscountRate;

  double get total => (subtotal - discount).clamp(0.0, double.infinity);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  bool addProduct(Product product) {
    if (!product.inStock) return false;
    final current = _items[product.id];
    final nextQty = (current?.quantity ?? 0) + 1;
    if (nextQty > product.stock) return false;

    _items[product.id] = CartItem(product: product, quantity: nextQty);
    notifyListeners();
    return true;
  }

  void decrementProduct(String productId) {
    final current = _items[productId];
    if (current == null) return;

    if (current.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = current.copyWith(quantity: current.quantity - 1);
    }
    notifyListeners();
  }

  void removeProduct(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  String? applyPromo(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      clearPromo();
      return null;
    }
    final rate = _availablePromos[code];
    if (rate == null) {
      return 'Промокод не найден. Попробуйте NOVA10 или STUDENT20';
    }
    _promoCode = code;
    _promoDiscountRate = rate;
    notifyListeners();
    return null;
  }

  void clearPromo() {
    _promoCode = null;
    _promoDiscountRate = 0.0;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    clearPromo();
    notifyListeners();
  }
}
