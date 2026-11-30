import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/local_chat_repository.dart';
import '../domain/models/chat_model.dart';
import '../domain/models/deadline_model.dart';
import '../domain/models/message_model.dart';
import '../domain/models/user_model.dart';
import 'deadline_controller.dart';

class ChatController extends ChangeNotifier {
  ChatController(this._repository, this._deadlineController);

  final LocalChatRepository _repository;
  final DeadlineController _deadlineController;

  String _searchQuery = '';
  ChatCategory? _selectedCategory;
  final Map<String, StudentUser?> _typingByChat = {};
  final List<Timer> _activeTimers = [];
  bool _disposed = false;

  StudentUser get currentUser => _repository.currentUser;
  List<StudentUser> get allUsers => List.unmodifiable(_repository.users);
  List<StudentUser> get otherUsers =>
      _repository.users.where((u) => u.id != currentUser.id).toList();

  String get searchQuery => _searchQuery;
  ChatCategory? get selectedCategory => _selectedCategory;

  int get totalUnreadCount =>
      _repository.chats.fold<int>(0, (sum, c) => sum + c.unreadCount);

  StudentUser getUserById(String id) => _repository.getUserById(id);

  ChatRoom? getChatById(String chatId) {
    for (final c in _repository.chats) {
      if (c.id == chatId) return c;
    }
    return null;
  }

  StudentUser? typingUserInChat(String chatId) => _typingByChat[chatId];

  List<ChatMessage> messagesFor(String chatId) {
    return List.unmodifiable(_repository.messagesByChat[chatId] ?? const []);
  }

  ChatMessage? lastMessageFor(String chatId) {
    final list = _repository.messagesByChat[chatId];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }

