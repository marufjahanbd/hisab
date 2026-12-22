import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/app_models.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenStats,
    required this.onOpenModule,
  });

  final void Function(int periodIndex) onOpenStats;
  final void Function(String moduleId) onOpenModule;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageCtrl = PageController();
  int _carouselIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _fmt(double v) {
    final f = NumberFormat('#,##0.00');
    return f.format(v);
  }

  void _openAdd(bool isExpense) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(initialIsExpense: isExpense),
      ),
    );
  }

  void _openSearch(List<MapEntry<dynamic, Transaction>> entries) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String q = '';
        return StatefulBuilder(
          builder: (ctx, setS) {
            final matches = entries.where((e) {
              final tx = e.value;
              return tx.title.toLowerCase().contains(q.toLowerCase()) ||
                  tx.category.toLowerCase().contains(q.toLowerCase());
            }).toList();
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Search transactions or categories...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setS(() => q = v),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: matches.isEmpty
                        ? const Center(child: Text('No matching transactions'))
                        : ListView.builder(
                            itemCount: matches.length,
                            itemBuilder: (_, i) {
                              final entry = matches[i];
                              return _TransactionTile(
                                tx: entry.value,
                                currency: StorageService.currency,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddTransactionScreen(
                                        existingKey: entry.key,
                                        existingTx: entry.value,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.txnsBox.listenable(),
      builder: (context, Box txBox, _) {
        return ValueListenableBuilder(
          valueListenable: StorageService.debtsBox.listenable(),
          builder: (context, Box debtBox, _) {
            return ValueListenableBuilder(
              valueListenable: StorageService.savingsBox.listenable(),
              builder: (context, Box savingsBox, _) {
                return ValueListenableBuilder(
                  valueListenable: StorageService.settingsBox.listenable(),
                  builder: (context, Box settingsBox, _) {
                    final currency = StorageService.currency;
                    final userName = StorageService.userName;
                    final now = DateTime.now();

                    final allEntries = txBox.toMap().entries.map((e) {
                      return MapEntry(
                        e.key,
                        Transaction.fromMap(
                            Map<String, dynamic>.from(e.value as Map)),
                      );
                    }).toList()
                      ..sort((a, b) => b.value.date.compareTo(a.value.date));

                    final monthEntries = allEntries.where((e) =>
                        e.value.date.year == now.year &&
                        e.value.date.month == now.month).toList();

                    double monthIncome = 0;
                    double monthExpense = 0;
                    for (final e in monthEntries) {
                      if (e.value.isExpense) {
                        monthExpense += e.value.amount;
                      } else {
                        monthIncome += e.value.amount;
                      }
                    }
                    final monthBalance = monthIncome - monthExpense;

                    final yearEntries = allEntries
                        .where((e) => e.value.date.year == now.year)
                        .toList();
                    double yearBalance = 0;
                    for (final e in yearEntries) {
                      yearBalance +=
                          e.value.isExpense ? -e.value.amount : e.value.amount;
                    }

                    final debts = debtBox.values
                        .map((d) => DebtEntry.fromMap(
                            Map<String, dynamic>.from(d as Map)))
                        .where((d) => !d.isSettled)
                        .toList();
                    double payable = 0;
                    double receivable = 0;
                    for (final d in debts) {
                      if (d.isPayable) {
                        payable += d.amount;
                      } else {
                        receivable += d.amount;
                      }
                    }
                    final netDebt = receivable - payable;

                    final totalSavings = savingsBox.values
                        .map((s) => SavingsGoal.fromMap(
                            Map<String, dynamic>.from(s as Map)))
                        .fold<double>(0, (sum, s) => sum + s.savedAmount);

                    final daysInMonth =
                        DateUtils.getDaysInMonth(now.year, now.month);
                    final daysLeft = daysInMonth - now.day;

                    return SafeArea(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        children: [
                          // Top Header
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _greeting(),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),
                                    Text(
                                      userName,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.outlined(
                                onPressed: () => _openSearch(allEntries),
                                icon: const Icon(Icons.search_rounded),
                              ),
                              const SizedBox(width: 8),
                              IconButton.outlined(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        monthEntries.isEmpty
                                            ? 'No transactions recorded this month yet.'
                                            : '${monthEntries.length} transactions this month.',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.notifications_none_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Swipeable 3-Card Hero Carousel
                          SizedBox(
                            height: 196,
                            child: PageView(
                              controller: _pageCtrl,
                              onPageChanged: (i) =>
                                  setState(() => _carouselIndex = i),
                              children: [
                                _HeroCard(
                                  gradient: const [
                                    Color(0xFF059669),
                                    Color(0xFF0D9488),
                                  ],
                                  icon: Icons.calendar_month_rounded,
                                  title:
                                      "This month's balance · ${DateFormat('MMMM').format(now)}",
                                  mainValue: '$currency ${_fmt(monthBalance)}',
                                  subLeft: monthEntries.isEmpty
                                      ? 'Nothing recorded yet'
                                      : '${monthEntries.length} entries recorded',
                                  subRight: '$daysLeft days left',
                                  footerLeftLabel: 'Income',
                                  footerLeftVal:
                                      '$currency ${_fmt(monthIncome)}',
                                  footerRightLabel: 'Expense',
                                  footerRightVal:
                                      '$currency ${_fmt(monthExpense)}',
                                ),
                                _HeroCard(
                                  gradient: const [
                                    Color(0xFF0F766E),
                                    Color(0xFF115E59),
                                  ],
                                  icon: Icons.handshake_rounded,
                                  title: 'Debt & Owed · Net',
                                  badge: (payable == 0 && receivable == 0)
                                      ? 'All clear'
                                      : null,
                                  mainValue: '$currency ${_fmt(netDebt)}',
                                  subLeft: debts.isEmpty
                                      ? 'No debts or dues'
                                      : '${debts.length} active records',
                                  subRight: 'Tap Debt module',
                                  footerLeftLabel: 'Payable',
                                  footerLeftVal: '$currency ${_fmt(payable)}',
                                  footerRightLabel: 'Receivable',
                                  footerRightVal:
                                      '$currency ${_fmt(receivable)}',
                                  onTap: () => widget.onOpenModule('debt'),
                                ),
                                _HeroCard(
                                  gradient: const [
                                    Color(0xFF047857),
                                    Color(0xFF065F46),
                                  ],
                                  icon: Icons.bar_chart_rounded,
                                  title: 'This year balance · ${now.year}',
                                  mainValue: '$currency ${_fmt(yearBalance)}',
                                  subLeft:
                                      'Avg $currency ${_fmt(yearBalance / 12)} / mo',
                                  subRight: '${now.month} of 12 months',
                                  footerLeftLabel: 'Savings',
                                  footerLeftVal:
                                      '$currency ${_fmt(totalSavings)}',
                                  footerRightLabel: 'Entries',
                                  footerRightVal: '${yearEntries.length}',
                                  onTap: () => widget.onOpenModule('savings'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final active = _carouselIndex == i;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                height: 6,
                                width: active ? 22 : 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppTheme.emerald
                                      : AppTheme.emerald.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),

                          // Quick Action Buttons: + Cash In / - Cash Out
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.emerald,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () => _openAdd(false),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text(
                                    'Cash In',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.expenseRose,
                                    side: const BorderSide(
                                        color: AppTheme.expenseRose, width: 1.3),
                                    backgroundColor: AppTheme.expenseRose
                                        .withValues(alpha: 0.08),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () => _openAdd(true),
                                  icon: const Icon(Icons.remove_rounded),
                                  label: const Text(
                                    'Cash Out',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Statistics Quick Chips
                          const Text(
                            'Statistics',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _StatQuickChip(
                                  icon: Icons.today_rounded,
                                  label: 'Daily',
                                  onTap: () => widget.onOpenStats(0),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _StatQuickChip(
                                  icon: Icons.calendar_month_rounded,
                                  label: 'Monthly',
                                  onTap: () => widget.onOpenStats(1),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _StatQuickChip(
                                  icon: Icons.date_range_rounded,
                                  label: 'Yearly',
                                  onTap: () => widget.onOpenStats(2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Smart Insight Card (replaces Ad banner)
                          Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.emerald.withValues(alpha: 0.14),
                                child: const Icon(
                                  Icons.auto_graph_rounded,
                                  color: AppTheme.emerald,
                                ),
                              ),
                              title: const Text(
                                'Monthly Savings Insight',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                monthIncome > 0
                                    ? 'You saved ${((monthBalance / monthIncome) * 100).clamp(-100, 100).toStringAsFixed(0)}% of your income this month.'
                                    : 'Add your first Cash In or Cash Out to track your savings rate.',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => widget.onOpenStats(1),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // This month's transactions
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "This month's transactions",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              TextButton(
                                onPressed: () => _openSearch(allEntries),
                                child: const Text('See all'),
                              ),
                            ],
                          ),
                          if (monthEntries.isEmpty)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      size: 40,
                                      color: Theme.of(context).hintColor,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No transactions this month yet',
                                      style: TextStyle(
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Card(
                              child: Column(
                                children: monthEntries
                                    .take(8)
                                    .map(
                                      (entry) => _TransactionTile(
                                        tx: entry.value,
                                        currency: currency,
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddTransactionScreen(
                                              existingKey: entry.key,
                                              existingTx: entry.value,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.mainValue,
    required this.subLeft,
    required this.subRight,
    required this.footerLeftLabel,
    required this.footerLeftVal,
    required this.footerRightLabel,
    required this.footerRightVal,
    this.badge,
    this.onTap,
  });

  final List<Color> gradient;
  final IconData icon;
  final String title;
  final String mainValue;
  final String subLeft;
  final String subRight;
  final String footerLeftLabel;
  final String footerLeftVal;
  final String footerRightLabel;
  final String footerRightVal;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              mainValue,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(subLeft,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
                Text(subRight,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(footerLeftLabel,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                        Text(footerLeftVal,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 24, color: Colors.white24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(footerRightLabel,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                        Text(footerRightVal,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatQuickChip extends StatelessWidget {
  const _StatQuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.emerald.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.emerald.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: AppTheme.emerald),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.tx,
    required this.currency,
    required this.onTap,
  });

  final Transaction tx;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = tx.isExpense ? AppTheme.expenseRose : AppTheme.emerald;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(
          tx.isExpense ? Icons.north_east_rounded : Icons.south_west_rounded,
          color: color,
          size: 20,
        ),
      ),
      title: Text(
        tx.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${tx.category} · ${DateFormat('dd MMM, hh:mm a').format(tx.date)}',
        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
      ),
      trailing: Text(
        '${tx.isExpense ? '-' : '+'} $currency ${NumberFormat('#,##0.00').format(tx.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
