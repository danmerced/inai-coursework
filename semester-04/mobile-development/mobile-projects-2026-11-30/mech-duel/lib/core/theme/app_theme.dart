import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color bgDark = Color(0xFF070B14);
  static const Color playerBlue = Color(0xFF00E5FF);
  static const Color playerBlueDark = Color(0xFF0066CC);
  static const Color enemyRed = Color(0xFFFF2A55);
  static const Color enemyRedDark = Color(0xFF990022);
  static const Color energyGold = Color(0xFFFFD600);
  static const Color healGreen = Color(0xFF00E676);
  static const Color surfaceGlass = Color(0x88101828);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: playerBlue,
        secondary: enemyRed,
        surface: Color(0xFF101828),
      ),
      fontFamily: 'Roboto',
      useMaterial3: true,
    );
  }
}
