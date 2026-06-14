import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/group_model.dart';

class GroupRepository {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // Generate 6-digit invite code
  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = List.generate(6,
            (i) => chars[(DateTime.now().millisecondsSinceEpoch + i) % chars.length]);
    return random.join();
  }

  // Create group
  Future<GroupModel> createGroup(String name) async {
    final id = const Uuid().v4();
    final inviteCode = _generateInviteCode();

    final group = GroupModel(
      id: id,
      name: name,
      inviteCode: inviteCode,
      members: [_uid],
      createdBy: _uid,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('groups')
        .doc(id)
        .set(group.toMap());

    return group;
  }

  // Join group by invite code
  Future<void> joinGroup(String inviteCode) async {
    final query = await _firestore
        .collection('groups')
        .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
        .get();

    if (query.docs.isEmpty) {
      throw Exception('Group not found. Check your invite code.');
    }

    final groupDoc = query.docs.first;

    // Check if already a member
    final members = List<String>.from(groupDoc['members']);
    if (members.contains(_uid)) {
      throw Exception('You are already a member of this group.');
    }

    await _firestore
        .collection('groups')
        .doc(groupDoc.id)
        .update({
      'members': FieldValue.arrayUnion([_uid])
    });
  }

  // Get user's groups stream
  Stream<List<GroupModel>> getUserGroups() {
    return _firestore
        .collection('groups')
        .where('members', arrayContains: _uid)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => GroupModel.fromMap(doc.data()))
        .toList());
  }
}