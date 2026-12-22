import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';

// 1. CASH OUT CHARGE CALCULATOR (bKash, Nagad, Rocket, Upay)
class CashOutChargeScreen extends StatefulWidget {
  const CashOutChargeScreen({super.key});

  @override
  State<CashOutChargeScreen> createState() => _CashOutChargeScreenState();
}

class _CashOutChargeScreenState extends State<CashOutChargeScreen> {
  final _amountCtrl = TextEditingController();
  String _provider = 'bKash (1.85%)';

  static const Map<String, double> _rates = {
    'bKash (1.85%)': 18.5,
    'bKash Priyo (1.49%)': 14.9,
    'Nagad App (1.25%)': 12.5,
    'Rocket (1.67%)': 16.7,
    'Upay (1.40%)': 14.0,
  };

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final ratePer1000 = _rates[_provider] ?? 18.5;
    final charge = (amount / 1000) * ratePer1000;
    final totalNeeded = amount + charge;
    final currency = StorageService.currency;

    return Scaffold(
      appBar: AppBar(title: const Text('Cash Out Charge')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _rates.keys.map((p) {
              return ChoiceChip(
                label: Text(p),
                selected: _provider == p,
                onSelected: (_) => setState(() => _provider = p),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Cash Out Amount ($currency)',
              prefixIcon: const Icon(Icons.payments_outlined),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _RowStat(
                    label: 'Cash Out Amount',
                    value: '$currency ${NumberFormat('#,##0.00').format(amount)}',
                  ),
                  const Divider(),
                  _RowStat(
                    label: 'Charge (৳$ratePer1000 / 1,000)',
                    value: '$currency ${NumberFormat('#,##0.00').format(charge)}',
                    color: AppTheme.expenseRose,
                  ),
                  const Divider(),
                  _RowStat(
                    label: 'Total Balance Required',
                    value:
                        '$currency ${NumberFormat('#,##0.00').format(totalNeeded)}',
                    color: AppTheme.emerald,
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. MONEY NOTE COUNTER
class MoneyCounterScreen extends StatefulWidget {
  const MoneyCounterScreen({super.key});

  @override
  State<MoneyCounterScreen> createState() => _MoneyCounterScreenState();
}

class _MoneyCounterScreenState extends State<MoneyCounterScreen> {
  static const List<int> _notes = [1000, 500, 200, 100, 50, 20, 10, 5, 2, 1];
  final Map<int, int> _counts = {for (final n in _notes) n: 0};

  int get _total =>
      _notes.fold<int>(0, (sum, n) => sum + (n * (_counts[n] ?? 0)));

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Counter'),
        actions: [
          TextButton(
            onPressed: () =>
                setState(() => _counts.updateAll((_, __) => 0)),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.emerald, AppTheme.tealAccent],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Cash',
                    style: TextStyle(color: Colors.white70)),
                Text(
                  '$currency ${NumberFormat('#,##0').format(_total)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _notes.length,
              itemBuilder: (_, i) {
                final note = _notes[i];
                final count = _counts[note] ?? 0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('$currency $note × $count',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '= $currency ${NumberFormat('#,##0').format(note * count)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: count > 0
                              ? () => setState(() => _counts[note] = count - 1)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppTheme.emerald),
                          onPressed: () =>
                              setState(() => _counts[note] = count + 1),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 3. SALARY CALCULATOR
class SalaryCalculatorScreen extends StatefulWidget {
  const SalaryCalculatorScreen({super.key});

  @override
  State<SalaryCalculatorScreen> createState() => _SalaryCalculatorScreenState();
}

class _SalaryCalculatorScreenState extends State<SalaryCalculatorScreen> {
  final _monthlyCtrl = TextEditingController();

  @override
  void dispose() {
    _monthlyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monthly = double.tryParse(_monthlyCtrl.text.trim()) ?? 0;
    final yearly = monthly * 12;
    final weekly = yearly / 52;
    final daily = monthly / 30;
    final hourly = daily / 8;
    final currency = StorageService.currency;

    return Scaffold(
      appBar: AppBar(title: const Text('Salary Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _monthlyCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Monthly Salary ($currency)',
              prefixIcon: const Icon(Icons.work_outline),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _RowStat(
                    label: 'Hourly (8h/day)',
                    value: '$currency ${NumberFormat('#,##0.00').format(hourly)}',
                  ),
                  const Divider(),
                  _RowStat(
                    label: 'Daily (30d/mo)',
                    value: '$currency ${NumberFormat('#,##0.00').format(daily)}',
                  ),
                  const Divider(),
                  _RowStat(
                    label: 'Weekly',
                    value: '$currency ${NumberFormat('#,##0.00').format(weekly)}',
                  ),
                  const Divider(),
                  _RowStat(
                    label: 'Yearly',
                    value: '$currency ${NumberFormat('#,##0.00').format(yearly)}',
                    color: AppTheme.emerald,
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. AGE CALCULATOR
class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime _dob = DateTime(2000, 1, 1);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    int years = now.year - _dob.year;
    int months = now.month - _dob.month;
    int days = now.day - _dob.day;

    if (days < 0) {
      months -= 1;
      days += DateUtils.getDaysInMonth(now.year, now.month - 1);
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    var nextBday = DateTime(now.year, _dob.month, _dob.day);
    if (!nextBday.isAfter(now)) {
      nextBday = DateTime(now.year + 1, _dob.month, _dob.day);
    }
    final daysUntilBday = nextBday.difference(now).inDays;

    return Scaffold(
      appBar: AppBar(title: const Text('Age Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.cake_rounded, color: AppTheme.emerald),
                title: const Text('Date of Birth'),
                subtitle: Text(DateFormat('dd MMM yyyy').format(_dob)),
                trailing: const Text('Change'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dob,
                    firstDate: DateTime(1920),
                    lastDate: now,
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      '$years Years, $months Months, $days Days',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.emerald,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Next birthday in $daysUntilBday days'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowStat extends StatelessWidget {
  const _RowStat({
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              fontSize: bold ? 17 : 15,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
