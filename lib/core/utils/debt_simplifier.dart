import 'dart:math';
import '../../data/models/balance_model.dart';

class DebtSimplifier {
  static List<Transaction> simplify(Map<String, double> balances) {
    final creditors = <MapEntry<String, double>>[];
    final debtors = <MapEntry<String, double>>[];

    balances.forEach((uid, amount) {
      if (amount > 0.01) creditors.add(MapEntry(uid, amount));
      if (amount < -0.01) debtors.add(MapEntry(uid, amount.abs()));
    });

    // Sort descending for greedy approach
    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    final transactions = <Transaction>[];
    int i = 0, j = 0;

    while (i < creditors.length && j < debtors.length) {
      final settle = min(creditors[i].value, debtors[j].value);

      transactions.add(Transaction(
        fromUid: debtors[j].key,
        toUid: creditors[i].key,
        amount: double.parse(settle.toStringAsFixed(2)),
      ));

      creditors[i] = MapEntry(creditors[i].key,
          creditors[i].value - settle);
      debtors[j] =
          MapEntry(debtors[j].key, debtors[j].value - settle);

      if (creditors[i].value < 0.01) i++;
      if (debtors[j].value < 0.01) j++;
    }

    return transactions;
  }
}