import 'package:flutter/material.dart';

import '../data/local_market_repository.dart';
import 'auth_controller.dart';
import 'cart_controller.dart';
import 'catalog_controller.dart';
import 'orders_controller.dart';
import 'theme_controller.dart';

class AppState {
  AppState() : repository = LocalMarketRepository(), theme = ThemeController() {
    auth = AuthController(repository);
    catalog = CatalogController(repository);
    cart = CartController();
    orders = OrdersController(repository);
  }

  final LocalMarketRepository repository;
  final ThemeController theme;
  late final AuthController auth;
  late final CatalogController catalog;
  late final CartController cart;
  late final OrdersController orders;

  void dispose() {
    theme.dispose();
    auth.dispose();
    catalog.dispose();
    cart.dispose();
    orders.dispose();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.state, required super.child});

  final AppState state;

  static AppState of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.state;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      state != oldWidget.state;
}
