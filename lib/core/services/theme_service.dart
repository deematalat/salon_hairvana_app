import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

class ThemeService {
  static const String _themeModeKey = 'theme_mode';
  static const String _darkModeKey = 'dark_mode_enabled'; // Legacy key for backward compatibility

  // Save theme mode preference
  static Future<void> saveThemeMode(AppThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, themeMode.name);
  }

  // Load theme mode preference
  static Future<AppThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeString = prefs.getString(_themeModeKey);
    
    if (themeModeString != null) {
      return AppThemeMode.values.firstWhere(
        (mode) => mode.name == themeModeString,
        orElse: () => AppThemeMode.system,
      );
    }
    
    // Legacy support: check old dark mode key
    final legacyDarkMode = prefs.getBool(_darkModeKey);
    if (legacyDarkMode != null) {
      // Migrate old preference to new system
      final newMode = legacyDarkMode ? AppThemeMode.dark : AppThemeMode.light;
      await saveThemeMode(newMode);
      await prefs.remove(_darkModeKey); // Clean up old key
      return newMode;
    }
    
    return AppThemeMode.system; // Default to system
  }

  // Check if system is in dark mode
  static bool isSystemDarkMode(BuildContext context) {
    return MediaQuery.of(context).platformBrightness == Brightness.dark;
  }

  // Get effective theme mode (system resolves to light/dark)
  static AppThemeMode getEffectiveThemeMode(AppThemeMode themeMode, BuildContext context) {
    if (themeMode == AppThemeMode.system) {
      return isSystemDarkMode(context) ? AppThemeMode.dark : AppThemeMode.light;
    }
    return themeMode;
  }

  // Check if dark mode should be enabled
  static bool shouldUseDarkMode(AppThemeMode themeMode, BuildContext context) {
    return getEffectiveThemeMode(themeMode, context) == AppThemeMode.dark;
  }

  // Legacy methods for backward compatibility
  static Future<void> saveDarkModePreference(bool isDarkMode) async {
    await saveThemeMode(isDarkMode ? AppThemeMode.dark : AppThemeMode.light);
  }

  static Future<bool> loadDarkModePreference() async {
    final themeMode = await loadThemeMode();
    return themeMode == AppThemeMode.dark;
  }
} 