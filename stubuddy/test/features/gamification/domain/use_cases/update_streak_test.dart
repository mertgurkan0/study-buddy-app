import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/gamification/domain/use_cases/update_streak.dart';

void main() {
  group('UpdateStreak', () {
    group('calculateStreak', () {
      test('returns 1 for first time studying (null lastStudyDate)', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 0,
          lastStudyDate: null,
          now: DateTime(2024, 1, 15, 10, 0),
        );

        expect(result, equals(1));
      });

      test('returns same streak for studying same day', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 5,
          lastStudyDate: DateTime(2024, 1, 15, 8, 0), // Earlier today
          now: DateTime(2024, 1, 15, 18, 0), // Same day
        );

        expect(result, equals(5));
      });

      test('increments streak for consecutive day', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 3,
          lastStudyDate: DateTime(2024, 1, 14, 20, 0), // Yesterday
          now: DateTime(2024, 1, 15, 10, 0), // Today
        );

        expect(result, equals(4));
      });

      test('resets streak for missed day', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 10,
          lastStudyDate: DateTime(2024, 1, 13, 10, 0), // 2 days ago
          now: DateTime(2024, 1, 15, 10, 0), // Today
        );

        expect(result, equals(1));
      });

      test('resets streak for multiple missed days', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 7,
          lastStudyDate: DateTime(2024, 1, 10, 10, 0), // 5 days ago
          now: DateTime(2024, 1, 15, 10, 0),
        );

        expect(result, equals(1));
      });

      test('handles month boundary correctly', () {
        // January 31 -> February 1
        final result = UpdateStreak.calculateStreak(
          currentStreak: 5,
          lastStudyDate: DateTime(2024, 1, 31, 10, 0),
          now: DateTime(2024, 2, 1, 10, 0),
        );

        expect(result, equals(6));
      });

      test('handles year boundary correctly', () {
        // December 31 -> January 1
        final result = UpdateStreak.calculateStreak(
          currentStreak: 10,
          lastStudyDate: DateTime(2023, 12, 31, 10, 0),
          now: DateTime(2024, 1, 1, 10, 0),
        );

        expect(result, equals(11));
      });

      test('treats late night and early morning as same day', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 3,
          lastStudyDate: DateTime(2024, 1, 15, 23, 59),
          now: DateTime(2024, 1, 15, 0, 1),
        );

        // Same day (Jan 15), should keep streak
        expect(result, equals(3));
      });

      test('midnight boundary - study at 11:59 PM and 12:01 AM next day', () {
        final result = UpdateStreak.calculateStreak(
          currentStreak: 3,
          lastStudyDate: DateTime(2024, 1, 15, 23, 59),
          now: DateTime(2024, 1, 16, 0, 1),
        );

        // Next day, should increment
        expect(result, equals(4));
      });
    });
  });
}
