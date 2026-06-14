import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/group_model.dart';
import '../../data/repositories/group_repository.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository();
});

final userGroupsProvider = StreamProvider<List<GroupModel>>((ref) {
  return ref.watch(groupRepositoryProvider).getUserGroups();
});