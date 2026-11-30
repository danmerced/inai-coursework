import 'package:flutter/material.dart';
import '../data/local_chat_repository.dart';
import 'chat_controller.dart';
import 'deadline_controller.dart';
import 'theme_controller.dart';

class AppState {
  AppState()
      : repository = LocalChatRepository(),
        theme = ThemeController() {
    deadlines = DeadlineController(repository);
    chat = ChatController(repository, deadlines);
  }

  final LocalChatRepository repository;
  final ThemeController theme;
  late final DeadlineController deadlines;
  late final ChatController chat;

  void dispose() {
    theme.dispose();
    deadlines.dispose();
    chat.dispose();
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
