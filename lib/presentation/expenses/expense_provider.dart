import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/expense_model.dart';
import '../../data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

final groupExpensesProvider =
StreamProvider.family<List<ExpenseModel>, String>((ref, groupId) {
  return ref.watch(expenseRepositoryProvider).getGroupExpenses(groupId);
});

final groupBalancesProvider =
StreamProvider.family<Map<String, double>, String>((ref, groupId) {
  return ref
      .watch(expenseRepositoryProvider)
      .getGroupBalances(groupId);
});