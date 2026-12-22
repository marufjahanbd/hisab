import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Profile'),
                Tab(text: 'Settings'),
                Tab(text: 'Help'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _ProfileTab(),
                  _SettingsTab(),
                  _HelpTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  Future<void> _editProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: StorageService.userName);
    final emailCtrl = TextEditingController(text: StorageService.userEmail);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Your Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              decoration:
                  const InputDecoration(labelText: 'Email or Phone (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                StorageService.userName = nameCtrl.text.trim();
              }
              StorageService.userEmail = emailCtrl.text.trim();
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _exportBackup(BuildContext context) {
    final payload = {
      'txns': StorageService.txnsBox.values.toList(),
      'debts': StorageService.debtsBox.values.toList(),
      'savings': StorageService.savingsBox.values.toList(),
      'budgets': StorageService.budgetsBox.values.toList(),
      'baki': StorageService.bakiBox.values.toList(),
    };
    final jsonStr = jsonEncode(payload);
    Clipboard.setData(ClipboardData(text: jsonStr));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup JSON copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.settingsBox.listenable(),
      builder: (context, Box box, _) {
        final name = StorageService.userName;
        final email = StorageService.userEmail;
        final initials = name.trim().isEmpty
            ? 'H'
            : name
                .trim()
                .split(RegExp(r'\s+'))
                .take(2)
                .map((w) => w[0].toUpperCase())
                .join();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.emerald,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            email.isEmpty ? 'Offline Local Account' : email,
                            style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).hintColor),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editProfile(context),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<User?>(
              stream: AuthService.authStateChanges,
              builder: (context, snapshot) {
                final user = snapshot.data ?? AuthService.currentUser;
                return Card(
                  child: Column(
                    children: [
                      if (user == null) ...[
                        ListTile(
                          leading: const Icon(Icons.cloud_outlined,
                              color: AppTheme.emerald),
                          title: const Text('Log in / Create Cloud Account'),
                          subtitle: const Text(
                              'Sync your data across devices with Firebase'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AuthScreen()),
                          ),
                        ),
                      ] else ...[
                        ListTile(
                          leading: const Icon(Icons.cloud_done_rounded,
                              color: AppTheme.emerald),
                          title: Text(user.email ?? 'Synced Account'),
                          subtitle: const Text('Connected to Firebase Cloud'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.sync_rounded),
                          title: const Text('Sync Now'),
                          subtitle: const Text('Upload local data to cloud'),
                          onTap: () async {
                            await CloudSyncService.syncUpAll(user.uid);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Synced to Firebase Cloud!')),
                              );
                            }
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.logout_rounded,
                              color: AppTheme.expenseRose),
                          title: const Text('Log out'),
                          onTap: () async {
                            await AuthService.signOut();
                          },
                        ),
                      ],
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: const Text('Edit profile'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _editProfile(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.backup_outlined),
                        title: const Text('Copy JSON backup'),
                        subtitle: const Text('Export all local Hisab data'),
                        trailing: const Icon(Icons.copy_rounded, size: 18),
                        onTap: () => _exportBackup(context),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.settingsBox.listenable(),
      builder: (context, Box box, _) {
        final mode = StorageService.themeMode;
        final currency = StorageService.currency;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('App settings',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: const Text('Theme'),
                    trailing: DropdownButton<ThemeMode>(
                      value: mode,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                            value: ThemeMode.system, child: Text('System')),
                        DropdownMenuItem(
                            value: ThemeMode.light, child: Text('Light')),
                        DropdownMenuItem(
                            value: ThemeMode.dark, child: Text('Dark')),
                      ],
                      onChanged: (m) {
                        if (m != null) StorageService.themeMode = m;
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.currency_exchange_rounded),
                    title: const Text('Currency'),
                    trailing: DropdownButton<String>(
                      value: currency,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: '৳', child: Text('৳ · BDT')),
                        DropdownMenuItem(value: '\$', child: Text('\$ · USD')),
                        DropdownMenuItem(value: '€', child: Text('€ · EUR')),
                        DropdownMenuItem(value: '₹', child: Text('₹ · INR')),
                      ],
                      onChanged: (v) {
                        if (v != null) StorageService.currency = v;
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Data & tools',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.delete_sweep_outlined,
                    color: AppTheme.expenseRose),
                title: const Text('Clear all transactions'),
                subtitle: const Text('Reset income & expense entries'),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Clear all transactions?'),
                      content: const Text('This cannot be undone.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.expenseRose),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await StorageService.txnsBox.clear();
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HelpTab extends StatelessWidget {
  const _HelpTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.help_outline_rounded),
                title: Text('Offline First'),
                subtitle: Text(
                    'All your transactions, debts, savings, and baki records are stored safely on your device.'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('About Hisab'),
                trailing: Text('v2.0.0'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
