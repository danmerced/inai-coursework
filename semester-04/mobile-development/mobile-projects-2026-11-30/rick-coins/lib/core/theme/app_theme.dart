import 'package:flutter/material.dart';

class RickColors {
  RickColors._();

  static const Color portalGreen = Color(0xFF39FF14);
  static const Color portalLime = Color(0xFF97CE4C);
  static const Color rickCyan = Color(0xFF00E5FF);
  static const Color mortyYellow = Color(0xFFFFD600);
  static const Color cosmicPurple = Color(0xFFB388FF);
  static const Color dangerRed = Color(0xFFFF3B5C);

  static const Color darkBg = Color(0xFF090E13);
  static const Color darkSurface = Color(0xFF111921);
  static const Color darkSurfaceHigh = Color(0xFF192430);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: RickColors.portalLime,
      brightness: Brightness.dark,
    );

    final colorScheme = base.copyWith(
      primary: RickColors.portalGreen,
      onPrimary: const Color(0xFF041A02),
      primaryContainer: const Color(0xFF123610),
      onPrimaryContainer: const Color(0xFFB8FFA8),
      secondary: RickColors.rickCyan,
      onSecondary: const Color(0xFF002026),
      secondaryContainer: const Color(0xFF0B323B),
      onSecondaryContainer: const Color(0xFFA6F2FF),
      tertiary: RickColors.mortyYellow,
      onTertiary: const Color(0xFF261E00),
      error: RickColors.dangerRed,
      surface: RickColors.darkBg,
      surfaceContainerLow: RickColors.darkSurface,
      surfaceContainerHigh: RickColors.darkSurfaceHigh,
      outlineVariant: const Color(0xFF243442),
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1B8A2D),
      brightness: Brightness.light,
    );

    final colorScheme = base.copyWith(
      primary: const Color(0xFF138A24),
      secondary: const Color(0xFF008394),
      tertiary: const Color(0xFFD99B00),
      error: const Color(0xFFD92647),
      surface: const Color(0xFFF4F8F5),
      surfaceContainerLow: Colors.white,
      surfaceContainerHigh: const Color(0xFFE7F0EA),
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.65 : 0.45),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.16),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
