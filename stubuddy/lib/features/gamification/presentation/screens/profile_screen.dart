import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/stu_colors.dart';
import '../../domain/models/models.dart';
import '../providers/gamification_providers.dart';

/// Screen displaying the user's profile, stats, and settings access.
///
/// Redesigned to match Berfin's original mockup with:
/// - Maroon header section with notification bell
/// - Avatar/mascot in header
/// - OVERVIEW section with pill-shaped stat buttons
/// - Session history below
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pointsAsync = ref.watch(pointsProvider);
    final streakAsync = ref.watch(streakProvider);
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: pointsAsync.when(
        data: (points) => streakAsync.when(
          data: (streak) => statsAsync.when(
            data: (stats) => _buildProfileContent(context, points, streak, stats),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('Error loading stats: $error'),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error loading streak: $error'),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading profile: $error'),
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    int points,
    int streak,
    UserStats stats,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Maroon header section
          _buildHeader(context),
          // User info section
          _buildUserInfo(context),
          const SizedBox(height: 32),
          // OVERVIEW section with pill stats
          _buildOverviewSection(context, points, streak),
          const SizedBox(height: 24),
          // Study statistics (detailed)
          if (stats.totalSessions > 0) _buildStatsCard(context, stats),
          // Session history
          Consumer(
            builder: (context, ref, child) {
              final sessionsAsync = ref.watch(recentSessionsProvider(10));
              return sessionsAsync.when(
                data: (sessions) => sessions.isEmpty
                    ? const SizedBox.shrink()
                    : _buildSessionHistory(context, sessions),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Builds the maroon header with notification bell and avatar.
  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: 180 + topPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Maroon background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140 + topPadding,
            child: Container(
              decoration: const BoxDecoration(
                color: StuColors.primary,
              ),
            ),
          ),
          // Notification bell (top right)
          Positioned(
            top: topPadding + 8,
            right: 16,
            child: IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () => context.push('/settings/notifications'),
            ),
          ),
          // Settings button (top left)
          Positioned(
            top: topPadding + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () => context.push('/settings'),
            ),
          ),
          // Avatar/mascot centered at bottom of maroon area
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/icon/app_icon_source.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: StuColors.primary,
                      child: const Icon(Icons.pets, color: Colors.white, size: 50),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the user info section below the header.
  Widget _buildUserInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Study Champion',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: StuColors.textPrimary,
                  ),
                ),
                Text(
                  '@studybuddy_user',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: StuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.share_outlined,
              color: StuColors.textSecondary,
            ),
            onPressed: () {
              // Share functionality placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Builds the OVERVIEW section with pill-shaped stat buttons.
  Widget _buildOverviewSection(BuildContext context, int points, int streak) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OVERVIEW',
            style: theme.textTheme.titleMedium?.copyWith(
              color: StuColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          // Pill stat buttons in a wrap layout
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildStatPill('$streak ${streak == 1 ? 'DAY' : 'DAYS'} STREAK'),
              _buildStatPill('$points ${points == 1 ? 'POINT' : 'POINTS'}'),
              _buildStatPill('0 ROSETTES'),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a pill-shaped stat button.
  Widget _buildStatPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5), // Light grey
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: StuColors.textPrimary,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Builds the detailed stats card.
  Widget _buildStatsCard(BuildContext context, UserStats stats) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        color: const Color(0xFFF9F9F9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Study Statistics',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                context,
                'Total Sessions',
                '${stats.totalSessions}',
                Icons.quiz_outlined,
              ),
              const Divider(height: 24),
              _buildStatRow(
                context,
                'Questions Answered',
                '${stats.totalQuestionsAnswered}',
                Icons.help_outline,
              ),
              const Divider(height: 24),
              _buildStatRow(
                context,
                'Accuracy',
                '${stats.overallAccuracyPercent}%',
                Icons.check_circle_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: StuColors.primary,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: theme.textTheme.bodyMedium,
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: StuColors.primary,
          ),
        ),
      ],
    );
  }

  /// Builds the session history section.
  Widget _buildSessionHistory(
    BuildContext context,
    List<SessionRecord> sessions,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: const Color(0xFFF9F9F9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Sessions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...sessions.take(5).map(
                        (session) => _buildSessionItem(context, session),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionItem(BuildContext context, SessionRecord session) {
    final theme = Theme.of(context);
    final isGoodScore = session.accuracyPercent >= 80;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isGoodScore ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: isGoodScore ? StuColors.success : StuColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiz Session',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  _formatDate(session.completedAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: StuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isGoodScore
                  ? StuColors.success.withValues(alpha: 0.1)
                  : const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${session.correctAnswers}/${session.totalQuestions}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isGoodScore ? StuColors.success : StuColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Today';
    if (dateOnly == today.subtract(const Duration(days: 1))) return 'Yesterday';

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
