import 'package:flutter/material.dart';
import '../../state/app_scope.dart';
import 'exchange/exchange_screen.dart';
import 'home/home_screen.dart';
import 'leaderboard/leaderboard_screen.dart';
import 'marketplace/marketplace_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _goToTab(int tabIndex) {
    setState(() => _index = tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListenableBuilder(
      listenable: app.exchange,
      builder: (context, _) {
        final pendingCount = app.exchange.pendingOrders.length;

        // Show notification if a limit order auto-filled in the background
        final autoFillMsg = app.exchange.lastAutoFillMessage;
        if (autoFillMsg != null) {
          app.exchange.clearAutoFillMessage();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(autoFillMsg)));
          });
        }

        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomeScreen(onNavigateTab: _goToTab),
              const ExchangeScreen(),
              const MarketplaceScreen(),
              const LeaderboardScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goToTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Главная',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.candlestick_chart_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.candlestick_chart_rounded),
                ),
                label: 'Биржа',
              ),
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'Маркет',
              ),
              const NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events_rounded),
                label: 'Рейтинг',
              ),
            ],
          ),
        );
      },
    );
  }
}
