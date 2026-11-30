import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/main_shell.dart';
import 'state/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RickCoinsApp());
}

class RickCoinsApp extends StatefulWidget {
  const RickCoinsApp({super.key});

  @override
  State<RickCoinsApp> createState() => _RickCoinsAppState();
}

class _RickCoinsAppState extends State<RickCoinsApp> {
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
      child: ListenableBuilder(
        listenable: _appState.theme,
        builder: (context, _) {
          return MaterialApp(
            title: 'RickCoins',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _appState.theme.themeMode,
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
