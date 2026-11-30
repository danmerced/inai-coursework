import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/menu_screen.dart';
import 'services/audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await AudioService.instance.init();

  runApp(const MechDuelApp());
}

class MechDuelApp extends StatefulWidget {
  const MechDuelApp({super.key});

  @override
  State<MechDuelApp> createState() => _MechDuelAppState();
}

class _MechDuelAppState extends State<MechDuelApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AudioService.instance.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      AudioService.instance.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      AudioService.instance.resumeAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mech Duel: Orbital Arena',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MenuScreen(),
    );
  }
}
