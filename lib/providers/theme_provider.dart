import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themeKey = 'isDarkMode';

  bool _isDarkMode = false;

  ThemeProvider() {
    _loadTheme();
  }

  // =========================
  // LOAD SAVED THEME
  // =========================
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners();
  }

  // =========================
  // TOGGLE THEME
  // =========================
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    notifyListeners();
  }

  // =========================
  // ✅ THIS FIXES YOUR ERROR
  // =========================
  ThemeData get currentTheme {
    return _isDarkMode ? ThemeData.dark() : ThemeData.light();
  }

  // (Optional but useful)
  bool get isDarkMode => _isDarkMode;
}
