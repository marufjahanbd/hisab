class DebtEntry {
  DebtEntry({
    required this.id,
    required this.personName,
    required this.amount,
    required this.isPayable,
    required this.createdAt,
    this.phone = '',
    this.note = '',
    this.isSettled = false,
  });

  final String id;
  final String personName;
  final double amount;
  final bool isPayable; // true = I owe them, false = they owe me
  final DateTime createdAt;
  final String phone;
  final String note;
  final bool isSettled;

  Map<String, dynamic> toMap() => {
        'id': id,
        'personName': personName,
        'amount': amount,
        'isPayable': isPayable,
        'createdAt': createdAt.toIso8601String(),
        'phone': phone,
        'note': note,
        'isSettled': isSettled,
      };

  factory DebtEntry.fromMap(Map m) => DebtEntry(
        id: (m['id'] ?? '').toString(),
        personName: (m['personName'] ?? '').toString(),
        amount: ((m['amount'] ?? 0) as num).toDouble(),
        isPayable: (m['isPayable'] ?? false) as bool,
        createdAt: DateTime.tryParse((m['createdAt'] ?? '').toString()) ??
            DateTime.now(),
        phone: (m['phone'] ?? '').toString(),
        note: (m['note'] ?? '').toString(),
        isSettled: (m['isSettled'] ?? false) as bool,
      );
}

class SavingsGoal {
  SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.createdAt,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavingsGoal.fromMap(Map m) => SavingsGoal(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        targetAmount: ((m['targetAmount'] ?? 0) as num).toDouble(),
        savedAmount: ((m['savedAmount'] ?? 0) as num).toDouble(),
        createdAt: DateTime.tryParse((m['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class BudgetItem {
  BudgetItem({
    required this.id,
    required this.category,
    required this.limitAmount,
    required this.monthKey,
  });

  final String id;
  final String category;
  final double limitAmount;
  final String monthKey; // yyyy-MM

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'limitAmount': limitAmount,
        'monthKey': monthKey,
      };

  factory BudgetItem.fromMap(Map m) => BudgetItem(
        id: (m['id'] ?? '').toString(),
        category: (m['category'] ?? '').toString(),
        limitAmount: ((m['limitAmount'] ?? 0) as num).toDouble(),
        monthKey: (m['monthKey'] ?? '').toString(),
      );
}

class BakiCustomer {
  BakiCustomer({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.dueAmount,
    required this.updatedAt,
    this.note = '',
  });

  final String id;
  final String customerName;
  final String phone;
  final double dueAmount;
  final DateTime updatedAt;
  final String note;

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerName': customerName,
        'phone': phone,
        'dueAmount': dueAmount,
        'updatedAt': updatedAt.toIso8601String(),
        'note': note,
      };

  factory BakiCustomer.fromMap(Map m) => BakiCustomer(
        id: (m['id'] ?? '').toString(),
        customerName: (m['customerName'] ?? '').toString(),
        phone: (m['phone'] ?? '').toString(),
        dueAmount: ((m['dueAmount'] ?? 0) as num).toDouble(),
        updatedAt: DateTime.tryParse((m['updatedAt'] ?? '').toString()) ??
            DateTime.now(),
        note: (m['note'] ?? '').toString(),
      );
}

class NoteItem {
  NoteItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NoteItem.fromMap(Map m) => NoteItem(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        body: (m['body'] ?? '').toString(),
        createdAt: DateTime.tryParse((m['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String title;
  final bool isDone;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskItem.fromMap(Map m) => TaskItem(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        isDone: (m['isDone'] ?? false) as bool,
        createdAt: DateTime.tryParse((m['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}
