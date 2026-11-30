import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../buyer/profile_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([app.orders, app.catalog]),
      builder: (context, _) {
        final activeOrders = app.orders.activeOrdersCount;
        final lowStockCount = app.catalog.lowStockProducts.length;

        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: const [
              AdminDashboardScreen(),
              AdminProductsScreen(),
              AdminOrdersScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (v) => setState(() => _index = v),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Обзор',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: lowStockCount > 0,
                  label: Text('$lowStockCount'),
                  child: const Icon(Icons.inventory_2_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: lowStockCount > 0,
                  label: Text('$lowStockCount'),
                  child: const Icon(Icons.inventory_2_rounded),
                ),
                label: 'Товары',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeOrders > 0,
                  label: Text('$activeOrders'),
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeOrders > 0,
                  label: Text('$activeOrders'),
                  child: const Icon(Icons.receipt_long_rounded),
                ),
                label: 'Заказы',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Профиль',
              ),
            ],
          ),
        );
      },
    );
  }
}
