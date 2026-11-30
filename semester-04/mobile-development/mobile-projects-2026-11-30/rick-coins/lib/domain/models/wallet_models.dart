import 'package:flutter/material.dart';

enum ActivityType {
  topUp(label: 'Пополнение', icon: Icons.add_card_rounded, color: Color(0xFF00E5FF)),
  mine(label: 'Микро-вселенная', icon: Icons.bolt_rounded, color: Color(0xFF39FF14)),
  tradeBuy(label: 'Покупка RC', icon: Icons.trending_up_rounded, color: Color(0xFF39FF14)),
  tradeSell(label: 'Продажа RC', icon: Icons.trending_down_rounded, color: Color(0xFFFFD600)),
  marketPurchase(label: 'Покупка PDF', icon: Icons.description_rounded, color: Color(0xFFB388FF)),
  marketSale(label: 'Продажа PDF', icon: Icons.auto_awesome_rounded, color: Color(0xFF39FF14));

  const ActivityType({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class WalletActivity {
  const WalletActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.isPositive,
    required this.timestamp,
  });

  final String id;
  final ActivityType type;
  final String title;
  final String subtitle;
  final String amountLabel;
  final bool isPositive;
  final DateTime timestamp;
}

class TopUpPack {
  const TopUpPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rcAmount,
    required this.usdCost,
    required this.bonusPercent,
    required this.accentColor,
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final double rcAmount;
  final double usdCost;
  final int bonusPercent;
  final Color accentColor;
  final bool isPopular;
}
