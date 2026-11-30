import 'package:flutter/material.dart';
import '../services/biometric_service.dart';
import '../services/currency_service.dart';
import '../services/privacy_service.dart';
import '../services/storage_service.dart';
import 'finance_controller.dart';
import 'security_controller.dart';
import 'theme_controller.dart';

class AppState {
  AppState()
      : theme = ThemeController(),
        security = SecurityController(PrivacyService(), BiometricService()),
        finance = FinanceController(StorageService(), CurrencyService());

  final ThemeController theme;
  final SecurityController security;
  final FinanceController finance;

  Future<void> init() async {
    await Future.wait([
      theme.init(),
      security.init(),
      finance.init(),
    ]);
  }

  void dispose() {
    theme.dispose();
    security.dispose();
    finance.dispose();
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
