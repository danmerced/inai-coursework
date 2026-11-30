import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/main_shell.dart';
import 'state/app_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusPulseApp());
}

class CampusPulseApp extends StatefulWidget {
  const CampusPulseApp({super.key});

  @override
  State<CampusPulseApp> createState() => _CampusPulseAppState();
}

class _CampusPulseAppState extends State<CampusPulseApp> {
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
          return DynamicColorBuilder(
            builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
              return MaterialApp(
                title: 'CampusPulse',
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
                home: const MainShell(),
              );
            },
          );
        },
      ),
    );
  }
}
