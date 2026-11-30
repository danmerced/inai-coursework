import 'package:flutter/material.dart';

enum StudyStatus {
  online(label: 'В сети', icon: Icons.circle, color: Color(0xFF16A34A)),
  inClass(label: 'На паре', icon: Icons.school_rounded, color: Color(0xFFD97706)),
  studying(label: 'Делаю лабу', icon: Icons.laptop_mac_rounded, color: Color(0xFF7C3AED)),
  library(label: 'В библиотеке', icon: Icons.menu_book_rounded, color: Color(0xFF2563EB)),
  offline(label: 'Не в сети', icon: Icons.bedtime_rounded, color: Color(0xFF64748B));

  const StudyStatus({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class StudentUser {
  const StudentUser({
    required this.id,
    required this.name,
    required this.group,
    required this.faculty,
    required this.avatarColor,
    this.isProfessor = false,
    this.status = StudyStatus.online,
    this.bio = '',
  });

  final String id;
  final String name;
  final String group;
  final String faculty;
  final Color avatarColor;
  final bool isProfessor;
  final StudyStatus status;
  final String bio;

  bool get isOnline => status != StudyStatus.offline;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  StudentUser copyWith({
    StudyStatus? status,
    String? bio,
  }) {
    return StudentUser(
      id: id,
      name: name,
      group: group,
      faculty: faculty,
      avatarColor: avatarColor,
      isProfessor: isProfessor,
      status: status ?? this.status,
      bio: bio ?? this.bio,
    );
  }
}
