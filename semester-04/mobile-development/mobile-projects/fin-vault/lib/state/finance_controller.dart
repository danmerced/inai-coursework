import 'package:flutter/material.dart';
import '../domain/models/finance_models.dart';
import '../services/currency_service.dart';
import '../services/storage_service.dart';

enum DateFilterPeriod {
  all(label: 'Все'),
  today(label: 'Сегодня'),
  week(label: '7 дней'),
  month(label: 'Месяц');

  const DateFilterPeriod({required this.label});
  final String label;
}

class FinanceController extends ChangeNotifier {
  FinanceController(this._storage, this._currency);

  final StorageService _storage;
  final CurrencyService _currency;

  List<FinanceTransaction> _transactions = [];
  List<BudgetLimit> _budgets = [];
  List<SavingsGoal> _goals = [];
  List<RecurringPayment> _recurring = [];

  double _usdRate = CurrencyService.defaultUsdRate;
  bool _isLoaded = false;

  // History filters
  String _searchQuery = '';
  TransactionType? _filterType;
  String? _filterCategoryId;
  DateFilterPeriod _datePeriod = DateFilterPeriod.all;

  bool get isLoaded => _isLoaded;
  double get usdRate => _usdRate;
  List<FinanceTransaction> get allTransactions =>
      List.unmodifiable(_transactions);
  List<BudgetLimit> get budgets => List.unmodifiable(_budgets);
  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  List<RecurringPayment> get recurringPayments => List.unmodifiable(_recurring);

  String get searchQuery => _searchQuery;
  TransactionType? get filterType => _filterType;
  String? get filterCategoryId => _filterCategoryId;
  DateFilterPeriod get datePeriod => _datePeriod;

  Future<void> init() async {
    _usdRate = await _currency.loadUsdRate();
    final snap = await _storage.loadSnapshot();
    if (snap != null) {
      _transactions = snap.transactions;
      _budgets = snap.budgets;
      _goals = snap.goals;
      _recurring = snap.recurring;
    } else {
      _seedDemoData();
      await _persist();
    }
    _sortTransactions();
    _isLoaded = true;
    notifyListeners();
  }

