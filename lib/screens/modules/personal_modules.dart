import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/app_models.dart';
import '../../models/transaction.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';

// 1. DEBT & OWED SCREEN
class DebtScreen extends StatelessWidget {
  const DebtScreen({super.key});

  Future<void> _showAddDebt(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    bool isPayable = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Debt / Owed Record',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('I Owe (Payable)')),
                  ButtonSegment(
                      value: false, label: Text('Owed to Me (Receivable)')),
                ],
                selected: {isPayable},
                onSelectionChanged: (s) => setS(() => isPayable = s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Person Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount (${StorageService.currency})',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone (optional)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final amt = double.tryParse(amountCtrl.text.trim());
                    if (nameCtrl.text.trim().isEmpty ||
                        amt == null ||
                        amt <= 0) {
                      return;
                    }
                    final id = DateTime.now().millisecondsSinceEpoch.toString();
                    StorageService.debtsBox.put(
                      id,
                      DebtEntry(
                        id: id,
                        personName: nameCtrl.text.trim(),
                        amount: amt,
                        isPayable: isPayable,
                        phone: phoneCtrl.text.trim(),
                        note: noteCtrl.text.trim(),
                        createdAt: DateTime.now(),
                      ).toMap(),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Record'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;
    return Scaffold(
      appBar: AppBar(title: const Text('Debt & Owed')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebt(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.debtsBox.listenable(),
        builder: (context, Box box, _) {
          final items = box.toMap().entries.map((e) {
            return MapEntry(
              e.key,
              DebtEntry.fromMap(Map<String, dynamic>.from(e.value as Map)),
            );
          }).toList()
            ..sort((a, b) => b.value.createdAt.compareTo(a.value.createdAt));

          double payable = 0;
          double receivable = 0;
          for (final e in items) {
            if (e.value.isSettled) continue;
            if (e.value.isPayable) {
              payable += e.value.amount;
            } else {
              receivable += e.value.amount;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Payable (I Owe)',
                                style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(
                              '$currency ${NumberFormat('#,##0.00').format(payable)}',
                              style: const TextStyle(
                                color: AppTheme.expenseRose,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Receivable (Owed)',
                                style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(
                              '$currency ${NumberFormat('#,##0.00').format(receivable)}',
                              style: const TextStyle(
                                color: AppTheme.emerald,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(child: Text('No debt or owed records yet')),
                )
              else
                ...items.map((entry) {
                  final d = entry.value;
                  final color =
                      d.isPayable ? AppTheme.expenseRose : AppTheme.emerald;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.14),
                        child: Icon(
                          d.isPayable
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          color: color,
                        ),
                      ),
                      title: Text(
                        d.personName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration:
                              d.isSettled ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        '${d.isPayable ? "Payable" : "Receivable"}${d.note.isNotEmpty ? " · ${d.note}" : ""}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$currency ${NumberFormat('#,##0').format(d.amount)}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: color),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'toggle') {
                                box.put(
                                  entry.key,
                                  DebtEntry(
                                    id: d.id,
                                    personName: d.personName,
                                    amount: d.amount,
                                    isPayable: d.isPayable,
                                    createdAt: d.createdAt,
                                    phone: d.phone,
                                    note: d.note,
                                    isSettled: !d.isSettled,
                                  ).toMap(),
                                );
                              } else if (v == 'delete') {
                                box.delete(entry.key);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'toggle',
                                child: Text(d.isSettled
                                    ? 'Mark Active'
                                    : 'Mark Settled'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

// 2. SAVINGS GOALS SCREEN
class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  Future<void> _addGoal(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final savedCtrl = TextEditingController(text: '0');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Savings Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration:
                  const InputDecoration(labelText: 'Goal (e.g. Emergency Fund)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: 'Target (${StorageService.currency})'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: savedCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: 'Initial Saved (${StorageService.currency})'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final target = double.tryParse(targetCtrl.text.trim()) ?? 0;
              final saved = double.tryParse(savedCtrl.text.trim()) ?? 0;
              if (titleCtrl.text.trim().isEmpty || target <= 0) return;
              final id = DateTime.now().millisecondsSinceEpoch.toString();
              StorageService.savingsBox.put(
                id,
                SavingsGoal(
                  id: id,
                  title: titleCtrl.text.trim(),
                  targetAmount: target,
                  savedAmount: saved,
                  createdAt: DateTime.now(),
                ).toMap(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _deposit(BuildContext context, dynamic key, SavingsGoal g) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add to ${g.title}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration:
              InputDecoration(labelText: 'Amount (${StorageService.currency})'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final add = double.tryParse(ctrl.text.trim()) ?? 0;
              if (add <= 0) return;
              StorageService.savingsBox.put(
                key,
                SavingsGoal(
                  id: g.id,
                  title: g.title,
                  targetAmount: g.targetAmount,
                  savedAmount: g.savedAmount + add,
                  createdAt: g.createdAt,
                ).toMap(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;
    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addGoal(context),
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.savingsBox.listenable(),
        builder: (context, Box box, _) {
          final entries = box.toMap().entries.map((e) {
            return MapEntry(
              e.key,
              SavingsGoal.fromMap(Map<String, dynamic>.from(e.value as Map)),
            );
          }).toList();

          if (entries.isEmpty) {
            return const Center(
                child: Text('No savings goals yet. Tap + New Goal!'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (_, i) {
              final key = entries[i].key;
              final g = entries[i].value;
              final pct =
                  (g.savedAmount / g.targetAmount).clamp(0.0, 1.0).toDouble();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              g.title,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => box.delete(key),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$currency ${NumberFormat('#,##0').format(g.savedAmount)} / $currency ${NumberFormat('#,##0').format(g.targetAmount)} (${(pct * 100).toStringAsFixed(0)}%)',
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 10,
                          color: AppTheme.emerald,
                          backgroundColor:
                              AppTheme.emerald.withValues(alpha: 0.15),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonalIcon(
                          onPressed: () => _deposit(context, key, g),
                          icon: const Icon(Icons.savings_rounded, size: 18),
                          label: const Text('Add Money'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 3. MONTHLY BUDGET SCREEN
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  Future<void> _addBudget(BuildContext context) async {
    String selectedCat = StorageService.defaultExpenseCategories.first;
    final limitCtrl = TextEditingController();
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Set Monthly Budget'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedCat,
                items: [
                  ...StorageService.customExpenseCategories,
                  ...StorageService.defaultExpenseCategories,
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setS(() => selectedCat = v);
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: limitCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText: 'Monthly Limit (${StorageService.currency})'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final lim = double.tryParse(limitCtrl.text.trim()) ?? 0;
                if (lim <= 0) return;
                final id = '$monthKey-$selectedCat';
                StorageService.budgetsBox.put(
                  id,
                  BudgetItem(
                    id: id,
                    category: selectedCat,
                    limitAmount: lim,
                    monthKey: monthKey,
                  ).toMap(),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final currency = StorageService.currency;

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addBudget(context),
        icon: const Icon(Icons.add),
        label: const Text('Set Budget'),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.budgetsBox.listenable(),
        builder: (context, Box bBox, _) {
          final budgets = bBox.toMap().entries
              .map((e) => MapEntry(
                    e.key,
                    BudgetItem.fromMap(
                        Map<String, dynamic>.from(e.value as Map)),
                  ))
              .where((e) => e.value.monthKey == monthKey)
              .toList();

          final txns = StorageService.getAllTransactions().where((t) =>
              t.isExpense &&
              t.date.year == now.year &&
              t.date.month == now.month);

          if (budgets.isEmpty) {
            return const Center(
                child: Text('No budgets set for this month yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: budgets.length,
            itemBuilder: (_, i) {
              final key = budgets[i].key;
              final b = budgets[i].value;
              final spent = txns
                  .where((t) => t.category == b.category)
                  .fold<double>(0, (s, t) => s + t.amount);
              final pct = (spent / b.limitAmount).clamp(0.0, 1.0).toDouble();
              final over = spent > b.limitAmount;
              final color = over ? AppTheme.expenseRose : AppTheme.emerald;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(b.category,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => bBox.delete(key),
                          ),
                        ],
                      ),
                      Text(
                        'Spent $currency ${NumberFormat('#,##0').format(spent)} of $currency ${NumberFormat('#,##0').format(b.limitAmount)}',
                        style: TextStyle(color: color),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 10,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 4. NOTES & TASKS SCREEN
class NotesTasksScreen extends StatelessWidget {
  const NotesTasksScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notes & Tasks'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Notes'),
              Tab(text: 'Tasks'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_NotesTab(), _TasksTab()],
        ),
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final titleCtrl = TextEditingController();
          final bodyCtrl = TextEditingController();
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('New Note'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Details'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final id = DateTime.now().millisecondsSinceEpoch.toString();
                    StorageService.notesBox.put(
                      id,
                      NoteItem(
                        id: id,
                        title: titleCtrl.text.trim(),
                        body: bodyCtrl.text.trim(),
                        createdAt: DateTime.now(),
                      ).toMap(),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.notesBox.listenable(),
        builder: (context, Box box, _) {
          final items = box.toMap().entries.map((e) {
            return MapEntry(
              e.key,
              NoteItem.fromMap(Map<String, dynamic>.from(e.value as Map)),
            );
          }).toList()
            ..sort((a, b) => b.value.createdAt.compareTo(a.value.createdAt));

          if (items.isEmpty) {
            return const Center(child: Text('No notes yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final n = items[i].value;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(n.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(n.body.isEmpty
                      ? DateFormat('dd MMM yyyy').format(n.createdAt)
                      : n.body),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => box.delete(items[i].key),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  const _TasksTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ctrl = TextEditingController();
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('New Task'),
              content: TextField(
                controller: ctrl,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'e.g. Pay rent'),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    if (ctrl.text.trim().isEmpty) return;
                    final id = DateTime.now().millisecondsSinceEpoch.toString();
                    StorageService.tasksBox.put(
                      id,
                      TaskItem(
                        id: id,
                        title: ctrl.text.trim(),
                        isDone: false,
                        createdAt: DateTime.now(),
                      ).toMap(),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.tasksBox.listenable(),
        builder: (context, Box box, _) {
          final items = box.toMap().entries.map((e) {
            return MapEntry(
              e.key,
              TaskItem.fromMap(Map<String, dynamic>.from(e.value as Map)),
            );
          }).toList()
            ..sort((a, b) => b.value.createdAt.compareTo(a.value.createdAt));

          if (items.isEmpty) {
            return const Center(child: Text('No tasks yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final t = items[i].value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: t.isDone,
                  title: Text(
                    t.title,
                    style: TextStyle(
                      decoration:
                          t.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  onChanged: (v) {
                    box.put(
                      items[i].key,
                      TaskItem(
                        id: t.id,
                        title: t.title,
                        isDone: v ?? false,
                        createdAt: t.createdAt,
                      ).toMap(),
                    );
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => box.delete(items[i].key),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
