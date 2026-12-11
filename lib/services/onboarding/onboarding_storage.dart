import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether the user already saw the onboarding screens,
/// so they only appear on the first launch.
///
/// Needs:  flutter pub add shared_preferences
class OnboardingStorage {
  static const String _key = 'onboarding_seen';

  static Future<bool> hasSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// For testing: call once (e.g. from a debug button) to see it again.
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
