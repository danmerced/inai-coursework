import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/deadline_model.dart';
import '../../../state/app_scope.dart';
import '../../widgets/state_views.dart';

class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({super.key});

  Future<void> _showAddDeadlineSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    int daysAhead = 3;
    DeadlinePriority priority = DeadlinePriority.medium;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Новый дедлайн',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Задача',
                  hintText: 'Например: Сдать отчёт по практике',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Предмет',
                  hintText: 'Например: Flutter & Mobile Dev',
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [1, 3, 5, 7].map((d) {
                  return ChoiceChip(
                    label: Text(d == 1 ? 'Завтра' : 'Через $d дн.'),
                    selected: daysAhead == d,
                    onSelected: (_) => setSheetState(() => daysAhead = d),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SegmentedButton<DeadlinePriority>(
                segments: DeadlinePriority.values
                    .map((p) => ButtonSegment(value: p, label: Text(p.label)))
                    .toList(),
                selected: {priority},
                onSelectionChanged: (v) =>
                    setSheetState(() => priority = v.first),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  AppScope.of(context).deadlines.addDeadline(
                        title: titleCtrl.text,
                        subject: subjectCtrl.text.trim().isEmpty
                            ? 'Учёба'
                            : subjectCtrl.text,
                        dueDate: DateTime.now().add(Duration(days: daysAhead)),
                        priority: priority,
                      );
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Добавить дедлайн'),
              ),
            ],
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    subjectCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context).deadlines;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final list = ctrl.allDeadlines;

        return Scaffold(
          appBar: AppBar(title: const Text('Дедлайны')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddDeadlineSheet(context),
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Добавить'),
          ),
          body: list.isEmpty
              ? const EmptyStateView(
                  icon: Icons.celebration_rounded,
                  title: 'Все дедлайны закрыты!',
                  subtitle: 'Отличная работа. Можно спокойно выпить кофе.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                  children: [
                    // Progress Header Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Прогресс семестра',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  '${ctrl.completedCount} из ${ctrl.totalCount}',
                                  style: TextStyle(
                                    color: cs.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: ctrl.progress,
                                minHeight: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...list.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            leading: Checkbox(
                              value: task.isCompleted,
                              onChanged: (_) => ctrl.toggleComplete(task.id),
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.isCompleted
                                    ? cs.onSurfaceVariant
                                    : cs.onSurface,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    task.subject,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: task.priority.color
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppFormatters.deadlineCountdown(
                                        task.dueDate,
                                      ),
                                      style: TextStyle(
                                        color: task.priority.color,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Удалить',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => ctrl.deleteDeadline(task.id),
                            ),
                          ),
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
