import 'package:flutter/material.dart';
import '../../../domain/models/deadline_model.dart';
import '../../../domain/models/message_model.dart';
import '../../../state/app_scope.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/user_avatar.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId});

  final String chatId;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  ChatMessage? _replyingTo;

  static const List<String> _quickEmojis = ['🔥', '👍', '❤️', '😂', '👀', '🚀'];

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendText() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    AppScope.of(context).chat.sendTextMessage(
          chatId: widget.chatId,
          text: text,
          replyTo: _replyingTo,
        );
    _msgCtrl.clear();
    setState(() => _replyingTo = null);
    _scrollToBottom();
  }

  void _openMessageActions(ChatMessage message) {
    final chatCtrl = AppScope.of(context).chat;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _quickEmojis.map((emoji) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      chatCtrl.toggleReaction(
                        chatId: widget.chatId,
                        messageId: message.id,
                        emoji: emoji,
                      );
                      Navigator.pop(ctx);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(emoji, style: const TextStyle(fontSize: 26)),
                    ),
                  );
                }).toList(),
              ),
              const Divider(height: 20),
              ListTile(
                leading: const Icon(Icons.reply_rounded),
                title: const Text('Ответить'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _replyingTo = message);
                },
              ),
              ListTile(
                leading: const Icon(Icons.push_pin_outlined),
                title: const Text('Закрепить в шапке чата'),
                onTap: () {
                  chatCtrl.pinMessage(widget.chatId, message.text);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Сообщение закреплено')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAttachmentMenu() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.poll_rounded),
              title: const Text('Создать опрос'),
              subtitle: const Text('Голосование прямо в чате'),
              onTap: () {
                Navigator.pop(ctx);
                _showCreatePollDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_available_rounded),
              title: const Text('Отправить дедлайн'),
              subtitle: const Text('Автоматически добавится во вкладку «Дедлайны»'),
              onTap: () {
                Navigator.pop(ctx);
                _showCreateDeadlineDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_rounded),
              title: const Text('Прикрепить конспект (PDF)'),
              subtitle: const Text('Быстрая отправка учебного материала'),
              onTap: () {
                Navigator.pop(ctx);
                AppScope.of(context).chat.sendFileMessage(
                      chatId: widget.chatId,
                      fileName: 'Study_Notes_${DateTime.now().day}.pdf',
                      extension: 'PDF',
                      fileSize: '1.8 МБ',
                      caption: 'Свежий конспект с пары',
                    );
                _scrollToBottom();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreatePollDialog() async {
    final qCtrl = TextEditingController();
    final o1Ctrl = TextEditingController();
    final o2Ctrl = TextEditingController();
    final o3Ctrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Новый опрос',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: qCtrl,
              decoration: const InputDecoration(labelText: 'Вопрос'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: o1Ctrl,
              decoration: const InputDecoration(labelText: 'Вариант 1'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: o2Ctrl,
              decoration: const InputDecoration(labelText: 'Вариант 2'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: o3Ctrl,
              decoration:
                  const InputDecoration(labelText: 'Вариант 3 (необязательно)'),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                if (qCtrl.text.trim().isEmpty ||
                    o1Ctrl.text.trim().isEmpty ||
                    o2Ctrl.text.trim().isEmpty) {
                  return;
                }
                AppScope.of(context).chat.sendPollMessage(
                      chatId: widget.chatId,
                      question: qCtrl.text,
                      options: [o1Ctrl.text, o2Ctrl.text, o3Ctrl.text],
                    );
                Navigator.pop(ctx);
                _scrollToBottom();
              },
              icon: const Icon(Icons.send_rounded),
              label: const Text('Опубликовать опрос'),
            ),
          ],
        ),
      ),
    );

    qCtrl.dispose();
    o1Ctrl.dispose();
    o2Ctrl.dispose();
    o3Ctrl.dispose();
  }

  Future<void> _showCreateDeadlineDialog() async {
    final titleCtrl = TextEditingController();
    int daysAhead = 2;
    DeadlinePriority priority = DeadlinePriority.high;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Отправить дедлайн в чат',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Что нужно сдать?',
                  hintText: 'Например: Лабораторная №5 по БД',
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [1, 2, 4, 7].map((d) {
                  return ChoiceChip(
                    label: Text(d == 1 ? 'Завтра' : 'Через $d дн.'),
                    selected: daysAhead == d,
                    onSelected: (_) => setSheetState(() => daysAhead = d),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SegmentedButton<DeadlinePriority>(
                segments: DeadlinePriority.values
                    .map(
                      (p) => ButtonSegment(
                        value: p,
                        label: Text(p.label),
                      ),
                    )
                    .toList(),
                selected: {priority},
                onSelectionChanged: (v) =>
                    setSheetState(() => priority = v.first),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  AppScope.of(context).chat.sendDeadlineMessage(
                        chatId: widget.chatId,
                        title: titleCtrl.text,
                        dueDate: DateTime.now().add(Duration(days: daysAhead)),
                        priority: priority,
                      );
                  Navigator.pop(ctx);
                  _scrollToBottom();
                },
                icon: const Icon(Icons.event_available_rounded),
                label: const Text('Отправить и добавить в трекер'),
              ),
            ],
          ),
        ),
      ),
    );

    titleCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatCtrl = AppScope.of(context).chat;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: chatCtrl,
      builder: (context, _) {
        final chat = chatCtrl.getChatById(widget.chatId);
        if (chat == null) {
          return const Scaffold(body: Center(child: Text('Чат не найден')));
        }

        final messages = chatCtrl.messagesFor(widget.chatId);
        final typingUser = chatCtrl.typingUserInChat(widget.chatId);
        final peer = chat.peerUserId != null
            ? chatCtrl.getUserById(chat.peerUserId!)
            : null;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: [
                if (peer != null)
                  UserAvatar(user: peer, radius: 19)
                else
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: chat.category.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      chat.displayIcon,
                      color: chat.category.color,
                      size: 20,
                    ),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chat.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        typingUser != null
                            ? '${typingUser.name} печатает...'
                            : chat.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: typingUser != null
                              ? cs.primary
                              : cs.onSurfaceVariant,
                          fontWeight: typingUser != null
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // Pinned Banner
              if (chat.pinnedMessageText != null &&
                  chat.pinnedMessageText!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer.withValues(alpha: 0.55),
                    border: Border(
                      bottom: BorderSide(
                        color: cs.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.push_pin_rounded,
                        size: 16,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          chat.pinnedMessageText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Messages List
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final sender = chatCtrl.getUserById(msg.senderId);
                    final isMe = msg.senderId == chatCtrl.currentUser.id;
                    final showHeader = index == 0 ||
                        messages[index - 1].senderId != msg.senderId;

                    return MessageBubble(
                      message: msg,
                      sender: sender,
                      isMe: isMe,
                      currentUserId: chatCtrl.currentUser.id,
                      showSenderHeader: showHeader,
                      onLongPress: () => _openMessageActions(msg),
                      onToggleReaction: (emoji) => chatCtrl.toggleReaction(
                        chatId: widget.chatId,
                        messageId: msg.id,
                        emoji: emoji,
                      ),
                      onVotePoll: (optionId) => chatCtrl.voteInPoll(
                        chatId: widget.chatId,
                        messageId: msg.id,
                        optionId: optionId,
                      ),
                      onOpenFile: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Файл «${msg.attachment?.fileName}» сохранён в загрузки',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Reply Preview Bar
              if (_replyingTo != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  color: cs.surfaceContainerHigh,
                  child: Row(
                    children: [
                      Icon(Icons.reply_rounded, size: 18, color: cs.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chatCtrl.getUserById(_replyingTo!.senderId).name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                            Text(
                              _replyingTo!.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => setState(() => _replyingTo = null),
                      ),
                    ],
                  ),
                ),

              // Input Composer
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Вложения: опрос, дедлайн, конспект',
                        onPressed: _openAttachmentMenu,
                        icon: const Icon(Icons.add_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendText(),
                          decoration: const InputDecoration(
                            hintText: 'Сообщение...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Отправить',
                        onPressed: _sendText,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
