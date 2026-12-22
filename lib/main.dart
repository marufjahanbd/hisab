import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/transaction.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('txns');
  await Hive.openBox('settings');
  runApp(const HisabApp());
}

class HisabApp extends StatelessWidget {
  const HisabApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hisab',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box('txns');
  final settingsBox = Hive.box('settings');

  String get currency => settingsBox.get('currency', defaultValue: 'Tk.');

  String? selectedMonth;

  List<Transaction> get allTxns => box.values
      .map((t) => Transaction.fromMap(Map<String, dynamic>.from(t)))
      .toList();

  List<String> get months {
    final set = <String>{};
    for (final tx in allTxns) {
      set.add('${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}');
    }
    final now = DateTime.now();
    set.add('${now.year}-${now.month.toString().padLeft(2, '0')}');
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  List<Transaction> get filtered {
    final m = selectedMonth ?? months.first;
    return allTxns.where((tx) {
      final key = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}';
      return key == m;
    }).toList();
  }

  double get balance {
    double b = 0;
    for (final tx in filtered) {
      b += tx.isExpense ? -tx.amount : tx.amount;
    }
    return b;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hisab - Expense Tracker'),
        actions: [
          PopupMenuButton<String>(
            initialValue: currency,
            onSelected: (val) =>
                setState(() => settingsBox.put('currency', val)),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Tk.', child: Text('Taka (Tk.)')),
              PopupMenuItem(value: '\$', child: Text('Dollar (\$)')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  currency,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (_, Box b, __) {
          final items = filtered.reversed.toList();
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: DropdownButton<String>(
                  value: selectedMonth ?? months.first,
                  items: months
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedMonth = v),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.teal.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Balance', style: TextStyle(fontSize: 18)),
                    Text('$currency ${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('No transactions yet'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final tx = items[i];
                          return ListTile(
                            leading: Icon(
                                tx.isExpense
                                    ? Icons.remove_circle
                                    : Icons.add_circle,
                                color:
                                    tx.isExpense ? Colors.red : Colors.green),
                            title: Text(tx.title),
                            subtitle: Text(
                                '${tx.category} - ${tx.date.toLocal().toString().split(' ')[0]}'),
                            trailing: Text(
                                '$currency ${tx.amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: tx.isExpense
                                        ? Colors.red
                                        : Colors.green)),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTransaction(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  double _parseAmount(String raw) {
    final buf = StringBuffer();
    for (final code in raw.trim().replaceAll(',', '').runes) {
      if (code >= 0x09E6 && code <= 0x09EF) {
        buf.writeCharCode(0x30 + (code - 0x09E6));
      } else {
        buf.writeCharCode(code);
      }
    }
    return double.tryParse(buf.toString()) ?? 0;
  }

  void _addTransaction(BuildContext context) {
    final titleC = TextEditingController();
    final amountC = TextEditingController();
    String category = 'Food';
    bool isExpense = true;
    DateTime selectedDate = DateTime.now();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Add Transaction'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: titleC,
                  decoration: const InputDecoration(labelText: 'Title')),
              TextField(
                  controller: amountC,
                  decoration: const InputDecoration(labelText: 'Amount'),
                  keyboardType: TextInputType.number),
              DropdownButton<String>(
                value: category,
                items: [
                  'Food',
                  'Rent',
                  'Transport',
                  'Shopping',
                  'Salary',
                  'Other'
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setSt(() => category = v!),
              ),
              SwitchListTile(
                title: const Text('Expense'),
                value: isExpense,
                onChanged: (v) => setSt(() => isExpense = v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(
                    'Date: ${selectedDate.toLocal().toString().split(' ')[0]}'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setSt(() => selectedDate = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final amt = _parseAmount(amountC.text);
                if (titleC.text.trim().isEmpty || amt <= 0) return;
                box.add(Transaction(
                  title: titleC.text.trim(),
                  amount: amt,
                  isExpense: isExpense,
                  date: selectedDate,
                  category: category,
                ).toMap());
                setState(() {
                  selectedMonth =
                      '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}';
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
