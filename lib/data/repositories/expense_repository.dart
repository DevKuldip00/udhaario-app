import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // Add expense
  Future<void> addExpense({
    required String groupId,
    required String title,
    required double amount,
    required List<String> splitAmong,
    ExpenseCategory category = ExpenseCategory.other,
  }) async {
    final id = const Uuid().v4();

    final expense = ExpenseModel(
      id: id,
      groupId: groupId,
      title: title,
      amount: amount,
      paidBy: _uid,
      splitAmong: splitAmong,
      createdAt: DateTime.now(),
      category: category,
    );

    await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .doc(id)
        .set(expense.toMap());

    await _updateBalances(groupId, expense);
  }

  // Update balances
  Future<void> _updateBalances(
      String groupId, ExpenseModel expense) async {
    final perPersonShare =
        expense.amount / expense.splitAmong.length;
    final batch = _firestore.batch();

    for (final uid in expense.splitAmong) {
      final balanceRef = _firestore
          .collection('groups')
          .doc(groupId)
          .collection('balances')
          .doc(uid);

      if (uid == expense.paidBy) {
        final credit = expense.amount - perPersonShare;
        batch.set(
          balanceRef,
          {'uid': uid, 'balance': FieldValue.increment(credit)},
          SetOptions(merge: true),
        );
      } else {
        batch.set(
          balanceRef,
          {
            'uid': uid,
            'balance': FieldValue.increment(-perPersonShare)
          },
          SetOptions(merge: true),
        );
      }
    }

    await batch.commit();
  }

  // Settle up — mark all balances as zero between two users
  Future<void> settleUp(String groupId, String withUid) async {
    final batch = _firestore.batch();

    // Reset current user balance
    final myRef = _firestore
        .collection('groups')
        .doc(groupId)
        .collection('balances')
        .doc(_uid);

    // Reset other user balance
    final otherRef = _firestore
        .collection('groups')
        .doc(groupId)
        .collection('balances')
        .doc(withUid);

    batch.set(myRef, {'uid': _uid, 'balance': 0},
        SetOptions(merge: true));
    batch.set(otherRef, {'uid': withUid, 'balance': 0},
        SetOptions(merge: true));

    await batch.commit();
  }

  // Get expenses stream
  Stream<List<ExpenseModel>> getGroupExpenses(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => ExpenseModel.fromMap(doc.data()))
        .toList());
  }

  // Get balances stream
  Stream<Map<String, double>> getGroupBalances(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .collection('balances')
        .snapshots()
        .map((snap) {
      final map = <String, double>{};
      for (final doc in snap.docs) {
        map[doc['uid']] = (doc['balance'] ?? 0).toDouble();
      }
      return map;
    });
  }
}