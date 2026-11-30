import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/admin/admin_shell.dart';
import 'presentation/screens/auth/auth_screen.dart';
import 'presentation/screens/buyer/buyer_shell.dart';
import 'state/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovaMarketApp());
}

class NovaMarketApp extends StatefulWidget {
  const NovaMarketApp({super.key});

  @override
  State<NovaMarketApp> createState() => _NovaMarketAppState();
}

class _NovaMarketAppState extends State<NovaMarketApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _appState,
      child: DynamicColorBuilder(
        builder: (lightDynamic, darkDynamic) {
          return ListenableBuilder(
            listenable: _appState.theme,
            builder: (context, _) {
              return MaterialApp(
                title: 'NovaMarket',
                debugShowCheckedModeBanner: false,
                themeMode: _appState.theme.themeMode,
                theme: AppTheme.buildTheme(
                  brightness: Brightness.light,
                  dynamicSeedColor: lightDynamic?.primary,
                  useDynamicColor: _appState.theme.useDynamicColor,
                ),
                darkTheme: AppTheme.buildTheme(
                  brightness: Brightness.dark,
                  dynamicSeedColor: darkDynamic?.primary,
                  useDynamicColor: _appState.theme.useDynamicColor,
                ),
                home: const _AuthGate(),
              );
            },
          );
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).auth;
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (!auth.isAuthenticated) return const AuthScreen();
        return auth.isAdmin ? const AdminShell() : const BuyerShell();
      },
    );
  }
}
