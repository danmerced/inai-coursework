import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/finance_models.dart';
import '../../../state/app_scope.dart';

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key, this.initialType});

  final TransactionType? initialType;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late TransactionType _type;
  late String _categoryId;
  final _amountCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? TransactionType.expense;
    _categoryId = _categoriesForType(_type).first.id;
  }

  List<FinanceCategory> _categoriesForType(TransactionType t) =>
      t == TransactionType.income
          ? FinanceCategory.incomeCategories
          : FinanceCategory.expenseCategories;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    final amount =
        double.tryParse(_amountCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректную сумму больше 0')),
      );
      return;
    }

    await AppScope.of(context).finance.addTransaction(
          type: _type,
          amount: amount,
          categoryId: _categoryId,
          comment: _commentCtrl.text,
          date: _selectedDate,
        );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final finance = AppScope.of(context).finance;
    final cs = Theme.of(context).colorScheme;
    final categories = _categoriesForType(_type);
    final entered =
        double.tryParse(_amountCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    final usdPreview = finance.toUsd(entered);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Новая операция',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Расход'),
                  icon: Icon(Icons.arrow_upward_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Доход'),
                  icon: Icon(Icons.arrow_downward_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (v) {
                setState(() {
                  _type = v.first;
                  _categoryId = _categoriesForType(_type).first.id;
                });
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountCtrl,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Сумма (KGS)',
                prefixIcon: const Icon(Icons.payments_outlined),
                suffixText: '≈ ${usdPreview.toStringAsFixed(2)} USD',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: InputDecoration(
                      labelText: 'Комментарий',
                      hintText: _type == TransactionType.income
                          ? 'Источник дохода'
                          : 'На что потратили?',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _pickDate,
                  tooltip: AppFormatters.shortDate(_selectedDate),
                  icon: const Icon(Icons.calendar_today_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Категория',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((cat) {
                final selected = _categoryId == cat.id;
                return ChoiceChip(
                  avatar: Icon(
                    cat.icon,
                    size: 17,
                    color: selected ? cs.onSecondaryContainer : cat.color,
                  ),
                  label: Text(cat.name),
                  selected: selected,
                  onSelected: (_) => setState(() => _categoryId = cat.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _type == TransactionType.income
                    ? AppTheme.incomeColor
                    : cs.primary,
              ),
              onPressed: _save,
              child: const Text('Сохранить операцию'),
            ),
          ],
        ),
      ),
    );
  }
}
