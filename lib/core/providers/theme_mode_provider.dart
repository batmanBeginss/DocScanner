import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark, system }

class ThemeModeProvider extends ChangeNotifier {
  ThemeModeProvider(this._prefs) {
    final saved = _prefs.getString(_key);
    _mode = AppThemeMode.values.firstWhere(
          (m) => m.name == saved,
      orElse: () => AppThemeMode.dark, // app has been dark-only until now
    );
  }

  static const _key = 'theme_mode';

  final SharedPreferences _prefs;
  late AppThemeMode _mode;

  AppThemeMode get mode => _mode;

  ThemeMode get flutterThemeMode {
    switch (_mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  Future<void> setMode(AppThemeMode mode) async {
    _mode = mode;
    await _prefs.setString(_key, mode.name);
    notifyListeners();
  }
}