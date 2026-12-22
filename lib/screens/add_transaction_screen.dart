import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.initialIsExpense = true,
    this.existingKey,
    this.existingTx,
  });

  final bool initialIsExpense;
  final dynamic existingKey;
  final Transaction? existingTx;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late bool _isExpense;
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  late String _selectedCategory;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTx;
    _isExpense = tx?.isExpense ?? widget.initialIsExpense;
    if (tx != null) {
      _amountCtrl.text = tx.amount % 1 == 0
          ? tx.amount.toInt().toString()
          : tx.amount.toStringAsFixed(2);
      _descCtrl.text = tx.title;
      _selectedCategory = tx.category;
      _selectedDate = tx.date;
      _selectedTime = TimeOfDay.fromDateTime(tx.date);
    } else {
      _selectedCategory = _isExpense ? 'Grocery' : 'Salary';
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  List<String> get _allCategories {
    final defaults = _isExpense
        ? StorageService.defaultExpenseCategories
        : StorageService.defaultIncomeCategories;
    final custom = _isExpense
        ? StorageService.customExpenseCategories
        : StorageService.customIncomeCategories;
    return [...custom, ...defaults];
  }

  void _switchType(bool expense) {
    if (_isExpense == expense) return;
    setState(() {
      _isExpense = expense;
      final cats = _allCategories;
      if (!cats.contains(_selectedCategory)) {
        _selectedCategory = cats.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _openCategorySheet() async {
    String query = '';
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final custom = _isExpense
                ? StorageService.customExpenseCategories
                : StorageService.customIncomeCategories;
            final defaults = _isExpense
                ? StorageService.defaultExpenseCategories
                : StorageService.defaultIncomeCategories;
            final filteredCustom = custom
                .where((c) => c.toLowerCase().contains(query.toLowerCase()))
                .toList();
            final filteredDefaults = defaults
                .where((c) => c.toLowerCase().contains(query.toLowerCase()))
                .toList();

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: (_isExpense
                                ? AppTheme.expenseRose
                                : AppTheme.emerald)
                            .withValues(alpha: 0.14),
                        child: Icon(
                          Icons.category_rounded,
                          color: _isExpense
                              ? AppTheme.expenseRose
                              : AppTheme.emerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Choose category',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _isExpense
                                  ? 'Expense categories'
                                  : 'Income categories',
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(ctx).hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search category...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setSheetState(() => query = v),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My categories',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final created = await _promptNewCategory(ctx);
                          if (created != null && created.isNotEmpty) {
                            StorageService.addCustomCategory(
                                created, _isExpense);
                            setState(() => _selectedCategory = created);
                            setSheetState(() {});
                          }
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New'),
                      ),
                    ],
                  ),
                  if (filteredCustom.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Tap "+ New" to add your own category',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(ctx).hintColor,
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: filteredCustom
                          .map((c) => ChoiceChip(
                                label: Text(c),
                                selected: _selectedCategory == c,
                                onSelected: (_) {
                                  setState(() => _selectedCategory = c);
                                  Navigator.pop(ctx);
                                },
                              ))
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'Standard categories',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: filteredDefaults
                            .map((c) => ChoiceChip(
                                  label: Text(c),
                                  selected: _selectedCategory == c,
                                  onSelected: (_) {
                                    setState(() => _selectedCategory = c);
                                    Navigator.pop(ctx);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<String?> _promptNewCategory(BuildContext ctx) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Tuition, Rent'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final combined = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final title = _descCtrl.text.trim().isEmpty
        ? _selectedCategory
        : _descCtrl.text.trim();

    final tx = Transaction(
      title: title,
      amount: amount,
      isExpense: _isExpense,
      date: combined,
      category: _selectedCategory,
    );

    if (widget.existingKey != null) {
      StorageService.txnsBox.put(widget.existingKey, tx.toMap());
    } else {
      StorageService.txnsBox.add(tx.toMap());
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _isExpense ? AppTheme.expenseRose : AppTheme.emerald;
    final currency = StorageService.currency;
    final quickCats = _allCategories.take(6).toList();
    if (!quickCats.contains(_selectedCategory)) {
      quickCats[quickCats.length - 1] = _selectedCategory;
    }
    final isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingTx != null
              ? 'Edit transaction'
              : (_isExpense ? 'Add expense' : 'Add income'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (widget.existingKey != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.expenseRose),
              onPressed: () {
                StorageService.txnsBox.delete(widget.existingKey);
                Navigator.pop(context, true);
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              border: Border(
                bottom: BorderSide(color: accent.withValues(alpha: 0.25)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Income / Expense segmented switch
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TypeTab(
                          label: 'Income',
                          icon: Icons.south_west_rounded,
                          selected: !_isExpense,
                          color: AppTheme.emerald,
                          onTap: () => _switchType(false),
                        ),
                      ),
                      Expanded(
                        child: _TypeTab(
                          label: 'Expense',
                          icon: Icons.north_east_rounded,
                          selected: _isExpense,
                          color: AppTheme.expenseRose,
                          onTap: () => _switchType(true),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Amount',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _amountCtrl,
                  autofocus: widget.existingTx == null,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                  decoration: InputDecoration(
                    prefixText: '$currency ',
                    prefixStyle: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                    hintText: '0',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: accent, width: 1.5),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: accent, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Category',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...quickCats.map((cat) {
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: accent.withValues(alpha: 0.18),
                        labelStyle: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? accent : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    }),
                    ActionChip(
                      avatar: const Icon(Icons.apps_rounded, size: 18),
                      label: const Text('More'),
                      onPressed: _openCategorySheet,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'e.g. Monthly groceries, client payment',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            prefixIcon: Icon(Icons.calendar_today_rounded),
                          ),
                          child: Text(
                            isToday
                                ? 'Today'
                                : DateFormat('dd MMM yyyy').format(_selectedDate),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            prefixIcon: Icon(Icons.access_time_rounded),
                          ),
                          child: Text(_selectedTime.format(context)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Save',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: selected ? color : Colors.grey),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
