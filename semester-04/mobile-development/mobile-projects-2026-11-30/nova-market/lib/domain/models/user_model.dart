import 'package:flutter/material.dart';

enum UserRole {
  buyer(label: 'Покупатель', icon: Icons.shopping_bag_rounded),
  admin(label: 'Администратор', icon: Icons.admin_panel_settings_rounded);

  const UserRole({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone = '+996 555 000 111',
    this.defaultAddress = 'г. Бишкек, пр. Чуй, 155',
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String phone;
  final String defaultAddress;

  bool get isAdmin => role == UserRole.admin;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
