import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _preferenceKey = 'app_dark_mode';

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  Future<void> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      _isDarkMode = preferences.getBool(_preferenceKey) ?? false;
      AuthTheme.setDarkMode(_isDarkMode);
      notifyListeners();
    } catch (error) {
      debugPrint('Could not load theme preference: $error');
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_isDarkMode == enabled) return;

    _isDarkMode = enabled;
    AuthTheme.setDarkMode(enabled);
    notifyListeners();

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_preferenceKey, enabled);
    } catch (error) {
      debugPrint('Could not save theme preference: $error');
    }
  }
}
