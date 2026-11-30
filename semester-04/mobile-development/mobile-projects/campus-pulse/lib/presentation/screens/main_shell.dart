import 'package:flutter/material.dart';
import '../../state/app_scope.dart';
import 'campus/campus_directory_screen.dart';
import 'chats/chats_list_screen.dart';
import 'deadlines/deadlines_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([app.chat, app.deadlines]),
      builder: (context, _) {
        final unread = app.chat.totalUnreadCount;
        final pendingDeadlines = app.deadlines.pendingCount;

        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: const [
              ChatsListScreen(),
              DeadlinesScreen(),
              CampusDirectoryScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (v) => setState(() => _index = v),
            destinations: [
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.chat_bubble_outline_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.chat_bubble_rounded),
                ),
                label: 'Чаты',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingDeadlines > 0,
                  label: Text('$pendingDeadlines'),
                  child: const Icon(Icons.event_note_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingDeadlines > 0,
                  label: Text('$pendingDeadlines'),
                  child: const Icon(Icons.event_note_rounded),
                ),
                label: 'Дедлайны',
              ),
              const NavigationDestination(
                icon: Icon(Icons.groups_outlined),
                selectedIcon: Icon(Icons.groups_rounded),
                label: 'Кампус',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Профиль',
              ),
            ],
          ),
        );
      },
    );
  }
}
