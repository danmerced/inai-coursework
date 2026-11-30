import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _adaptToCoverArt = true;

  ThemeMode get themeMode => _themeMode;
  bool get adaptToCoverArt => _adaptToCoverArt;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setAdaptToCoverArt(bool value) {
    if (_adaptToCoverArt == value) return;
    _adaptToCoverArt = value;
    notifyListeners();
  }
}
