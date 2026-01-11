import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/theme/stu_colors.dart';
import '../../../../shared/widgets/stu_loading.dart';
import '../../domain/models/study_set.dart';
import '../providers/study_set_providers.dart';
import '../widgets/study_set_card.dart';

/// Home screen displaying the list of study sets.
///
/// This is the main landing screen of the app, accessible via the Home tab.
/// Shows all study sets with their titles and item counts.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studySetsAsync = ref.watch(studySetListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyBuddy'),
        centerTitle: true,
      ),
      body: studySetsAsync.when(
        loading: () => const StuLoading(message: 'Loading study sets...'),
        error: (error, stack) => _buildErrorState(context, error, ref),
        data: (studySets) {
          if (studySets.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildStudySetsList(studySets);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/study-sets/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo in empty state
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: StuColors.primary.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/icon/app_icon_source.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: StuColors.primary,
                    child: const Icon(Icons.pets, color: Colors.white, size: 60),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Create your first study set',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to get started',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudySetsList(List<StudySet> studySets) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: studySets.length,
      itemBuilder: (context, index) {
        final studySet = studySets[index];
        return StudySetCard(
          studySet: studySet,
          onTap: () {
            context.push('/study-sets/${studySet.id}');
          },
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, Object error, WidgetRef ref) {
    final theme = Theme.of(context);
    // For debugging - show actual error in debug mode
    final errorMessage = error.toString();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
              semanticLabel: 'Error',
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load your study sets. Please try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            // Show error details in debug builds
            if (const bool.fromEnvironment('dart.vm.product') == false) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMessage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                    fontFamily: 'monospace',
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => ref.invalidate(studySetListProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
