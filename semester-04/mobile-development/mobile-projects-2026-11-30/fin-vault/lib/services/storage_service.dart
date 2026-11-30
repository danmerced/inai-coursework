import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/finance_models.dart';

class FinanceSnapshot {
  const FinanceSnapshot({
    required this.transactions,
    required this.budgets,
    required this.goals,
    required this.recurring,
  });

  final List<FinanceTransaction> transactions;
  final List<BudgetLimit> budgets;
  final List<SavingsGoal> goals;
  final List<RecurringPayment> recurring;

  Map<String, dynamic> toJson() => {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'transactions': transactions.map((e) => e.toJson()).toList(),
        'budgets': budgets.map((e) => e.toJson()).toList(),
        'goals': goals.map((e) => e.toJson()).toList(),
        'recurring': recurring.map((e) => e.toJson()).toList(),
      };

  factory FinanceSnapshot.fromJson(Map<String, dynamic> json) {
    final txs = (json['transactions'] as List<dynamic>? ?? [])
        .map((e) => FinanceTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
    final bgs = (json['budgets'] as List<dynamic>? ?? [])
        .map((e) => BudgetLimit.fromJson(e as Map<String, dynamic>))
        .toList();
    final gls = (json['goals'] as List<dynamic>? ?? [])
        .map((e) => SavingsGoal.fromJson(e as Map<String, dynamic>))
        .toList();
    final recs = (json['recurring'] as List<dynamic>? ?? [])
        .map((e) => RecurringPayment.fromJson(e as Map<String, dynamic>))
        .toList();
    return FinanceSnapshot(
      transactions: txs,
      budgets: bgs,
      goals: gls,
      recurring: recs,
    );
  }
}

class StorageService {
  static const _kDataKey = 'fv_finance_snapshot_v1';

  Future<FinanceSnapshot?> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kDataKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return FinanceSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSnapshot(FinanceSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDataKey, jsonEncode(snapshot.toJson()));
  }

  Future<void> exportCsv({
    required List<FinanceTransaction> transactions,
    required double usdRate,
    String filePrefix = 'finvault_export',
  }) async {
    final rows = <List<dynamic>>[
      [
        'Дата',
        'Время',
        'Тип',
        'Категория',
        'Сумма (KGS)',
        'Сумма (USD)',
        'Комментарий',
      ],
    ];

    for (final tx in transactions) {
      final d = tx.date;
      final dateStr =
          '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
      final timeStr =
          '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
      final usd = usdRate > 0 ? tx.amount / usdRate : 0.0;
      rows.add([
        dateStr,
        timeStr,
        tx.isIncome ? 'Доход' : 'Расход',
        tx.category.name,
        tx.amount.toStringAsFixed(2),
        usd.toStringAsFixed(2),
        tx.comment,
      ]);
    }

    final csvString = const ListToCsvConverter().convert(rows);
    // UTF-8 BOM for clean Cyrillic display in Excel
    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(csvString)];

    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final path = '${dir.path}/${filePrefix}_$stamp.csv';
    final file = File(path);
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(path)],
      subject: 'Экспорт операций FinVault',
      text: 'Таблица операций из FinVault ($stamp)',
    );
  }

  String encodeBackupJson(FinanceSnapshot snapshot) {
    return const JsonEncoder.withIndent('  ').convert(snapshot.toJson());
  }

  FinanceSnapshot decodeBackupJson(String rawJson) {
    final map = jsonDecode(rawJson) as Map<String, dynamic>;
    return FinanceSnapshot.fromJson(map);
  }
}
