import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  MaterialColor _accentColor = Colors.indigo;

  ThemeMode get themeMode => _themeMode;
  MaterialColor get accentColor => _accentColor;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final modeStr = prefs.getString('themeMode');
    final colorVal = prefs.getInt('accentColor');
    if (modeStr != null) {
      _themeMode = ThemeMode.values.firstWhere((m) => m.toString() == modeStr, orElse: () => ThemeMode.system);
    }
    if (colorVal != null) {
      final found = Colors.primaries.firstWhere((c) => c.value == colorVal, orElse: () => Colors.indigo);
      _accentColor = found;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('themeMode', mode.toString());
  }

  Future<void> setAccentColor(MaterialColor color) async {
    _accentColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('accentColor', color.value);
  }
}
