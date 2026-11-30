import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/finance_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import '../settings/settings_screen.dart';
import 'add_transaction_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenAdd,
    required this.onSwitchTab,
  });

  final VoidCallback onOpenAdd;
  final ValueChanged<int> onSwitchTab;

  void _openQuickAdd(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddTransactionSheet(initialType: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.finance, app.security]),
      builder: (context, _) {
        final finance = app.finance;
        final sec = app.security;
        final hidden = sec.stealthMode;
        final recent = finance.allTransactions.take(6).toList();

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.shield_rounded,
                    size: 20,
                    color: cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('FinVault'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: hidden ? 'Показать суммы' : 'Скрыть суммы (Stealth)',
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                ),
                onPressed: sec.toggleStealthMode,
              ),
              IconButton(
                tooltip: 'Заблокировать сейчас',
                icon: const Icon(Icons.lock_outline_rounded),
                onPressed: sec.lockNow,
              ),
              IconButton(
                tooltip: 'Настройки',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
            children: [
              // Balance Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cs.primary,
                      cs.primaryContainer,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Общий баланс',
                          style: TextStyle(
                            color: cs.onPrimary.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '1 USD = ${finance.usdRate.toStringAsFixed(2)} KGS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.money(
                        finance.totalBalance,
                        hidden: hidden,
                      ),
                      style: TextStyle(
                        color: cs.onPrimary,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                    Text(
                      hidden
                          ? '•••••• USD'
                          : '≈ ${AppFormatters.money(finance.toUsd(finance.totalBalance), currency: 'USD')}',
                      style: TextStyle(
                        color: cs.onPrimary.withValues(alpha: 0.85),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MonthPill(
                            icon: Icons.arrow_downward_rounded,
                            label: 'Доход (мес.)',
                            value: AppFormatters.money(
                              finance.monthIncome,
                              hidden: hidden,
                            ),
                            color: const Color(0xFF4ADE80),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MonthPill(
                            icon: Icons.arrow_upward_rounded,
                            label: 'Расход (мес.)',
                            value: AppFormatters.money(
                              finance.monthExpense,
                              hidden: hidden,
                            ),
                            color: const Color(0xFFFCA5A5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () =>
                          _openQuickAdd(context, TransactionType.income),
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppTheme.incomeColor,
                      ),
                      label: const Text('Доход'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () =>
                          _openQuickAdd(context, TransactionType.expense),
                      icon: const Icon(
                        Icons.remove_circle_outline_rounded,
                        color: AppTheme.expenseColor,
                      ),
                      label: const Text('Расход'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Budget Alert Preview (if any budget >= 75%)
              if (finance.budgets.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Бюджеты месяца',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      onPressed: () => onSwitchTab(2),
                      child: const Text('Все планы'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: finance.budgets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final b = finance.budgets[index];
                      final spent =
                          finance.spentInCategoryThisMonth(b.categoryId);
                      final ratio =
                          (spent / b.monthlyLimit).clamp(0.0, 1.0).toDouble();
                      final color = ratio >= 1.0
                          ? AppTheme.expenseColor
                          : ratio >= 0.8
                              ? AppTheme.warningColor
                              : AppTheme.incomeColor;

                      return SizedBox(
                        width: 175,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(b.category.icon,
                                        size: 16, color: b.category.color),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        b.category.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 7,
                                    color: color,
                                  ),
                                ),
                                Text(
                                  hidden
                                      ? '•••• / ••••'
                                      : '${AppFormatters.compact(spent)} / ${AppFormatters.compact(b.monthlyLimit)} KGS',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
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
                const SizedBox(height: 18),
              ],

              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Последние операции',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => onSwitchTab(3),
                    child: const Text('Вся история'),
                  ),
                ],
              ),
              if (recent.isEmpty)
                EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Операций пока нет',
                  subtitle:
                      'Добавьте первый доход или расход, чтобы увидеть аналитику.',
                  actionLabel: 'Добавить операцию',
                  onAction: onOpenAdd,
                )
              else
                ...recent.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TransactionTile(
                      transaction: tx,
                      usdRate: finance.usdRate,
                      hidden: hidden,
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

class _MonthPill extends StatelessWidget {
  const _MonthPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
