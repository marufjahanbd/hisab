import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/app_models.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';

class BakiShopScreen extends StatelessWidget {
  const BakiShopScreen({super.key});

  Future<void> _addCustomer(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: '0');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Baki Customer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Customer Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dueCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: 'Opening Due (${StorageService.currency})'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final due = double.tryParse(dueCtrl.text.trim()) ?? 0;
              final id = DateTime.now().millisecondsSinceEpoch.toString();
              StorageService.bakiBox.put(
                id,
                BakiCustomer(
                  id: id,
                  customerName: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  dueAmount: due,
                  updatedAt: DateTime.now(),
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

  Future<void> _adjustDue(
      BuildContext context, dynamic key, BakiCustomer c, bool isAdd) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAdd ? 'Add Baki (+)' : 'Receive Payment (-)'),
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
              final val = double.tryParse(ctrl.text.trim()) ?? 0;
              if (val <= 0) return;
              final updated = isAdd ? c.dueAmount + val : c.dueAmount - val;
              StorageService.bakiBox.put(
                key,
                BakiCustomer(
                  id: c.id,
                  customerName: c.customerName,
                  phone: c.phone,
                  dueAmount: updated < 0 ? 0 : updated,
                  updatedAt: DateTime.now(),
                  note: c.note,
                ).toMap(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = StorageService.currency;
    return Scaffold(
      appBar: AppBar(title: const Text('Baki Shop Ledger')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCustomer(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Customer'),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService.bakiBox.listenable(),
        builder: (context, Box box, _) {
          final entries = box.toMap().entries.map((e) {
            return MapEntry(
              e.key,
              BakiCustomer.fromMap(Map<String, dynamic>.from(e.value as Map)),
            );
          }).toList()
            ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));

          final totalDue = entries.fold<double>(
              0, (sum, e) => sum + e.value.dueAmount);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
                    const Text('Total Shop Baki (Due)',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(
                      '$currency ${NumberFormat('#,##0.00').format(totalDue)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('${entries.length} customers',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(child: Text('No baki customers added yet')),
                )
              else
                ...entries.map((entry) {
                  final c = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppTheme.emerald.withValues(alpha: 0.14),
                              child: Text(
                                c.customerName[0].toUpperCase(),
                                style: const TextStyle(
                                    color: AppTheme.emerald,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(c.customerName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(c.phone.isEmpty
                                ? 'Updated ${DateFormat('dd MMM').format(c.updatedAt)}'
                                : c.phone),
                            trailing: Text(
                              '$currency ${NumberFormat('#,##0').format(c.dueAmount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: c.dueAmount > 0
                                    ? AppTheme.expenseRose
                                    : AppTheme.emerald,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    _adjustDue(context, entry.key, c, false),
                                icon: const Icon(Icons.remove_circle_outline,
                                    size: 18, color: AppTheme.emerald),
                                label: const Text('Got Paid'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () =>
                                    _adjustDue(context, entry.key, c, true),
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 18, color: AppTheme.expenseRose),
                                label: const Text('Add Baki'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18),
                                onPressed: () => box.delete(entry.key),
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
