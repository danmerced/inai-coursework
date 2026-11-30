import 'package:flutter/material.dart';

enum ChatCategory {
  group(label: 'Группа', icon: Icons.groups_rounded, color: Color(0xFF3B82F6)),
  subject(label: 'Предметы', icon: Icons.menu_book_rounded, color: Color(0xFF7C3AED)),
  campus(label: 'Кампус', icon: Icons.apartment_rounded, color: Color(0xFF0D9488)),
  direct(label: 'Личные', icon: Icons.person_rounded, color: Color(0xFFD97706));

  const ChatCategory({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class ChatRoom {
  const ChatRoom({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.memberIds,
    this.isPinned = false,
    this.isMuted = false,
    this.unreadCount = 0,
    this.pinnedMessageText,
    this.peerUserId,
    this.iconOverride,
  });

  final String id;
  final String title;
  final String subtitle;
  final ChatCategory category;
  final List<String> memberIds;
  final bool isPinned;
  final bool isMuted;
  final int unreadCount;
  final String? pinnedMessageText;
  final String? peerUserId;
  final IconData? iconOverride;

  IconData get displayIcon => iconOverride ?? category.icon;

  ChatRoom copyWith({
    bool? isPinned,
    bool? isMuted,
    int? unreadCount,
    String? pinnedMessageText,
  }) {
    return ChatRoom(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      memberIds: memberIds,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      unreadCount: unreadCount ?? this.unreadCount,
      pinnedMessageText: pinnedMessageText ?? this.pinnedMessageText,
      peerUserId: peerUserId,
      iconOverride: iconOverride,
    );
  }
}
