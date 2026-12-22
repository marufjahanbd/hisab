import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Transaction {
  Transaction({
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.date,
    required this.category,
  });
  final String title;
  final double amount;
  final bool isExpense;
  final DateTime date;
  final String category;
  Map<String, dynamic> toMap() => {
    'title': title,
    'amount': amount,
    'isExpense': isExpense,
    'date': date.toIso8601String(),
    'category': category,
  };
  factory Transaction.fromMap(Map m) => Transaction(
    title: m['title'],
    amount: (m['amount'] as num).toDouble(),
    isExpense: m['isExpense'] as bool,
    date: DateTime.parse(m['date'] as String),
    category: m['category'] as String,
  );
}
