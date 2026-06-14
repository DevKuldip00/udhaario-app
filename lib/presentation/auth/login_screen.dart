import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(signInLoadingProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Logo
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Udhaario',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26215C),
                  letterSpacing: -1,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Split expenses with friends,\nno awkward conversations.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.6,
                ),
              ),

              const Spacer(),

              // Features row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _featureChip(Icons.auto_awesome_rounded, 'AI Scan'),
                  _featureChip(Icons.group_rounded, 'Groups'),
                  _featureChip(Icons.balance_rounded, 'Smart Split'),
                ],
              ),

              const SizedBox(height: 40),

              // Google button
              isLoading
                  ? const CircularProgressIndicator(
                  color: AppTheme.primaryColor)
                  : SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    ref
                        .read(signInLoadingProvider.notifier)
                        .state = true;
                    try {
                      await ref
                          .read(authRepositoryProvider)
                          .signInWithGoogle();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(
                          content:
                          Text('Sign in failed: $e'),
                          backgroundColor: Colors.red,
                        ));
                      }
                    } finally {
                      ref
                          .read(signInLoadingProvider
                          .notifier)
                          .state = false;
                    }
                  },
                  icon: Image.network(
                    'https://www.google.com/favicon.ico',
                    width: 22,
                    height: 22,
                  ),
                  label: const Text(
                    'Continue with Google',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Free forever · No credit card required',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureChip(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 22),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}