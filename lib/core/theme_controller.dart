import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the chosen mode (System / Light / Dark) and remembers it.
/// ValueNotifier = when .value changes, everything listening rebuilds.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  static const _key = 'themeMode';

  /// Read the saved choice when the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key); // "system", "light" or "dark"
    value = ThemeMode.values.firstWhere(
          (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  /// Change the mode and save it.
  Future<void> setMode(ThemeMode mode) async {
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

/// One shared controller for the whole app.
final themeController = ThemeController();