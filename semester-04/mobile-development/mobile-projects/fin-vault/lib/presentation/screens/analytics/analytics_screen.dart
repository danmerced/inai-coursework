import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/finance_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/empty_state.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.finance, app.security]),
      builder: (context, _) {
        final finance = app.finance;
        final hidden = app.security.stealthMode;
        final byCategory = finance.expensesByCategory(days: _days);
        final totalExp = byCategory.values.fold(0.0, (a, b) => a + b);

        final cutoff = DateTime.now().subtract(Duration(days: _days));
        final totalInc = finance.allTransactions
            .where((t) => t.isIncome && t.date.isAfter(cutoff))
            .fold(0.0, (a, b) => a + b.amount);

        final sortedEntries = byCategory.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Аналитика'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              // Period selector
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 7, label: Text('7 дней')),
                  ButtonSegment(value: 30, label: Text('30 дней')),
                  ButtonSegment(value: 90, label: Text('90 дней')),
                ],
                selected: {_days},
                onSelectionChanged: (v) => setState(() => _days = v.first),
              ),
              const SizedBox(height: 14),

              // Income vs Expense Bar Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Доходы и расходы за $_days дн.',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 170,
                        child: BarChart(
                          BarChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, _) => Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      v.toInt() == 0 ? 'Доходы' : 'Расходы',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            barGroups: [
                              BarChartGroupData(
                                x: 0,
                                barRods: [
                                  BarChartRodData(
                                    toY: totalInc,
                                    width: 44,
                                    color: AppTheme.incomeColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ],
                              ),
                              BarChartGroupData(
                                x: 1,
                                barRods: [
                                  BarChartRodData(
                                    toY: totalExp,
                                    width: 44,
                                    color: AppTheme.expenseColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            AppFormatters.money(totalInc, hidden: hidden),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.incomeColor,
                            ),
                          ),
                          Text(
                            AppFormatters.money(totalExp, hidden: hidden),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.expenseColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Expenses Breakdown Pie Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Структура расходов',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (sortedEntries.isEmpty)
                        const EmptyStateView(
                          icon: Icons.pie_chart_outline_rounded,
                          title: 'Нет расходов за период',
                          subtitle:
                              'Добавьте траты, чтобы увидеть распределение по категориям.',
                        )
                      else ...[
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 48,
                              sections: sortedEntries.map((entry) {
                                final cat = FinanceCategory.byId(entry.key);
                                final pct = totalExp > 0
                                    ? (entry.value / totalExp) * 100
                                    : 0.0;
                                return PieChartSectionData(
                                  value: entry.value,
                                  color: cat.color,
                                  radius: 44,
                                  title: pct >= 8
                                      ? '${pct.toStringAsFixed(0)}%'
                                      : '',
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...sortedEntries.map((entry) {
                          final cat = FinanceCategory.byId(entry.key);
                          final pct = totalExp > 0
                              ? (entry.value / totalExp) * 100
                              : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: cat.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(cat.icon,
                                      size: 18, color: cat.color),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${pct.toStringAsFixed(1)}% от расходов',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.money(
                                    entry.value,
                                    hidden: hidden,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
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
