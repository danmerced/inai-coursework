import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/auth/lock_screen.dart';
import 'presentation/screens/main_shell.dart';
import 'state/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(FinVaultApp(appState: appState));
}

class FinVaultApp extends StatefulWidget {
  const FinVaultApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<FinVaultApp> createState() => _FinVaultAppState();
}

class _FinVaultAppState extends State<FinVaultApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.appState.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      widget.appState.security.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      widget.appState.security.onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.appState,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.appState.theme,
          widget.appState.security,
        ]),
        builder: (context, _) {
          return DynamicColorBuilder(
            builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
              return MaterialApp(
                title: 'FinVault',
                debugShowCheckedModeBanner: false,
                themeMode: widget.appState.theme.themeMode,
                theme: AppTheme.buildTheme(
                  brightness: Brightness.light,
                  dynamicSeedColor: lightDynamic?.primary,
                  useDynamicColor: widget.appState.theme.useDynamicColor,
                ),
                darkTheme: AppTheme.buildTheme(
                  brightness: Brightness.dark,
                  dynamicSeedColor: darkDynamic?.primary,
                  useDynamicColor: widget.appState.theme.useDynamicColor,
                ),
                home: widget.appState.security.isUnlocked
                    ? const MainShell()
                    : const LockScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
