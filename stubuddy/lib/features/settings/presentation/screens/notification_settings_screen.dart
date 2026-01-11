import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/study_reminder_service.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';

/// Keys for notification preferences.
const _reminderEnabledKey = 'study_reminder_enabled';
const _reminderHourKey = 'study_reminder_hour';
const _reminderMinuteKey = 'study_reminder_minute';

/// Provider for notification preferences.
final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(
  NotificationPrefsNotifier.new,
);

/// Notification preferences state.
class NotificationPrefs {
  const NotificationPrefs({
    this.reminderEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
  });

  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  TimeOfDay get reminderTime => TimeOfDay(hour: reminderHour, minute: reminderMinute);

  NotificationPrefs copyWith({
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return NotificationPrefs(
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}

/// Notifier for notification preferences.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  @override
  NotificationPrefs build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return NotificationPrefs(
      reminderEnabled: prefs.getBool(_reminderEnabledKey) ?? false,
      reminderHour: prefs.getInt(_reminderHourKey) ?? 19,
      reminderMinute: prefs.getInt(_reminderMinuteKey) ?? 0,
    );
  }

  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_reminderEnabledKey, enabled);
    state = state.copyWith(reminderEnabled: enabled);

    // Update notifications
    await _updateNotifications();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_reminderHourKey, time.hour);
    await prefs.setInt(_reminderMinuteKey, time.minute);
    state = state.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );

    // Update notifications if enabled
    if (state.reminderEnabled) {
      await _updateNotifications();
    }
  }

  Future<void> _updateNotifications() async {
    final reminderService = ref.read(studyReminderServiceProvider);
    final streakAsync = ref.read(streakProvider);

    final currentStreak = streakAsync.maybeWhen(
      data: (streak) => streak,
      orElse: () => 0,
    );

    await reminderService.updateNotifications(
      prefs: state,
      currentStreak: currentStreak,
    );
  }
}

/// Screen for configuring notification preferences.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _permissionsRequested = false;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    final reminderService = ref.read(studyReminderServiceProvider);
    await reminderService.initialize();
  }

  Future<void> _handleEnableReminders(bool enabled) async {
    if (enabled && !_permissionsRequested) {
      final reminderService = ref.read(studyReminderServiceProvider);
      final granted = await reminderService.requestPermissions();

      setState(() => _permissionsRequested = true);

      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable notifications in system settings'),
          ),
        );
        return;
      }
    }

    await ref.read(notificationPrefsProvider.notifier).setReminderEnabled(enabled);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefs = ref.watch(notificationPrefsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Reminders'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Enable/disable reminder
          SwitchListTile(
            secondary: Icon(
              prefs.reminderEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              color: prefs.reminderEnabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            title: const Text('Daily Study Reminder'),
            subtitle: Text(
              prefs.reminderEnabled
                  ? 'Get reminded to study every day'
                  : 'Reminders are disabled',
            ),
            value: prefs.reminderEnabled,
            onChanged: _handleEnableReminders,
          ),
          const Divider(),
          // Reminder time picker
          ListTile(
            enabled: prefs.reminderEnabled,
            leading: Icon(
              Icons.access_time,
              color: prefs.reminderEnabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            title: const Text('Reminder Time'),
            subtitle: Text(
              _formatTime(prefs.reminderTime),
              style: TextStyle(
                color: prefs.reminderEnabled
                    ? null
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: prefs.reminderEnabled
                ? const Icon(Icons.chevron_right)
                : null,
            onTap: prefs.reminderEnabled
                ? () => _selectTime(context, prefs.reminderTime)
                : null,
          ),
          const SizedBox(height: 24),
          // Info card
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'About Reminders',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Daily study reminders help you build a consistent '
                      'study habit and maintain your streak. Set a time that '
                      'works best for your schedule!',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // What you'll receive
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What you\'ll receive:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildReminderType(
                      context,
                      Icons.local_fire_department,
                      'Streak Reminders',
                      "Don't break your streak! notifications",
                    ),
                    const SizedBox(height: 8),
                    _buildReminderType(
                      context,
                      Icons.quiz,
                      'Study Prompts',
                      'Time for a quick quiz? encouragements',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderType(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _selectTime(BuildContext context, TimeOfDay currentTime) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: currentTime,
      helpText: 'Select reminder time',
    );

    if (selectedTime != null) {
      await ref.read(notificationPrefsProvider.notifier).setReminderTime(selectedTime);
    }
  }
}