  void _seedDemoData() {
    final now = DateTime.now();
    _transactions = [
      FinanceTransaction(
        id: 'tx_1',
        type: TransactionType.income,
        amount: 65000,
        categoryId: 'salary',
        date: now.subtract(const Duration(days: 10)),
        comment: 'Аванс и основная зарплата',
      ),
      FinanceTransaction(
        id: 'tx_2',
        type: TransactionType.expense,
        amount: 18500,
        categoryId: 'bills',
        date: now.subtract(const Duration(days: 8)),
        comment: 'Аренда и коммуналка',
      ),
      FinanceTransaction(
        id: 'tx_3',
        type: TransactionType.expense,
        amount: 4200,
        categoryId: 'food',
        date: now.subtract(const Duration(days: 5)),
        comment: 'Продукты на неделю',
      ),
      FinanceTransaction(
        id: 'tx_4',
        type: TransactionType.income,
        amount: 14500,
        categoryId: 'freelance',
        date: now.subtract(const Duration(days: 3)),
        comment: 'Доработка Flutter-модуля',
      ),
      FinanceTransaction(
        id: 'tx_5',
        type: TransactionType.expense,
        amount: 1850,
        categoryId: 'transport',
        date: now.subtract(const Duration(days: 2)),
        comment: 'Такси и заправка',
      ),
      FinanceTransaction(
        id: 'tx_6',
        type: TransactionType.expense,
        amount: 2900,
        categoryId: 'fun',
        date: now.subtract(const Duration(days: 1)),
        comment: 'Кино и ужин с друзьями',
      ),
      FinanceTransaction(
        id: 'tx_7',
        type: TransactionType.expense,
        amount: 950,
        categoryId: 'food',
        date: now.subtract(const Duration(hours: 4)),
        comment: 'Кофе и обед',
      ),
    ];

    _budgets = const [
      BudgetLimit(categoryId: 'food', monthlyLimit: 12000),
      BudgetLimit(categoryId: 'transport', monthlyLimit: 5000),
      BudgetLimit(categoryId: 'fun', monthlyLimit: 6000),
    ];

    _goals = [
      SavingsGoal(
        id: 'goal_1',
        title: 'Подушка безопасности',
        targetAmount: 100000,
        currentAmount: 38000,
        iconCodePoint: Icons.shield_rounded.codePoint,
        colorValue: const Color(0xFF0F766E).toARGB32(),
      ),
      SavingsGoal(
        id: 'goal_2',
        title: 'Новый ноутбук',
        targetAmount: 85000,
        currentAmount: 24500,
        iconCodePoint: Icons.laptop_mac_rounded.codePoint,
        colorValue: const Color(0xFF2563EB).toARGB32(),
      ),
    ];

    _recurring = const [
      RecurringPayment(
        id: 'rec_1',
        title: 'Домашний интернет',
        amount: 1200,
        categoryId: 'bills',
        dayOfMonth: 5,
      ),
      RecurringPayment(
        id: 'rec_2',
        title: 'Облако и подписки',
        amount: 890,
        categoryId: 'fun',
        dayOfMonth: 15,
      ),
      RecurringPayment(
        id: 'rec_3',
        title: 'Спортзал',
        amount: 3500,
        categoryId: 'health',
        dayOfMonth: 20,
      ),
    ];
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> _persist() async {
    await _storage.saveSnapshot(
      FinanceSnapshot(
        transactions: _transactions,
        budgets: _budgets,
        goals: _goals,
        recurring: _recurring,
      ),
    );
  }

  // --- Computed Metrics ---

  double get totalBalance {
    double sum = 0;
    for (final tx in _transactions) {
      sum += tx.isIncome ? tx.amount : -tx.amount;
    }
    return sum;
  }

  double toUsd(double kgs) => _usdRate > 0 ? kgs / _usdRate : 0.0;

  double get monthIncome => _sumForCurrentMonth(TransactionType.income);
  double get monthExpense => _sumForCurrentMonth(TransactionType.expense);

  double _sumForCurrentMonth(TransactionType type) {
    final now = DateTime.now();
    return _transactions
        .where(
          (tx) =>
              tx.type == type &&
              tx.date.year == now.year &&
              tx.date.month == now.month,
        )
        .fold(0.0, (acc, tx) => acc + tx.amount);
  }

  double spentInCategoryThisMonth(String categoryId) {
    final now = DateTime.now();
    return _transactions
        .where(
          (tx) =>
              !tx.isIncome &&
              tx.categoryId == categoryId &&
              tx.date.year == now.year &&
              tx.date.month == now.month,
        )
        .fold(0.0, (acc, tx) => acc + tx.amount);
  }

  Map<String, double> expensesByCategory({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final map = <String, double>{};
    for (final tx in _transactions) {
      if (!tx.isIncome && tx.date.isAfter(cutoff)) {
        map[tx.categoryId] = (map[tx.categoryId] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  int get unpaidRecurringCount =>
      _recurring.where((r) => !r.isPaidThisMonth).length;

  // --- Filtered History ---

  List<FinanceTransaction> get filteredTransactions {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    return _transactions.where((tx) {
      if (_filterType != null && tx.type != _filterType) return false;
      if (_filterCategoryId != null && tx.categoryId != _filterCategoryId) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final inComment = tx.comment.toLowerCase().contains(q);
        final inCat = tx.category.name.toLowerCase().contains(q);
        if (!inComment && !inCat) return false;
      }
      switch (_datePeriod) {
        case DateFilterPeriod.all:
          return true;
        case DateFilterPeriod.today:
          return !tx.date.isBefore(todayStart);
        case DateFilterPeriod.week:
          return tx.date.isAfter(now.subtract(const Duration(days: 7)));
        case DateFilterPeriod.month:
          return tx.date.year == now.year && tx.date.month == now.month;
      }
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void setFilterType(TransactionType? type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterCategory(String? categoryId) {
    _filterCategoryId = categoryId;
    notifyListeners();
  }

  void setDatePeriod(DateFilterPeriod period) {
    _datePeriod = period;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _filterType = null;
    _filterCategoryId = null;
    _datePeriod = DateFilterPeriod.all;
    notifyListeners();
  }

  // --- CRUD Operations ---

  Future<void> addTransaction({
    required TransactionType type,
    required double amount,
    required String categoryId,
    required String comment,
    DateTime? date,
  }) async {
    final tx = FinanceTransaction(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      amount: amount,
      categoryId: categoryId,
      date: date ?? DateTime.now(),
      comment: comment.trim(),
    );
    _transactions.insert(0, tx);
    _sortTransactions();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    await _persist();
    notifyListeners();
  }

  // --- Budgets ---

  Future<void> setBudget(String categoryId, double monthlyLimit) async {
    _budgets.removeWhere((b) => b.categoryId == categoryId);
    if (monthlyLimit > 0) {
      _budgets.add(
        BudgetLimit(categoryId: categoryId, monthlyLimit: monthlyLimit),
      );
    }
    await _persist();
    notifyListeners();
  }

  Future<void> removeBudget(String categoryId) async {
    _budgets.removeWhere((b) => b.categoryId == categoryId);
    await _persist();
    notifyListeners();
  }

  // --- Goals ---

  Future<void> addGoal({
    required String title,
    required double targetAmount,
    required IconData icon,
    required Color color,
  }) async {
    _goals.add(
      SavingsGoal(
        id: 'goal_${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        targetAmount: targetAmount,
        currentAmount: 0,
        iconCodePoint: icon.codePoint,
        colorValue: color.toARGB32(),
      ),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> contributeToGoal(String goalId, double amount) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx == -1 || amount <= 0) return;
    final goal = _goals[idx];
    _goals[idx] = goal.copyWith(currentAmount: goal.currentAmount + amount);
    await addTransaction(
      type: TransactionType.expense,
      amount: amount,
      categoryId: 'other_exp',
      comment: 'Пополнение цели «${goal.title}»',
    );
  }

  Future<void> deleteGoal(String goalId) async {
    _goals.removeWhere((g) => g.id == goalId);
    await _persist();
    notifyListeners();
  }

  // --- Recurring Payments ---

  Future<void> addRecurring({
    required String title,
    required double amount,
    required String categoryId,
    required int dayOfMonth,
  }) async {
    _recurring.add(
      RecurringPayment(
        id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        amount: amount,
        categoryId: categoryId,
        dayOfMonth: dayOfMonth.clamp(1, 28).toInt(),
      ),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> payRecurring(String id) async {
    final idx = _recurring.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final item = _recurring[idx];
    _recurring[idx] = item.copyWith(
      lastPaidIso: DateTime.now().toIso8601String(),
    );
    await addTransaction(
      type: TransactionType.expense,
      amount: item.amount,
      categoryId: item.categoryId,
      comment: 'Регулярный платёж: ${item.title}',
    );
  }

  Future<void> deleteRecurring(String id) async {
    _recurring.removeWhere((r) => r.id == id);
    await _persist();
    notifyListeners();
  }

  // --- Currency, Export/Import & Reset ---

  Future<void> updateUsdRate(double rate) async {
    if (rate <= 0) return;
    _usdRate = rate;
    await _currency.saveUsdRate(rate);
    notifyListeners();
  }

  Future<void> exportTransactionsCsv({bool filteredOnly = false}) async {
    final list = filteredOnly ? filteredTransactions : _transactions;
    if (list.isEmpty) throw Exception('Нет операций для экспорта');
    await _storage.exportCsv(
      transactions: list,
      usdRate: _usdRate,
      filePrefix: filteredOnly ? 'finvault_filtered' : 'finvault_all',
    );
  }

  String exportBackupJson() {
    return _storage.encodeBackupJson(
      FinanceSnapshot(
        transactions: _transactions,
        budgets: _budgets,
        goals: _goals,
        recurring: _recurring,
      ),
    );
  }

  Future<void> importBackupJson(String rawJson) async {
    final snap = _storage.decodeBackupJson(rawJson);
    _transactions = snap.transactions;
    _budgets = snap.budgets;
    _goals = snap.goals;
    _recurring = snap.recurring;
    _sortTransactions();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _transactions = [];
    _budgets = [];
    _goals = [];
    _recurring = [];
    await _persist();
    notifyListeners();
  }
}
