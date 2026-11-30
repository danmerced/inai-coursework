import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/main_shell.dart';
import 'state/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SonoraApp());
}

class SonoraApp extends StatefulWidget {
  const SonoraApp({super.key});

  @override
  State<SonoraApp> createState() => _SonoraAppState();
}

class _SonoraAppState extends State<SonoraApp> {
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
        listenable: Listenable.merge([_appState.theme, _appState.player]),
        builder: (context, _) {
          final trackColor = _appState.player.currentTrack?.accentColor;
          return MaterialApp(
            title: 'Sonora',
            debugShowCheckedModeBanner: false,
            themeMode: _appState.theme.themeMode,
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              trackAccentColor: trackColor,
              adaptToCoverArt: _appState.theme.adaptToCoverArt,
            ),
            darkTheme: AppTheme.buildTheme(
              brightness: Brightness.dark,
              trackAccentColor: trackColor,
              adaptToCoverArt: _appState.theme.adaptToCoverArt,
            ),
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
