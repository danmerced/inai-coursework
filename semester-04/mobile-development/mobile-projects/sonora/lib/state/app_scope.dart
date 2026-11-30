import 'package:flutter/material.dart';
import '../data/music_repository.dart';
import '../services/synth_audio_service.dart';
import 'library_controller.dart';
import 'player_controller.dart';
import 'theme_controller.dart';

class AppState {
  AppState()
      : repository = MusicRepository(),
        audio = SynthAudioService(),
        theme = ThemeController() {
    library = LibraryController(repository);
    player = PlayerController(repository, audio);
  }

  final MusicRepository repository;
  final SynthAudioService audio;
  final ThemeController theme;
  late final LibraryController library;
  late final PlayerController player;

  void dispose() {
    theme.dispose();
    library.dispose();
    player.dispose();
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
