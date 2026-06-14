import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/debt_simplifier.dart';
import '../../data/models/group_model.dart';
import '../auth/auth_provider.dart';
import '../expenses/expense_provider.dart';

class BalanceScreen extends ConsumerWidget {
  final GroupModel group;
  const BalanceScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(groupBalancesProvider(group.id));
    final userNamesAsync = ref.watch(userNamesProvider(group.members));
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text('${group.name} — Balances'),
      ),
      body: balancesAsync.when(
        data: (balances) {
          final myBalance = balances[currentUid] ?? 0;
          final transactions = DebtSimplifier.simplify(balances);

          return userNamesAsync.when(
            data: (names) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── My balance card ──────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: myBalance >= 0
                          ? AppTheme.successColor
                          : AppTheme.errorColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Balance',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          myBalance >= 0
                              ? '₹${myBalance.toStringAsFixed(0)} to receive'
                              : '₹${myBalance.abs().toStringAsFixed(0)} to pay',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          myBalance >= 0
                              ? 'You are owed money 🎉'
                              : 'You owe money to others',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── All members ──────────────────────────────
                  const Text(
                    'All Members',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  ...group.members.map((uid) {
                    final balance = balances[uid] ?? 0;
                    final name = names[uid] ?? 'Unknown';
                    final isMe = uid == currentUid;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryColor,
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          isMe ? '$name (You)' : name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          balance >= 0
                              ? 'Gets back money'
                              : 'Owes money',
                          style: TextStyle(
                            fontSize: 12,
                            color: balance >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        trailing: Text(
                          balance >= 0
                              ? '+₹${balance.toStringAsFixed(0)}'
                              : '-₹${balance.abs().toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: balance >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // ── Settlement plan ──────────────────────────
                  const Text(
                    'Settlement Plan',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Minimum transactions to settle all debts',
                    style:
                    TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  if (transactions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1F5EE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'All settled up! 🎉',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                        ],
                      ),
                    )
                  else
                    ...transactions.map((t) {
                      final isFromMe = t.fromUid == currentUid;
                      final isToMe = t.toUid == currentUid;
                      final fromName =
                          names[t.fromUid] ?? 'Unknown';
                      final toName = names[t.toUid] ?? 'Unknown';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [

                              // ── Who pays whom ────────────────
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: isFromMe
                                          ? const Color(0xFFFFEBEB)
                                          : isToMe
                                          ? const Color(
                                          0xFFE1F5EE)
                                          : const Color(
                                          0xFFF5F5F5),
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: isFromMe
                                          ? Colors.red
                                          : isToMe
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 14),
                                        children: [
                                          TextSpan(
                                            text: isFromMe
                                                ? 'You'
                                                : fromName,
                                            style: const TextStyle(
                                                fontWeight:
                                                FontWeight.bold),
                                          ),
                                          const TextSpan(
                                              text: ' pays '),
                                          TextSpan(
                                            text: isToMe
                                                ? 'You'
                                                : toName,
                                            style: const TextStyle(
                                                fontWeight:
                                                FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${t.amount.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: isFromMe
                                          ? Colors.red
                                          : isToMe
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),

                              // ── Action buttons ───────────────
                              if (isFromMe || isToMe) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    // UPI Pay button
                                    if (isFromMe) ...[
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final upiUrl =
                                                'upi://pay?pa=&pn=$toName&am=${t.amount.toStringAsFixed(2)}&cu=INR&tn=Udhaario%20Settlement';
                                            final uri =
                                            Uri.parse(upiUrl);
                                            if (await canLaunchUrl(
                                                uri)) {
                                              await launchUrl(uri);
                                            } else {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                    context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                      content: Text(
                                                          'No UPI app found')),
                                                );
                                              }
                                            }
                                          },
                                          icon: const Text('💳',
                                              style: TextStyle(
                                                  fontSize: 14)),
                                          label: const Text(
                                              'Pay via UPI'),
                                          style:
                                          OutlinedButton.styleFrom(
                                            foregroundColor:
                                            AppTheme.primaryColor,
                                            side: const BorderSide(
                                                color: AppTheme
                                                    .primaryColor),
                                            shape:
                                            RoundedRectangleBorder(
                                              borderRadius:
                                              BorderRadius.circular(
                                                  8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],

                                    // Settle Up button
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          final confirm =
                                          await showDialog<bool>(
                                            context: context,
                                            builder: (_) =>
                                                AlertDialog(
                                                  title: const Text(
                                                      'Settle Up?'),
                                                  content: Text(
                                                      'Mark ₹${t.amount.toStringAsFixed(0)} as settled between $fromName and $toName?'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context,
                                                              false),
                                                      child: const Text(
                                                          'Cancel'),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context,
                                                              true),
                                                      child: const Text(
                                                          'Confirm'),
                                                    ),
                                                  ],
                                                ),
                                          );

                                          if (confirm == true) {
                                            await ref
                                                .read(
                                                expenseRepositoryProvider)
                                                .settleUp(
                                              group.id,
                                              isFromMe
                                                  ? t.toUid
                                                  : t.fromUid,
                                            );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                  context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'Settled up! 🎉'),
                                                  backgroundColor:
                                                  Colors.green,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        icon: const Icon(
                                            Icons
                                                .check_circle_rounded,
                                            size: 16),
                                        label:
                                        const Text('Settle Up'),
                                        style:
                                        ElevatedButton.styleFrom(
                                          backgroundColor:
                                          Colors.green,
                                          minimumSize:
                                          const Size(0, 40),
                                          shape:
                                          RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(
                                                8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 32),
                ],
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(
                  color: AppTheme.primaryColor),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
              color: AppTheme.primaryColor),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}