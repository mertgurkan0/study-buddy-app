import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/stu_colors.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';

/// Settings screen for app configuration.
///
/// Provides access to:
/// - Notification preferences
/// - About section
/// - Help/Feedback options
/// Styled with rounded pill buttons per Berfin's design.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Pill button list
              _buildPillButton(
                context,
                'notifications',
                onTap: () => context.push('/settings/notifications'),
              ),
              const SizedBox(height: 16),
              _buildPillButton(
                context,
                'help center',
                onTap: () => _showHelpDialog(context),
              ),
              const SizedBox(height: 16),
              _buildPillButton(
                context,
                'feedback',
                onTap: () => _showFeedbackDialog(context),
              ),
              const SizedBox(height: 16),
              _buildPillButton(
                context,
                'about',
                onTap: () => _showAboutDialog(context),
              ),
              // Debug-only option to reset onboarding
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                _buildPillButton(
                  context,
                  'reset onboarding',
                  onTap: () => _resetOnboarding(context, ref),
                ),
              ],
              const Spacer(),
              // App logo and info at bottom
              Image.asset(
                'assets/icon/app_icon_source.png',
                width: 60,
                height: 60,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: StuColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pets, color: Colors.white, size: 30),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'StudyBuddy',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: StuColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Version 1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StuColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a rounded pill button matching Berfin's design.
  Widget _buildPillButton(
    BuildContext context,
    String label, {
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E8E8), // Light grey background
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: StuColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Image.asset(
              'assets/icon/app_icon_source.png',
              width: 40,
              height: 40,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: StuColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.pets, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            const Text('About StudyBuddy'),
          ],
        ),
        content: const Text(
          'Your friendly study companion that transforms notes into '
          'interactive quizzes. Track your progress, earn XP, and master '
          'any subject!\n\nVersion 1.0.0',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help Center'),
        content: const Text(
          'Need help with StudyBuddy?\n\n'
          '• Create study sets with terms and definitions\n'
          '• Take quizzes in multiple formats\n'
          '• Track your progress and streaks\n'
          '• Mark favorites for focused practice',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feedback'),
        content: const Text(
          'We love hearing from you!\n\n'
          'StudyBuddy is designed for students like Berfin '
          'who want a simple, gamified way to study.\n\n'
          'Share your thoughts to help us improve!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetOnboarding(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Onboarding?'),
        content: const Text(
          'This will show the onboarding flow on the next app launch.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(onboardingNotifierProvider.notifier).resetOnboarding();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Onboarding will show on next launch'),
          ),
        );
      }
    }
  }
}
