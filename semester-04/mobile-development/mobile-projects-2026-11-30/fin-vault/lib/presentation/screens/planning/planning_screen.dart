import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/finance_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/empty_state.dart';

class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddBudgetDialog() async {
    String selectedCat = FinanceCategory.expenseCategories.first.id;
    final limitCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Лимит по категории'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedCat,
                items: FinanceCategory.expenseCategories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setLocal(() => selectedCat = v);
                },
                decoration: const InputDecoration(labelText: 'Категория'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: limitCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Лимит в месяц (KGS)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(limitCtrl.text.trim()) ?? 0;
                if (val > 0) {
                  await AppScope.of(context)
                      .finance
                      .setBudget(selectedCat, val);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddGoalDialog() async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новая цель накопления'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Название цели'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Сумма цели (KGS)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final target = double.tryParse(targetCtrl.text.trim()) ?? 0;
              if (titleCtrl.text.trim().isNotEmpty && target > 0) {
                await AppScope.of(context).finance.addGoal(
                      title: titleCtrl.text,
                      targetAmount: target,
                      icon: Icons.savings_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  Future<void> _showContributeDialog(SavingsGoal goal) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Пополнить «${goal.title}»'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Сумма пополнения (KGS)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final amount = double.tryParse(ctrl.text.trim()) ?? 0;
              if (amount > 0) {
                await AppScope.of(context)
                    .finance
                    .contributeToGoal(goal.id, amount);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Пополнить'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddRecurringDialog() async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: '10');
    String catId = 'bills';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Регулярный платёж'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration:
                    const InputDecoration(labelText: 'Название (напр. Интернет)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Сумма (KGS)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dayCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'День месяца (1–28)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: catId,
                items: FinanceCategory.expenseCategories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setLocal(() => catId = v);
                },
                decoration: const InputDecoration(labelText: 'Категория'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final day = int.tryParse(dayCtrl.text.trim()) ?? 1;
                if (titleCtrl.text.trim().isNotEmpty && amount > 0) {
                  await AppScope.of(context).finance.addRecurring(
                        title: titleCtrl.text,
                        amount: amount,
                        categoryId: catId,
                        dayOfMonth: day,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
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
        final hidden = app.security.stealthMode;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Планирование'),
            bottom: TabBar(
              controller: _tabCtrl,
              tabs: const [
                Tab(text: 'Бюджеты'),
                Tab(text: 'Цели'),
                Tab(text: 'Подписки'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              if (_tabCtrl.index == 0) {
                _showAddBudgetDialog();
              } else if (_tabCtrl.index == 1) {
                _showAddGoalDialog();
              } else {
                _showAddRecurringDialog();
              }
            },
            child: const Icon(Icons.add_rounded),
          ),
          body: TabBarView(
            controller: _tabCtrl,
            children: [
              // TAB 1: Budgets
              finance.budgets.isEmpty
                  ? EmptyStateView(
                      icon: Icons.account_balance_outlined,
                      title: 'Бюджеты не заданы',
                      subtitle:
                          'Установите месячные лимиты, чтобы контролировать расходы.',
                      actionLabel: 'Добавить лимит',
                      onAction: _showAddBudgetDialog,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                      itemCount: finance.budgets.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final b = finance.budgets[index];
                        final spent =
                            finance.spentInCategoryThisMonth(b.categoryId);
                        final ratio =
                            (spent / b.monthlyLimit).clamp(0.0, 1.0).toDouble();
                        final isOver = spent > b.monthlyLimit;
                        final color = isOver
                            ? AppTheme.expenseColor
                            : ratio >= 0.8
                                ? AppTheme.warningColor
                                : AppTheme.incomeColor;

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(b.category.icon,
                                        color: b.category.color),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        b.category.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          size: 20),
                                      onPressed: () =>
                                          finance.removeBudget(b.categoryId),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 10,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Потрачено: ${AppFormatters.money(spent, hidden: hidden)}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                      ),
                                    ),
                                    Text(
                                      'Лимит: ${AppFormatters.money(b.monthlyLimit, hidden: hidden)}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

              // TAB 2: Savings Goals
              finance.goals.isEmpty
                  ? EmptyStateView(
                      icon: Icons.savings_outlined,
                      title: 'Целей пока нет',
                      subtitle:
                          'Создайте копилку на отпуск, гаджет или подушку безопасности.',
                      actionLabel: 'Создать цель',
                      onAction: _showAddGoalDialog,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                      itemCount: finance.goals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final g = finance.goals[index];
                        final pct = (g.progress * 100).round();

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Color(g.colorValue)
                                          .withValues(alpha: 0.16),
                                      child: Icon(
                                        Icons.savings_rounded,
                                        color: Color(g.colorValue),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            g.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            '${AppFormatters.money(g.currentAmount, hidden: hidden)} из ${AppFormatters.money(g.targetAmount, hidden: hidden)}',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '$pct%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: g.progress,
                                    minHeight: 9,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () => finance.deleteGoal(g.id),
                                      child: const Text('Удалить'),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton.tonal(
                                      onPressed: () => _showContributeDialog(g),
                                      child: const Text('Пополнить'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

              // TAB 3: Recurring Payments
              finance.recurringPayments.isEmpty
                  ? EmptyStateView(
                      icon: Icons.autorenew_rounded,
                      title: 'Нет регулярных платежей',
                      subtitle:
                          'Добавьте аренду, связь или подписки для оплаты в 1 тап.',
                      actionLabel: 'Добавить платёж',
                      onAction: _showAddRecurringDialog,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                      itemCount: finance.recurringPayments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = finance.recurringPayments[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  r.category.color.withValues(alpha: 0.14),
                              child: Icon(r.category.icon,
                                  color: r.category.color),
                            ),
                            title: Text(
                              r.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${r.dayOfMonth}-го числа · ${AppFormatters.money(r.amount, hidden: hidden)}',
                            ),
                            trailing: r.isPaidThisMonth
                                ? Chip(
                                    avatar: const Icon(
                                      Icons.check_circle_rounded,
                                      size: 16,
                                      color: AppTheme.incomeColor,
                                    ),
                                    label: const Text('Оплачено'),
                                    visualDensity: VisualDensity.compact,
                                  )
                                : FilledButton.tonal(
                                    onPressed: () async {
                                      await finance.payRecurring(r.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text('Оплачено: ${r.title}'),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text('Оплатить'),
                                  ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        );
      },
    );
  }
}
