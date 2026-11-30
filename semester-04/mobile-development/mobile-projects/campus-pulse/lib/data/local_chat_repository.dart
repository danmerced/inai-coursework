import 'package:flutter/material.dart';
import '../domain/models/chat_model.dart';
import '../domain/models/deadline_model.dart';
import '../domain/models/message_model.dart';
import '../domain/models/user_model.dart';

class LocalChatRepository {
  LocalChatRepository() {
    _seed();
  }

  late StudentUser currentUser;
  final List<StudentUser> users = [];
  final List<ChatRoom> chats = [];
  final Map<String, List<ChatMessage>> messagesByChat = {};
  final List<StudyDeadline> deadlines = [];

  void _seed() {
    currentUser = const StudentUser(
      id: 'me',
      name: 'Тимур Асанов',
      group: 'ПИ-23-1',
      faculty: 'Факультет ИТ',
      avatarColor: Color(0xFF3B82F6),
      status: StudyStatus.online,
      bio: 'Flutter-разработчик, 3 курс. Пишу диплом и пью кофе.',
    );

    users.addAll([
      currentUser,
      const StudentUser(
        id: 'u_alina',
        name: 'Алина Бекова',
        group: 'ПИ-23-1',
        faculty: 'Факультет ИТ',
        avatarColor: Color(0xFFEC4899),
        status: StudyStatus.studying,
        bio: 'Староста группы ПИ-23-1',
      ),
      const StudentUser(
        id: 'u_danil',
        name: 'Данил Ким',
        group: 'ПИ-23-1',
        faculty: 'Факультет ИТ',
        avatarColor: Color(0xFF10B981),
        status: StudyStatus.inClass,
        bio: 'Backend / Go / Docker',
      ),
      const StudentUser(
        id: 'u_sara',
        name: 'Сара Нурланова',
        group: 'ПИ-23-2',
        faculty: 'Факультет ИТ',
        avatarColor: Color(0xFF8B5CF6),
        status: StudyStatus.library,
        bio: 'UI/UX дизайн и Material 3',
      ),
      const StudentUser(
        id: 'u_prof',
        name: 'Игорь Петрович',
        group: 'Кафедра ПИ',
        faculty: 'Преподаватель',
        avatarColor: Color(0xFFD97706),
        isProfessor: true,
        status: StudyStatus.online,
        bio: 'Курс «Мобильная разработка на Flutter»',
      ),
    ]);

    final now = DateTime.now();

    chats.addAll([
      const ChatRoom(
        id: 'c_group',
        title: 'ПИ-23-1 · Основной',
        subtitle: '24 участника · Староста: Алина',
        category: ChatCategory.group,
        memberIds: ['me', 'u_alina', 'u_danil', 'u_sara'],
        isPinned: true,
        unreadCount: 2,
        pinnedMessageText: 'Зачёт по мобильной разработке в пятницу, ауд. 304 в 10:00',
        iconOverride: Icons.school_rounded,
      ),
      const ChatRoom(
        id: 'c_flutter',
        title: 'Flutter & Mobile Dev',
        subtitle: 'Игорь Петрович + 38 студентов',
        category: ChatCategory.subject,
        memberIds: ['me', 'u_prof', 'u_alina', 'u_danil'],
        isPinned: true,
        unreadCount: 1,
        pinnedMessageText: 'Сдача проектных работ: репозиторий + APK в субботу до 23:59',
        iconOverride: Icons.flutter_dash_rounded,
      ),
      const ChatRoom(
        id: 'c_algo',
        title: 'Алгоритмы и СД',
        subtitle: 'Разбор задач и конспекты',
        category: ChatCategory.subject,
        memberIds: ['me', 'u_danil', 'u_sara'],
        unreadCount: 0,
        iconOverride: Icons.account_tree_rounded,
      ),
      const ChatRoom(
        id: 'c_campus',
        title: 'Кампус & Коворкинг',
        subtitle: 'События, хакатоны, поиск команды',
        category: ChatCategory.campus,
        memberIds: ['me', 'u_alina', 'u_sara'],
        unreadCount: 0,
        iconOverride: Icons.coffee_rounded,
      ),
      const ChatRoom(
        id: 'c_dm_alina',
        title: 'Алина Бекова',
        subtitle: 'Староста · ПИ-23-1',
        category: ChatCategory.direct,
        memberIds: ['me', 'u_alina'],
        peerUserId: 'u_alina',
        unreadCount: 0,
      ),
      const ChatRoom(
        id: 'c_dm_prof',
        title: 'Игорь Петрович',
        subtitle: 'Преподаватель · Кафедра ПИ',
        category: ChatCategory.direct,
        memberIds: ['me', 'u_prof'],
        peerUserId: 'u_prof',
        unreadCount: 0,
      ),
    ]);

    messagesByChat['c_group'] = [
      ChatMessage(
        id: 'm_1',
        chatId: 'c_group',
        senderId: 'u_alina',
        text: 'Ребят, всем привет! Скидываю свежий конспект с сегодняшней лекции по архитектуре.',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 15)),
        reactions: const {'🔥': ['u_danil', 'me'], '❤️': ['u_sara']},
      ),
      ChatMessage(
        id: 'm_2',
        chatId: 'c_group',
        senderId: 'u_alina',
        text: 'Лекция 11 — Clean Architecture & State',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 14)),
        type: MessageType.file,
        attachment: const FileAttachment(
          fileName: 'Lecture_11_Clean_Arch.pdf',
          fileSize: '2.4 МБ',
          extension: 'PDF',
        ),
        reactions: const {'👍': ['me', 'u_danil']},
      ),
      ChatMessage(
        id: 'm_3',
        chatId: 'c_group',
        senderId: 'u_danil',
        text: 'Во сколько завтра собираемся в коворкинге готовиться к защите?',
        timestamp: now.subtract(const Duration(minutes: 42)),
        type: MessageType.poll,
        pollOptions: const [
          PollOption(id: 'o1', text: 'После 2-й пары (11:30)', voterIds: ['u_alina', 'u_danil']),
          PollOption(id: 'o2', text: 'В 14:00 после обеда', voterIds: ['u_sara']),
          PollOption(id: 'o3', text: 'Онлайн в Discord вечером', voterIds: []),
        ],
      ),
      ChatMessage(
        id: 'm_4',
        chatId: 'c_group',
        senderId: 'u_sara',
        text: 'Я за 11:30, как раз успеем прогнать презентации и проверить билды на телефоне!',
        timestamp: now.subtract(const Duration(minutes: 12)),
        replyToId: 'm_3',
        replySenderName: 'Данил Ким',
        replyPreviewText: 'Во сколько завтра собираемся в коворкинге...',
      ),
    ];

    messagesByChat['c_flutter'] = [
      ChatMessage(
        id: 'm_f1',
        chatId: 'c_flutter',
        senderId: 'u_prof',
        text: 'Коллеги, напоминаю про финальный дедлайн по мобильному приложению на Material 3.',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      ChatMessage(
        id: 'm_f2',
        chatId: 'c_flutter',
        senderId: 'u_prof',
        text: 'Сдать проект «Студенческий чат» (GitHub + APK)',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 58)),
        type: MessageType.deadline,
        deadlineDue: now.add(const Duration(days: 2, hours: 5)),
        reactions: const {'👀': ['u_alina', 'u_danil']},
      ),
      ChatMessage(
        id: 'm_f3',
        chatId: 'c_flutter',
        senderId: 'me',
        text: 'Игорь Петрович, динамическая тема Material You из обоев пойдёт в плюс к оценке?',
        timestamp: now.subtract(const Duration(minutes: 25)),
      ),
      ChatMessage(
        id: 'm_f4',
        chatId: 'c_flutter',
        senderId: 'u_prof',
        text: 'Однозначно да! Плюс обращу внимание на чистую архитектуру и плавность UI.',
        timestamp: now.subtract(const Duration(minutes: 18)),
        reactions: const {'🔥': ['me', 'u_alina']},
      ),
    ];

    messagesByChat['c_algo'] = [
      ChatMessage(
        id: 'm_a1',
        chatId: 'c_algo',
        senderId: 'u_danil',
        text: 'Кто уже разобрался с алгоритмом Дейкстры для 4-й лабы?',
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
      ),
    ];

    messagesByChat['c_campus'] = [
      ChatMessage(
        id: 'm_c1',
        chatId: 'c_campus',
        senderId: 'u_sara',
        text: 'В пятницу студенческий хакатон на 24 часа! Нужен ещё один Flutter-разраб в команду 🚀',
        timestamp: now.subtract(const Duration(hours: 5)),
        reactions: const {'🚀': ['me', 'u_danil']},
      ),
    ];

    messagesByChat['c_dm_alina'] = [
      ChatMessage(
        id: 'm_da1',
        chatId: 'c_dm_alina',
        senderId: 'u_alina',
        text: 'Тимур, отметила тебя на сегодняшней практике, не переживай 👍',
        timestamp: now.subtract(const Duration(hours: 4)),
      ),
    ];

    messagesByChat['c_dm_prof'] = [
      ChatMessage(
        id: 'm_dp1',
        chatId: 'c_dm_prof',
        senderId: 'u_prof',
        text: 'Хорошая работа по прошлому проекту, жду такой же уровень в чате.',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
    ];

    deadlines.addAll([
      StudyDeadline(
        id: 'd_1',
        title: 'Сдать проект «Студенческий чат» на Flutter',
        subject: 'Flutter & Mobile Dev',
        dueDate: now.add(const Duration(days: 2, hours: 5)),
        priority: DeadlinePriority.high,
        chatId: 'c_flutter',
      ),
      StudyDeadline(
        id: 'd_2',
        title: 'Лабораторная №4: Графы и Дейкстра',
        subject: 'Алгоритмы и СД',
        dueDate: now.add(const Duration(days: 4)),
        priority: DeadlinePriority.medium,
        chatId: 'c_algo',
      ),
      StudyDeadline(
        id: 'd_3',
        title: 'Подготовить слайды к защите практики',
        subject: 'ПИ-23-1 · Основной',
        dueDate: now.add(const Duration(hours: 18)),
        priority: DeadlinePriority.high,
        chatId: 'c_group',
      ),
      StudyDeadline(
        id: 'd_4',
        title: 'Зарегистрировать команду на хакатон',
        subject: 'Кампус & Коворкинг',
        dueDate: now.add(const Duration(days: 6)),
        priority: DeadlinePriority.low,
        chatId: 'c_campus',
        isCompleted: true,
      ),
    ]);
  }

  StudentUser getUserById(String id) {
    return users.firstWhere(
      (u) => u.id == id,
      orElse: () => currentUser,
    );
  }
}
