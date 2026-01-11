// Gamification feature barrel export.
//
// Provides all gamification-related exports including:
// - Domain models (UserProgress, SessionRecord, UserStats)
// - Repository (GamificationRepository)
// - Use cases (RecordQuizResult, UpdateStreak, CalculateStats)
// - Providers (userProgressProvider, pointsProvider, streakProvider, etc.)

// Domain models
export 'domain/models/models.dart';

// Repository
export 'data/repositories/gamification_repository.dart';

// Use cases
export 'domain/use_cases/record_quiz_result.dart';
export 'domain/use_cases/update_streak.dart';
export 'domain/use_cases/calculate_stats.dart';

// Providers
export 'presentation/providers/gamification_providers.dart';