  List<ChatRoom> get filteredChats {
    final q = _searchQuery.trim().toLowerCase();
    final list = _repository.chats.where((chat) {
      if (_selectedCategory != null && chat.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final inTitle = chat.title.toLowerCase().contains(q);
        final inSubtitle = chat.subtitle.toLowerCase().contains(q);
        final lastText = lastMessageFor(chat.id)?.text.toLowerCase() ?? '';
        if (!inTitle && !inSubtitle && !lastText.contains(q)) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      final aTime = lastMessageFor(a.id)?.timestamp ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = lastMessageFor(b.id)?.timestamp ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

    return list;
  }

  // --- Profile & Status ---

  void setMyStatus(StudyStatus status) {
    _repository.currentUser = _repository.currentUser.copyWith(status: status);
    final idx = _repository.users.indexWhere((u) => u.id == currentUser.id);
    if (idx != -1) {
      _repository.users[idx] = _repository.currentUser;
    }
    notifyListeners();
  }

  void updateMyBio(String bio) {
    _repository.currentUser = _repository.currentUser.copyWith(bio: bio.trim());
    final idx = _repository.users.indexWhere((u) => u.id == currentUser.id);
    if (idx != -1) {
      _repository.users[idx] = _repository.currentUser;
    }
    notifyListeners();
  }

  // --- Filters & Room actions ---

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(ChatCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void markChatAsRead(String chatId) {
    final idx = _repository.chats.indexWhere((c) => c.id == chatId);
    if (idx == -1) return;
    if (_repository.chats[idx].unreadCount == 0) return;
    _repository.chats[idx] = _repository.chats[idx].copyWith(unreadCount: 0);
    notifyListeners();
  }

  void togglePinChat(String chatId) {
    final idx = _repository.chats.indexWhere((c) => c.id == chatId);
    if (idx == -1) return;
    final c = _repository.chats[idx];
    _repository.chats[idx] = c.copyWith(isPinned: !c.isPinned);
    notifyListeners();
  }

  void toggleMuteChat(String chatId) {
    final idx = _repository.chats.indexWhere((c) => c.id == chatId);
    if (idx == -1) return;
    final c = _repository.chats[idx];
    _repository.chats[idx] = c.copyWith(isMuted: !c.isMuted);
    notifyListeners();
  }

  void pinMessage(String chatId, String text) {
    final idx = _repository.chats.indexWhere((c) => c.id == chatId);
    if (idx == -1) return;
    _repository.chats[idx] =
        _repository.chats[idx].copyWith(pinnedMessageText: text);
    notifyListeners();
  }

  ChatRoom openOrCreateDirectChat(StudentUser peer) {
    for (final chat in _repository.chats) {
      if (chat.category == ChatCategory.direct && chat.peerUserId == peer.id) {
        return chat;
      }
    }

    final newChat = ChatRoom(
      id: 'c_dm_${peer.id}',
      title: peer.name,
      subtitle: '${peer.group} · ${peer.faculty}',
      category: ChatCategory.direct,
      memberIds: [currentUser.id, peer.id],
      peerUserId: peer.id,
    );
    _repository.chats.insert(0, newChat);
    _repository.messagesByChat[newChat.id] = [];
    notifyListeners();
    return newChat;
  }

  ChatRoom createRoom({
    required String title,
    required String subtitle,
    required ChatCategory category,
  }) {
    final newChat = ChatRoom(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Учебный чат' : subtitle.trim(),
      category: category,
      memberIds: _repository.users.map((u) => u.id).toList(),
    );
    _repository.chats.insert(0, newChat);
    _repository.messagesByChat[newChat.id] = [
      ChatMessage(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        chatId: newChat.id,
        senderId: currentUser.id,
        text: 'Чат «${newChat.title}» создан. Добро пожаловать!',
        timestamp: DateTime.now(),
      ),
    ];
    notifyListeners();
    return newChat;
  }

  // --- Sending Messages ---

  void sendTextMessage({
    required String chatId,
    required String text,
    ChatMessage? replyTo,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final message = ChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUser.id,
      text: trimmed,
      timestamp: DateTime.now(),
      replyToId: replyTo?.id,
      replySenderName:
          replyTo != null ? getUserById(replyTo.senderId).name : null,
      replyPreviewText: replyTo?.text,
    );

    _appendMessage(chatId, message);
    _scheduleSimulatedReply(chatId, trimmed);
  }

  void sendPollMessage({
    required String chatId,
    required String question,
    required List<String> options,
  }) {
    final cleanOptions =
        options.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (question.trim().isEmpty || cleanOptions.length < 2) return;

    final message = ChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUser.id,
      text: question.trim(),
      timestamp: DateTime.now(),
      type: MessageType.poll,
      pollOptions: [
        for (int i = 0; i < cleanOptions.length; i++)
          PollOption(id: 'opt_$i', text: cleanOptions[i]),
      ],
    );

    _appendMessage(chatId, message);
  }

  void sendFileMessage({
    required String chatId,
    required String fileName,
    required String extension,
    required String fileSize,
    String? caption,
  }) {
    final message = ChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUser.id,
      text: (caption != null && caption.trim().isNotEmpty)
          ? caption.trim()
          : 'Прикреплён конспект',
      timestamp: DateTime.now(),
      type: MessageType.file,
      attachment: FileAttachment(
        fileName: fileName,
        fileSize: fileSize,
        extension: extension.toUpperCase(),
      ),
    );

    _appendMessage(chatId, message);
  }

  void sendDeadlineMessage({
    required String chatId,
    required String title,
    required DateTime dueDate,
    required DeadlinePriority priority,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final chat = getChatById(chatId);
    final message = ChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      chatId: chatId,
      senderId: currentUser.id,
      text: trimmed,
      timestamp: DateTime.now(),
      type: MessageType.deadline,
      deadlineDue: dueDate,
    );

    _appendMessage(chatId, message);
    _deadlineController.addDeadline(
      title: trimmed,
      subject: chat?.title ?? 'Учебный чат',
      dueDate: dueDate,
      priority: priority,
      chatId: chatId,
    );
  }

  // --- Reactions & Polls ---

  void toggleReaction({
    required String chatId,
    required String messageId,
    required String emoji,
  }) {
    final list = _repository.messagesByChat[chatId];
    if (list == null) return;
    final idx = list.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;

    final msg = list[idx];
    final updated = <String, List<String>>{};
    for (final entry in msg.reactions.entries) {
      updated[entry.key] = List<String>.from(entry.value);
    }

    final usersForEmoji = updated.putIfAbsent(emoji, () => []);
    if (usersForEmoji.contains(currentUser.id)) {
      usersForEmoji.remove(currentUser.id);
      if (usersForEmoji.isEmpty) updated.remove(emoji);
    } else {
      usersForEmoji.add(currentUser.id);
    }

    list[idx] = msg.copyWith(reactions: updated);
    notifyListeners();
  }

  void voteInPoll({
    required String chatId,
    required String messageId,
    required String optionId,
  }) {
    final list = _repository.messagesByChat[chatId];
    if (list == null) return;
    final idx = list.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;

    final msg = list[idx];
    final newOptions = msg.pollOptions.map((opt) {
      final voters = List<String>.from(opt.voterIds)..remove(currentUser.id);
      if (opt.id == optionId) {
        voters.add(currentUser.id);
      }
      return opt.copyWith(voterIds: voters);
    }).toList();

    list[idx] = msg.copyWith(pollOptions: newOptions);
    notifyListeners();
  }

  // --- Helpers & Live Peer Simulation ---

  void _appendMessage(String chatId, ChatMessage message) {
    final list = _repository.messagesByChat.putIfAbsent(chatId, () => []);
    list.add(message);
    notifyListeners();
  }

  void _scheduleSimulatedReply(String chatId, String userText) {
    final chat = getChatById(chatId);
    if (chat == null) return;

    final peerIds =
        chat.memberIds.where((id) => id != currentUser.id).toList();
    if (peerIds.isEmpty) return;

    final responder =
        getUserById(peerIds[DateTime.now().millisecond % peerIds.length]);

    final startTyping = Timer(const Duration(milliseconds: 550), () {
      if (_disposed) return;
      _typingByChat[chatId] = responder;
      notifyListeners();
    });

    final sendReply = Timer(const Duration(milliseconds: 2100), () {
      if (_disposed) return;
      _typingByChat.remove(chatId);
      final replyText = _generateContextualReply(responder, userText);
      _appendMessage(
        chatId,
        ChatMessage(
          id: 'm_${DateTime.now().microsecondsSinceEpoch}',
          chatId: chatId,
          senderId: responder.id,
          text: replyText,
          timestamp: DateTime.now(),
        ),
      );
    });

    _activeTimers.addAll([startTyping, sendReply]);
  }

  String _generateContextualReply(StudentUser peer, String incoming) {
    final lower = incoming.toLowerCase();
    if (peer.isProfessor) {
      if (lower.contains('?')) {
        return 'Хороший вопрос! Разберём этот момент подробнее на ближайшей практике.';
      }
      return 'Принято, спасибо за обновление. Продолжайте в том же духе!';
    }
    if (lower.contains('конспект') || lower.contains('файл')) {
      return 'О, супер, спасибо! Как раз искал(а) эти материалы к экзамену 🙌';
    }
    if (lower.contains('дедлайн') || lower.contains('лаб')) {
      return 'Понял(а), успеем до дедлайна! Если что — созвонимся вечером.';
    }
    if (lower.contains('привет') || lower.contains('всем')) {
      return 'Привет! Как продвигается проект?';
    }
    if (lower.contains('?')) {
      return 'Да, всё в силе! Можем собраться в коворкинге после пары.';
    }
    return 'Звучит отлично 👍 Поддерживаю!';
  }

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _activeTimers) {
      timer.cancel();
    }
    super.dispose();
  }
}
