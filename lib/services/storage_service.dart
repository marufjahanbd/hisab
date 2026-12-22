import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_models.dart';
import '../models/transaction.dart';

/// Central Hive-backed offline storage for Hisab.
class StorageService {
  static const String txnsBoxName = 'txns';
  static const String settingsBoxName = 'settings';
  static const String debtsBoxName = 'debts';
  static const String savingsBoxName = 'savings';
  static const String budgetsBoxName = 'budgets';
  static const String bakiBoxName = 'baki';
  static const String notesBoxName = 'notes';
  static const String tasksBoxName = 'tasks';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(txnsBoxName),
      Hive.openBox(settingsBoxName),
      Hive.openBox(debtsBoxName),
      Hive.openBox(savingsBoxName),
      Hive.openBox(budgetsBoxName),
      Hive.openBox(bakiBoxName),
      Hive.openBox(notesBoxName),
      Hive.openBox(tasksBoxName),
    ]);
  }

  static Box get txnsBox => Hive.box(txnsBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);
  static Box get debtsBox => Hive.box(debtsBoxName);
  static Box get savingsBox => Hive.box(savingsBoxName);
  static Box get budgetsBox => Hive.box(budgetsBoxName);
  static Box get bakiBox => Hive.box(bakiBoxName);
  static Box get notesBox => Hive.box(notesBoxName);
  static Box get tasksBox => Hive.box(tasksBoxName);

  // Settings helpers
  static String get userName =>
      settingsBox.get('userName', defaultValue: 'Hisab User') as String;
  static set userName(String v) => settingsBox.put('userName', v);

  static String get userEmail =>
      settingsBox.get('userEmail', defaultValue: '') as String;
  static set userEmail(String v) => settingsBox.put('userEmail', v);

  static String get currency {
    final val = settingsBox.get('currency', defaultValue: '৳') as String;
    if (val == 'Tk.') return '৳';
    const allowed = {'৳', '\$', '€', '₹'};
    return allowed.contains(val) ? val : '৳';
  }
  static set currency(String v) => settingsBox.put('currency', v);

  static ThemeMode get themeMode {
    final val = settingsBox.get('themeMode', defaultValue: 'system') as String;
    switch (val) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static set themeMode(ThemeMode mode) {
    final val = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    settingsBox.put('themeMode', val);
  }

  static List<String> get customIncomeCategories => List<String>.from(
        settingsBox.get('customIncomeCategories', defaultValue: <String>[])
            as List,
      );

  static List<String> get customExpenseCategories => List<String>.from(
        settingsBox.get('customExpenseCategories', defaultValue: <String>[])
            as List,
      );

  static void addCustomCategory(String name, bool isExpense) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final key = isExpense ? 'customExpenseCategories' : 'customIncomeCategories';
    final current = List<String>.from(
        settingsBox.get(key, defaultValue: <String>[]) as List);
    if (!current.any((c) => c.toLowerCase() == trimmed.toLowerCase())) {
      current.add(trimmed);
      settingsBox.put(key, current);
    }
  }

  static const List<String> defaultIncomeCategories = [
    'Salary',
    'Business Sales',
    'Business Income',
    'Bonus',
    'Freelance',
    'Cashback',
    'Commission',
    'Consulting Fee',
    'Gift',
    'Other',
  ];

  static const List<String> defaultExpenseCategories = [
    'Grocery',
    'Food & Dining',
    'Transport',
    'Fuel',
    'Rent & Bills',
    'Education',
    'EMI Payment',
    'Employee Salary',
    'Entertainment',
    'Shopping',
    'Health',
    'Other',
  ];

  // Typed list getters
  static List<Transaction> getAllTransactions() {
    return txnsBox.values
        .map((e) => Transaction.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<DebtEntry> getAllDebts() {
    return debtsBox.values
        .map((e) => DebtEntry.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<SavingsGoal> getAllSavings() {
    return savingsBox.values
        .map((e) => SavingsGoal.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<BudgetItem> getAllBudgets() {
    return budgetsBox.values
        .map((e) => BudgetItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<BakiCustomer> getAllBaki() {
    return bakiBox.values
        .map((e) => BakiCustomer.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<NoteItem> getAllNotes() {
    return notesBox.values
        .map((e) => NoteItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<TaskItem> getAllTasks() {
    return tasksBox.values
        .map((e) => TaskItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
