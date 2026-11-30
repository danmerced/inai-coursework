import 'package:flutter/material.dart';

enum DeadlinePriority {
  high(label: 'Срочно', color: Color(0xFFDC2626)),
  medium(label: 'Обычный', color: Color(0xFFD97706)),
  low(label: 'Не горит', color: Color(0xFF16A34A));

  const DeadlinePriority({required this.label, required this.color});
  final String label;
  final Color color;
}

class StudyDeadline {
  const StudyDeadline({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.priority,
    this.chatId,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subject;
  final DateTime dueDate;
  final DeadlinePriority priority;
  final String? chatId;
  final bool isCompleted;

  StudyDeadline copyWith({bool? isCompleted}) {
    return StudyDeadline(
      id: id,
      title: title,
      subject: subject,
      dueDate: dueDate,
      priority: priority,
      chatId: chatId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
