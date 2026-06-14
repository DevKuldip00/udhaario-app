class Transaction {
  final String fromUid;
  final String toUid;
  final double amount;

  Transaction({
    required this.fromUid,
    required this.toUid,
    required this.amount,
  });
}