enum ExpenseCategory {
  food,
  travel,
  shopping,
  entertainment,
  utilities,
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food: return 'Food';
      case ExpenseCategory.travel: return 'Travel';
      case ExpenseCategory.shopping: return 'Shopping';
      case ExpenseCategory.entertainment: return 'Entertainment';
      case ExpenseCategory.utilities: return 'Utilities';
      case ExpenseCategory.other: return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategory.food: return '🍕';
      case ExpenseCategory.travel: return '✈️';
      case ExpenseCategory.shopping: return '🛍️';
      case ExpenseCategory.entertainment: return '🎬';
      case ExpenseCategory.utilities: return '💡';
      case ExpenseCategory.other: return '📦';
    }
  }
}

class ExpenseModel {
  final String id;
  final String groupId;
  final String title;
  final double amount;
  final String paidBy;
  final List<String> splitAmong;
  final DateTime createdAt;
  final ExpenseCategory category;
  final bool isSettled;

  ExpenseModel({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.splitAmong,
    required this.createdAt,
    this.category = ExpenseCategory.other,
    this.isSettled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'amount': amount,
      'paidBy': paidBy,
      'splitAmong': splitAmong,
      'createdAt': createdAt.toIso8601String(),
      'category': category.name,
      'isSettled': isSettled,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] ?? '',
      groupId: map['groupId'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      paidBy: map['paidBy'] ?? '',
      splitAmong: List<String>.from(map['splitAmong'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      category: ExpenseCategory.values.firstWhere(
            (e) => e.name == (map['category'] ?? 'other'),
        orElse: () => ExpenseCategory.other,
      ),
      isSettled: map['isSettled'] ?? false,
    );
  }
}