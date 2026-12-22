import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/app_models.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import 'modules/baki_shop_screen.dart';
import 'modules/personal_modules.dart';
import 'modules/tools_screens.dart';

class ModulesScreen extends StatefulWidget {
  const ModulesScreen({super.key});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  String _search = '';
  String _filter = 'All';

  static const List<String> _filters = [
    'All',
    'Personal',
    'Business',
    'Tools',
  ];

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;

    return ValueListenableBuilder(
      valueListenable: StorageService.debtsBox.listenable(),
      builder: (context, Box debtBox, _) {
        return ValueListenableBuilder(
          valueListenable: StorageService.savingsBox.listenable(),
          builder: (context, Box savBox, _) {
            return ValueListenableBuilder(
              valueListenable: StorageService.bakiBox.listenable(),
              builder: (context, Box bakiBox, _) {
                final totalSavings = savBox.values
                    .map((e) => SavingsGoal.fromMap(
                        Map<String, dynamic>.from(e as Map)))
                    .fold<double>(0, (s, g) => s + g.savedAmount);

                final activeDebts = debtBox.values
                    .map((e) => DebtEntry.fromMap(
                        Map<String, dynamic>.from(e as Map)))
                    .where((d) => !d.isSettled)
                    .length;

                final items = <_ModuleDef>[
                  _ModuleDef(
                    group: 'Personal',
                    title: 'Savings',
                    subtitle: '$currency ${totalSavings.toStringAsFixed(0)}',
                    icon: Icons.savings_rounded,
                    color: AppTheme.emerald,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SavingsScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Personal',
                    title: 'Debt & Owed',
                    subtitle: '$activeDebts active',
                    icon: Icons.handshake_rounded,
                    color: AppTheme.tealAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DebtScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Personal',
                    title: 'Budget',
                    subtitle:
                        '${StorageService.budgetsBox.length} budgets',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppTheme.emeraldDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BudgetScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Personal',
                    title: 'Notes',
                    subtitle: '${StorageService.notesBox.length} notes',
                    icon: Icons.sticky_note_2_rounded,
                    color: AppTheme.emerald,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const NotesTasksScreen(initialTab: 0)),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Personal',
                    title: 'Tasks',
                    subtitle: '${StorageService.tasksBox.length} tasks',
                    icon: Icons.check_circle_rounded,
                    color: AppTheme.tealAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const NotesTasksScreen(initialTab: 1)),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Business',
                    title: 'Baki Shop',
                    subtitle: '${bakiBox.length} customers',
                    icon: Icons.storefront_rounded,
                    color: AppTheme.amberGold,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BakiShopScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Tools',
                    title: 'Cash out charge',
                    subtitle: 'bKash, Nagad, Rocket',
                    icon: Icons.percent_rounded,
                    color: AppTheme.emerald,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CashOutChargeScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Tools',
                    title: 'Money counter',
                    subtitle: 'Count your notes',
                    icon: Icons.money_rounded,
                    color: AppTheme.tealAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MoneyCounterScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Tools',
                    title: 'Salary calculator',
                    subtitle: 'Hourly to yearly',
                    icon: Icons.calculate_rounded,
                    color: AppTheme.emeraldDark,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SalaryCalculatorScreen()),
                    ),
                  ),
                  _ModuleDef(
                    group: 'Tools',
                    title: 'Age calculator',
                    subtitle: 'Exact age & birthday',
                    icon: Icons.cake_rounded,
                    color: AppTheme.amberGold,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AgeCalculatorScreen()),
                    ),
                  ),
                ];

                final visible = items.where((m) {
                  final matchGroup = _filter == 'All' || m.group == _filter;
                  final matchSearch = m.title
                          .toLowerCase()
                          .contains(_search.toLowerCase()) ||
                      m.subtitle
                          .toLowerCase()
                          .contains(_search.toLowerCase());
                  return matchGroup && matchSearch;
                }).toList();

                return SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      const Text(
                        'Modules',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search modules...',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() => _search = v),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((f) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(f),
                                selected: _filter == f,
                                onSelected: (_) =>
                                    setState(() => _filter = f),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: visible.length,
                        itemBuilder: (_, i) {
                          final m = visible[i];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: m.onTap,
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          m.color.withValues(alpha: 0.14),
                                      child: Icon(m.icon,
                                          color: m.color, size: 22),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      m.title,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      m.subtitle,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        height: 1.2,
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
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
  }
}

class _ModuleDef {
  _ModuleDef({
    required this.group,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String group;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
