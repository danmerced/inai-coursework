import 'package:flutter/material.dart';
import '../data/rick_repository.dart';
import 'exchange_controller.dart';
import 'marketplace_controller.dart';
import 'theme_controller.dart';
import 'wallet_controller.dart';

class AppState {
  AppState()
      : repository = RickRepository(),
        theme = ThemeController() {
    wallet = WalletController(repository);
    exchange = ExchangeController(repository, wallet);
    marketplace = MarketplaceController(repository, wallet);
  }

  final RickRepository repository;
  final ThemeController theme;
  late final WalletController wallet;
  late final ExchangeController exchange;
  late final MarketplaceController marketplace;

  void dispose() {
    theme.dispose();
    exchange.dispose();
    wallet.dispose();
    marketplace.dispose();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.state,
    required super.child,
  });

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
