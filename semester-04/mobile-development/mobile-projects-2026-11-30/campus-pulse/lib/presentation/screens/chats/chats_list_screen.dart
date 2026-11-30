import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/chat_model.dart';
import '../../../domain/models/message_model.dart';
import '../../../state/app_scope.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_avatar.dart';
import 'chat_room_screen.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openChat(ChatRoom chat) {
    AppScope.of(context).chat.markChatAsRead(chat.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(chatId: chat.id),
      ),
    );
  }

  Future<void> _showCreateRoomSheet() async {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    ChatCategory category = ChatCategory.subject;

    final created = await showModalBottomSheet<ChatRoom>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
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
                    'Новый учебный чат',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Название чата',
                      hintText: 'Например: Диплом 2026',
                      prefixIcon: Icon(Icons.forum_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subtitleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Описание',
                      hintText: 'Коротко о теме канала',
                      prefixIcon: Icon(Icons.short_text_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Категория',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChatCategory.group,
                      ChatCategory.subject,
                      ChatCategory.campus,
                    ].map((cat) {
                      return ChoiceChip(
                        avatar: Icon(cat.icon, size: 17),
                        label: Text(cat.label),
                        selected: category == cat,
                        onSelected: (_) =>
                            setSheetState(() => category = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      final room = AppScope.of(context).chat.createRoom(
                            title: titleCtrl.text,
                            subtitle: subtitleCtrl.text,
                            category: category,
                          );
                      Navigator.of(ctx).pop(room);
                    },
                    icon: const Icon(Icons.add_comment_rounded),
                    label: const Text('Создать чат'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    subtitleCtrl.dispose();

    if (created != null && mounted) {
      _openChat(created);
    }
  }

  String _previewForMessage(ChatMessage? msg, String currentUserId) {
    if (msg == null) return 'Нет сообщений';
    final prefix = msg.senderId == currentUserId ? 'Вы: ' : '';
    switch (msg.type) {
      case MessageType.poll:
        return '$prefix📊 Опрос: ${msg.text}';
      case MessageType.file:
        return '$prefix📎 ${msg.attachment?.fileName ?? 'Файл'}';
      case MessageType.deadline:
        return '$prefix⏰ Дедлайн: ${msg.text}';
      case MessageType.text:
        return '$prefix${msg.text}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatCtrl = AppScope.of(context).chat;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: chatCtrl,
      builder: (context, _) {
        final chats = chatCtrl.filteredChats;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.bolt_rounded, size: 25),
                SizedBox(width: 8),
                Text('CampusPulse'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: Icon(
                    chatCtrl.currentUser.status.icon,
                    size: 14,
                    color: chatCtrl.currentUser.status.color,
                  ),
                  label: Text(
                    chatCtrl.currentUser.status.label,
                    style: const TextStyle(fontSize: 12),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showCreateRoomSheet,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Новый чат'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: SearchBar(
                  controller: _searchCtrl,
                  hintText: 'Поиск чатов, предметов, сообщений...',
                  leading: const Icon(Icons.search_rounded),
                  trailing: [
                    if (_searchCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          chatCtrl.setSearchQuery('');
                        },
                      ),
                  ],
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor:
                      WidgetStatePropertyAll(cs.surfaceContainerHigh),
                  onChanged: chatCtrl.setSearchQuery,
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Все'),
                      selected: chatCtrl.selectedCategory == null,
                      onSelected: (_) => chatCtrl.selectCategory(null),
                    ),
                    const SizedBox(width: 8),
                    ...ChatCategory.values.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(cat.icon, size: 17),
                          label: Text(cat.label),
                          selected: chatCtrl.selectedCategory == cat,
                          onSelected: (selected) =>
                              chatCtrl.selectCategory(selected ? cat : null),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: chats.isEmpty
                    ? EmptyStateView(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Чаты не найдены',
                        subtitle:
                            'Попробуйте изменить поиск или создайте новый учебный канал.',
                        actionLabel: 'Сбросить фильтры',
                        onAction: () {
                          _searchCtrl.clear();
                          chatCtrl.setSearchQuery('');
                          chatCtrl.selectCategory(null);
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                        itemCount: chats.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final chat = chats[index];
                          final lastMsg = chatCtrl.lastMessageFor(chat.id);
                          final peer = chat.peerUserId != null
                              ? chatCtrl.getUserById(chat.peerUserId!)
                              : null;

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openChat(chat),
                              onLongPress: () => _showRoomOptions(chat),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    if (peer != null)
                                      UserAvatar(user: peer, radius: 24)
                                    else
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: chat.category.color
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Icon(
                                          chat.displayIcon,
                                          color: chat.category.color,
                                          size: 24,
                                        ),
                                      ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  chat.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ),
                                              if (chat.isPinned)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    left: 4,
                                                  ),
                                                  child: Icon(
                                                    Icons.push_pin_rounded,
                                                    size: 15,
                                                    color: cs.primary,
                                                  ),
                                                ),
                                              if (chat.isMuted)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    left: 4,
                                                  ),
                                                  child: Icon(
                                                    Icons
                                                        .notifications_off_rounded,
                                                    size: 15,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              const SizedBox(width: 6),
                                              if (lastMsg != null)
                                                Text(
                                                  AppFormatters.chatTimestamp(
                                                    lastMsg.timestamp,
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _previewForMessage(
                                                    lastMsg,
                                                    chatCtrl.currentUser.id,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ),
                                              if (chat.unreadCount > 0) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: cs.primary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${chat.unreadCount}',
                                                    style: TextStyle(
                                                      color: cs.onPrimary,
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRoomOptions(ChatRoom chat) {
    final chatCtrl = AppScope.of(context).chat;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                chat.isPinned
                    ? Icons.push_pin_outlined
                    : Icons.push_pin_rounded,
              ),
              title: Text(chat.isPinned ? 'Открепить чат' : 'Закрепить чат'),
              onTap: () {
                chatCtrl.togglePinChat(chat.id);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(
                chat.isMuted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              title: Text(
                chat.isMuted
                    ? 'Включить уведомления'
                    : 'Отключить уведомления',
              ),
              onTap: () {
                chatCtrl.toggleMuteChat(chat.id);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}
