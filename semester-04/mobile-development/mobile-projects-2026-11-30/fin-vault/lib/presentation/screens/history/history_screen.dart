import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/finance_models.dart';
import '../../../state/app_scope.dart';
import '../../../state/finance_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportCsv() async {
    final app = AppScope.of(context);
    final allowed = await app.security.confirmSensitiveAction(
      'Подтвердите экспорт операций в CSV',
    );
    if (!allowed && app.security.sensitiveBiometricEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Экспорт отменён (требуется проверка)')),
        );
      }
      return;
    }

    try {
      await app.finance.exportTransactionsCsv(filteredOnly: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка экспорта: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(FinanceTransaction tx) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить операцию?'),
        content: Text(
          '${tx.category.name} · ${AppFormatters.money(tx.amount)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await AppScope.of(context).finance.deleteTransaction(tx.id);
    }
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
        final items = finance.filteredTransactions;

        return Scaffold(
          appBar: AppBar(
            title: Text('История (${items.length})'),
            actions: [
              IconButton(
                tooltip: 'Экспорт в CSV',
                icon: const Icon(Icons.file_download_outlined),
                onPressed: items.isEmpty ? null : _exportCsv,
              ),
              IconButton(
                tooltip: 'Сбросить фильтры',
                icon: const Icon(Icons.filter_alt_off_outlined),
                onPressed: () {
                  _searchCtrl.clear();
                  finance.resetFilters();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: SearchBar(
                  controller: _searchCtrl,
                  hintText: 'Поиск по комментарию или категории...',
                  leading: const Icon(Icons.search_rounded),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(
                    cs.surfaceContainerHigh,
                  ),
                  onChanged: finance.setSearchQuery,
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Доходы'),
                      selected: finance.filterType == TransactionType.income,
                      onSelected: (s) => finance.setFilterType(
                        s ? TransactionType.income : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Расходы'),
                      selected: finance.filterType == TransactionType.expense,
                      onSelected: (s) => finance.setFilterType(
                        s ? TransactionType.expense : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ...DateFilterPeriod.values.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(p.label),
                          selected: finance.datePeriod == p,
                          onSelected: (_) => finance.setDatePeriod(p),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'Ничего не найдено',
                        subtitle:
                            'Попробуйте изменить запрос или сбросить активные фильтры.',
                        actionLabel: 'Сбросить',
                        onAction: () {
                          _searchCtrl.clear();
                          finance.resetFilters();
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final tx = items[index];
                          return TransactionTile(
                            transaction: tx,
                            usdRate: finance.usdRate,
                            hidden: hidden,
                            onTap: () => _confirmDelete(tx),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
