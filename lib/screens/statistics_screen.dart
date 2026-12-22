import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, this.initialPeriod = 1});

  final int initialPeriod; // 0 = Daily, 1 = Monthly, 2 = Yearly

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late int _period;
  DateTime _anchor = DateTime.now();

  @override
  void initState() {
    super.initState();
    _period = widget.initialPeriod;
  }

  @override
  void didUpdateWidget(covariant StatisticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPeriod != widget.initialPeriod) {
      _period = widget.initialPeriod;
    }
  }

  void _shiftPeriod(int delta) {
    setState(() {
      if (_period == 0) {
        _anchor = _anchor.add(Duration(days: delta));
      } else if (_period == 1) {
        _anchor = DateTime(_anchor.year, _anchor.month + delta, 1);
      } else {
        _anchor = DateTime(_anchor.year + delta, 1, 1);
      }
    });
  }

  String _periodLabel() {
    if (_period == 0) return DateFormat('dd MMM yyyy').format(_anchor);
    if (_period == 1) return DateFormat('MMMM yyyy').format(_anchor);
    return '${_anchor.year}';
  }

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;

    return ValueListenableBuilder(
      valueListenable: StorageService.txnsBox.listenable(),
      builder: (context, Box box, _) {
        final all = box.values
            .map((e) =>
                Transaction.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList();

        final filtered = all.where((tx) {
          if (_period == 0) {
            return DateUtils.isSameDay(tx.date, _anchor);
          } else if (_period == 1) {
            return tx.date.year == _anchor.year &&
                tx.date.month == _anchor.month;
          } else {
            return tx.date.year == _anchor.year;
          }
        }).toList();

        double income = 0;
        double expense = 0;
        final Map<String, double> byCategory = {};

        for (final tx in filtered) {
          if (tx.isExpense) {
            expense += tx.amount;
            byCategory[tx.category] =
                (byCategory[tx.category] ?? 0) + tx.amount;
          } else {
            income += tx.amount;
          }
        }
        final balance = income - expense;

        final sortedCats = byCategory.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const Text(
                'Statistics',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),

              // Daily / Monthly / Yearly Segmented Control
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Daily')),
                  ButtonSegment(value: 1, label: Text('Monthly')),
                  ButtonSegment(value: 2, label: Text('Yearly')),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 14),

              // Period navigator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.outlined(
                    onPressed: () => _shiftPeriod(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.emerald,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      _periodLabel(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: () => _shiftPeriod(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Income & Expense summary cards
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.south_west_rounded,
                                    size: 16, color: AppTheme.emerald),
                                SizedBox(width: 6),
                                Text('Income',
                                    style: TextStyle(fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '+ $currency ${NumberFormat('#,##0.00').format(income)}',
                              style: const TextStyle(
                                color: AppTheme.emerald,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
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
                            const Row(
                              children: [
                                Icon(Icons.north_east_rounded,
                                    size: 16, color: AppTheme.expenseRose),
                                SizedBox(width: 6),
                                Text('Expense',
                                    style: TextStyle(fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '- $currency ${NumberFormat('#,##0.00').format(expense)}',
                              style: const TextStyle(
                                color: AppTheme.expenseRose,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Balance banner
              Container(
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
                    const Text(
                      'Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currency ${NumberFormat('#,##0.00').format(balance)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Chart card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Income & Expense Overview',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'No transactions in this period',
                              style: TextStyle(
                                  color: Theme.of(context).hintColor),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 180,
                          child: BarChart(
                            BarChartData(
                              borderData: FlBorderData(show: false),
                              gridData: const FlGridData(show: false),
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
                                    getTitlesWidget: (val, _) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          val == 0 ? 'Income' : 'Expense',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              barGroups: [
                                BarChartGroupData(
                                  x: 0,
                                  barRods: [
                                    BarChartRodData(
                                      toY: income,
                                      color: AppTheme.emerald,
                                      width: 36,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ],
                                ),
                                BarChartGroupData(
                                  x: 1,
                                  barRods: [
                                    BarChartRodData(
                                      toY: expense,
                                      color: AppTheme.expenseRose,
                                      width: 36,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // By category breakdown
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Expense by category',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (sortedCats.isEmpty)
                        Text(
                          'No expenses recorded in this period',
                          style: TextStyle(color: Theme.of(context).hintColor),
                        )
                      else
                        ...sortedCats.map((entry) {
                          final pct =
                              expense > 0 ? (entry.value / expense) : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(entry.key,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                      '$currency ${NumberFormat('#,##0.00').format(entry.value)} (${(pct * 100).toStringAsFixed(0)}%)',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 8,
                                    color: AppTheme.expenseRose,
                                    backgroundColor: AppTheme.expenseRose
                                        .withValues(alpha: 0.14),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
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
