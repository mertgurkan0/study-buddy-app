import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding/presentation/providers/onboarding_providers.dart';
import '../../features/settings/presentation/screens/notification_settings_screen.dart';
import 'notification_service.dart';

/// Provider for the study reminder service.
final studyReminderServiceProvider = Provider<StudyReminderService>((ref) {
  final notificationService = ref.watch(notificationServiceProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return StudyReminderService(
    notificationService: notificationService,
    prefs: prefs,
  );
});

/// Keys for study reminder preferences.
const _lastStudyDateKey = 'last_study_date_for_notification';

/// Service for managing study reminders and streak notifications.
///
/// Handles scheduling and canceling notifications based on user preferences
/// and study activity.
class StudyReminderService {
  StudyReminderService({
    required NotificationService notificationService,
    required SharedPreferences prefs,
  })  : _notificationService = notificationService,
        _prefs = prefs;

  final NotificationService _notificationService;
  final SharedPreferences _prefs;

  /// Initializes the reminder service.
  ///
  /// Should be called when the app starts.
  Future<void> initialize() async {
    await _notificationService.initialize();
  }

  /// Records that the user studied today.
  ///
  /// This is used to determine if streak reminder should fire.
  Future<void> recordStudySession() async {
    final today = DateTime.now();
    final dateString = '${today.year}-${today.month}-${today.day}';
    await _prefs.setString(_lastStudyDateKey, dateString);
  }

  /// Checks if the user has studied today.
  bool hasStudiedToday() {
    final lastStudyDate = _prefs.getString(_lastStudyDateKey);
    if (lastStudyDate == null) return false;

    final today = DateTime.now();
    final todayString = '${today.year}-${today.month}-${today.day}';
    return lastStudyDate == todayString;
  }

  /// Schedules the streak reminder notification.
  ///
  /// [streak] - Current streak count to include in the message
  /// [hour] - Hour to send reminder (0-23)
  /// [minute] - Minute to send reminder (0-59)
  Future<void> scheduleStreakReminder({
    required int streak,
    required int hour,
    required int minute,
  }) async {
    String title;
    String body;

    if (streak > 0) {
      title = "Don't break your streak!";
      body = "You're on a $streak-day streak! Keep it going with a quick quiz.";
    } else {
      title = 'Start your study streak!';
      body = 'Take a quiz today to begin building your streak.';
    }

    await _notificationService.scheduleDailyNotification(
      id: NotificationIds.streakReminder,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
    );
  }

  /// Schedules the study prompt notification.
  ///
  /// [hour] - Hour to send prompt (0-23)
  /// [minute] - Minute to send prompt (0-59)
  Future<void> scheduleStudyPrompt({
    required int hour,
    required int minute,
  }) async {
    await _notificationService.scheduleDailyNotification(
      id: NotificationIds.studyPrompt,
      title: 'Time for a quick quiz?',
      body: 'A few minutes of practice can make a big difference!',
      hour: hour,
      minute: minute,
    );
  }

  /// Cancels the streak reminder notification.
  Future<void> cancelStreakReminder() async {
    await _notificationService.cancelNotification(NotificationIds.streakReminder);
  }

  /// Cancels the study prompt notification.
  Future<void> cancelStudyPrompt() async {
    await _notificationService.cancelNotification(NotificationIds.studyPrompt);
  }

  /// Cancels all study-related notifications.
  Future<void> cancelAllReminders() async {
    await _notificationService.cancelAll();
  }

  /// Updates notifications based on current preferences.
  ///
  /// [prefs] - Current notification preferences
  /// [currentStreak] - Current study streak for personalized messages
  Future<void> updateNotifications({
    required NotificationPrefs prefs,
    required int currentStreak,
  }) async {
    if (prefs.reminderEnabled) {
      // Schedule both reminders at the user's preferred time
      await scheduleStreakReminder(
        streak: currentStreak,
        hour: prefs.reminderHour,
        minute: prefs.reminderMinute,
      );
      await scheduleStudyPrompt(
        hour: prefs.reminderHour,
        minute: prefs.reminderMinute,
      );
    } else {
      // Cancel all reminders when disabled
      await cancelAllReminders();
    }
  }

  /// Requests notification permissions from the user.
  Future<bool> requestPermissions() async {
    return _notificationService.requestPermissions();
  }
}
