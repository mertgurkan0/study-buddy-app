import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key for storing onboarding completion status.
const _onboardingCompletedKey = 'onboarding_completed';

/// Provider for SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Provider for checking if onboarding has been completed.
final onboardingCompletedProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(_onboardingCompletedKey) ?? false;
});

/// Provider for managing onboarding completion state.
final onboardingNotifierProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

/// Notifier for managing onboarding state.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  /// Marks onboarding as completed.
  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_onboardingCompletedKey, true);
    state = true;
  }

  /// Resets onboarding (for testing).
  Future<void> resetOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_onboardingCompletedKey, false);
    state = false;
  }
}
