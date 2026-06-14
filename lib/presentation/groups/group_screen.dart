import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import 'group_provider.dart';
import 'create_group_screen.dart';
import 'join_group_screen.dart';
import 'group_detail_screen.dart';
import '../auth/auth_provider.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(userGroupsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Udhaario',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
          )
        ],
      ),
      body: groupsAsync.when(
        data: (groups) => groups.isEmpty
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group_off_rounded,
                  size: 80, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No groups yet!',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Create or join a group to get started.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        )
            : Column(
          children: [
            // Header card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.groups_rounded,
                      color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${groups.length} Group${groups.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Tap a group to view expenses',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Groups list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16),
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  return Card(
                    margin:
                    const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.all(16),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: const Icon(
                            Icons.group_rounded,
                            color: AppTheme.primaryColor),
                      ),
                      title: Text(
                        group.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                      subtitle: Text(
                        '${group.members.length} members · Code: ${group.inviteCode}',
                        style: const TextStyle(
                            color: Colors.grey),
                      ),
                      trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: Colors.grey),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                GroupDetailScreen(
                                    group: group)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(
              color: AppTheme.primaryColor),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'join',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const JoinGroupScreen()),
            ),
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryColor,
            icon: const Icon(Icons.group_add_rounded),
            label: const Text('Join Group'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'create',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const CreateGroupScreen()),
            ),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Group'),
          ),
        ],
      ),
    );
  }
}