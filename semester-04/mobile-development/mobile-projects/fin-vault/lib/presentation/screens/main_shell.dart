import 'package:flutter/material.dart';
import '../../state/app_scope.dart';
import 'analytics/analytics_screen.dart';
import 'history/history_screen.dart';
import 'home/add_transaction_sheet.dart';
import 'home/home_screen.dart';
import 'planning/planning_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListenableBuilder(
      listenable: app.finance,
      builder: (context, _) {
        final unpaidRecurring = app.finance.unpaidRecurringCount;

        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomeScreen(
                onOpenAdd: _openAddSheet,
                onSwitchTab: (i) => setState(() => _index = i),
              ),
              const AnalyticsScreen(),
              const PlanningScreen(),
              const HistoryScreen(),
            ],
          ),
          floatingActionButton: _index == 0 || _index == 3
              ? FloatingActionButton.extended(
                  onPressed: _openAddSheet,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Операция'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (v) => setState(() => _index = v),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Обзор',
              ),
              const NavigationDestination(
                icon: Icon(Icons.pie_chart_outline_rounded),
                selectedIcon: Icon(Icons.pie_chart_rounded),
                label: 'Аналитика',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unpaidRecurring > 0,
                  label: Text('$unpaidRecurring'),
                  child: const Icon(Icons.flag_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unpaidRecurring > 0,
                  label: Text('$unpaidRecurring'),
                  child: const Icon(Icons.flag_rounded),
                ),
                label: 'Планы',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'История',
              ),
            ],
          ),
        );
      },
    );
  }
}
