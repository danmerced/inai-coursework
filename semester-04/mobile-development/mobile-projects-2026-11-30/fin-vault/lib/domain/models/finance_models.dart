import 'package:flutter/material.dart';

enum TransactionType {
  income(label: 'Доход'),
  expense(label: 'Расход');

  const TransactionType({required this.label});
  final String label;
}

class FinanceCategory {
  const FinanceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  static const List<FinanceCategory> expenseCategories = [
    FinanceCategory(
      id: 'food',
      name: 'Еда и кафе',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFEF4444),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'transport',
      name: 'Транспорт',
      icon: Icons.directions_car_rounded,
      color: Color(0xFFF97316),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'shopping',
      name: 'Покупки',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFEC4899),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'bills',
      name: 'Счета и ЖКХ',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFF6366F1),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'health',
      name: 'Здоровье',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF14B8A6),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'fun',
      name: 'Развлечения',
      icon: Icons.sports_esports_rounded,
      color: Color(0xFF8B5CF6),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'education',
      name: 'Обучение',
      icon: Icons.school_rounded,
      color: Color(0xFF3B82F6),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'other_exp',
      name: 'Другое',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFF64748B),
      type: TransactionType.expense,
    ),
  ];

  static const List<FinanceCategory> incomeCategories = [
    FinanceCategory(
      id: 'salary',
      name: 'Зарплата',
      icon: Icons.payments_rounded,
      color: Color(0xFF16A34A),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'freelance',
      name: 'Фриланс',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF0EA5E9),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'business',
      name: 'Бизнес',
      icon: Icons.business_center_rounded,
      color: Color(0xFF0D9488),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'invest',
      name: 'Инвестиции',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF8B5CF6),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'gift',
      name: 'Подарок',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFF59E0B),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'other_inc',
      name: 'Прочее',
      icon: Icons.add_circle_outline_rounded,
      color: Color(0xFF64748B),
      type: TransactionType.income,
    ),
  ];

  static List<FinanceCategory> get all => [
        ...expenseCategories,
        ...incomeCategories,
      ];

  static FinanceCategory byId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => expenseCategories.last,
    );
  }
}

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.comment,
  });

  final String id;
  final TransactionType type;
  final double amount; // stored in base currency (KGS)
  final String categoryId;
  final DateTime date;
  final String comment;

  FinanceCategory get category => FinanceCategory.byId(categoryId);
  bool get isIncome => type == TransactionType.income;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'comment': comment,
      };

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) {
    return FinanceTransaction(
      id: json['id'] as String,
      type: TransactionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String,
      date: DateTime.parse(json['date'] as String),
      comment: (json['comment'] as String?) ?? '',
    );
  }
}

class BudgetLimit {
  const BudgetLimit({
    required this.categoryId,
    required this.monthlyLimit,
  });

  final String categoryId;
  final double monthlyLimit;

  FinanceCategory get category => FinanceCategory.byId(categoryId);

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        'monthlyLimit': monthlyLimit,
      };

  factory BudgetLimit.fromJson(Map<String, dynamic> json) {
    return BudgetLimit(
      categoryId: json['categoryId'] as String,
      monthlyLimit: (json['monthlyLimit'] as num).toDouble(),
    );
  }
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.iconCodePoint,
    required this.colorValue,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final int iconCodePoint;
  final int colorValue;

  double get progress =>
      targetAmount <= 0 ? 0.0 : (currentAmount / targetAmount).clamp(0.0, 1.0).toDouble();

  bool get isCompleted => currentAmount >= targetAmount;

  SavingsGoal copyWith({double? currentAmount}) {
    return SavingsGoal(
      id: id,
      title: title,
      targetAmount: targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'iconCodePoint': iconCodePoint,
        'colorValue': colorValue,
      };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as String,
      title: json['title'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num).toDouble(),
      iconCodePoint: json['iconCodePoint'] as int,
      colorValue: json['colorValue'] as int,
    );
  }
}

class RecurringPayment {
  const RecurringPayment({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.dayOfMonth,
    this.lastPaidIso,
  });

  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final int dayOfMonth;
  final String? lastPaidIso;

  FinanceCategory get category => FinanceCategory.byId(categoryId);

  bool get isPaidThisMonth {
    if (lastPaidIso == null) return false;
    final dt = DateTime.tryParse(lastPaidIso!);
    if (dt == null) return false;
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month;
  }

  RecurringPayment copyWith({String? lastPaidIso}) {
    return RecurringPayment(
      id: id,
      title: title,
      amount: amount,
      categoryId: categoryId,
      dayOfMonth: dayOfMonth,
      lastPaidIso: lastPaidIso ?? this.lastPaidIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'categoryId': categoryId,
        'dayOfMonth': dayOfMonth,
        'lastPaidIso': lastPaidIso,
      };

  factory RecurringPayment.fromJson(Map<String, dynamic> json) {
    return RecurringPayment(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String,
      dayOfMonth: json['dayOfMonth'] as int,
      lastPaidIso: json['lastPaidIso'] as String?,
    );
  }
}
