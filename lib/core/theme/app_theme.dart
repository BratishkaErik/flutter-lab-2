import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const Duration motionDuration = Duration(milliseconds: 180);
  static const Curve motionCurve = Curves.easeOutCubic;

  static const _lightSurface = Color(0xFFF7F9FB);
  static const _lightCard = Color(0xFFFFFFFF);
  static const _lightDivider = Color(0xFFE2E8F0);
  static const _lightPrimary = Color(0xFF0B3C5D);
  static const _lightAccent = Color(0xFFE86A33);
  static const _lightOnSurface = Color(0xFF0F2537);
  static const _lightMuted = Color(0xFF5A6D7E);

  static const _darkBackground = Color(0xFF081826);
  static const _darkSurface = Color(0xFF102638);
  static const _darkDivider = Color(0xFF1E3A52);
  static const _darkPrimary = Color(0xFF5CB8E4);
  static const _darkAccent = Color(0xFFF07E4A);
  static const _darkOnSurface = Color(0xFFE6F1F8);
  static const _darkMuted = Color(0xFF98B1C4);

  static const TextStyle tabularStyle = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData get light => _build(
    brightness: Brightness.light,
    scaffoldBackground: _lightSurface,
    cardColor: _lightCard,
    dividerColor: _lightDivider,
    primary: _lightPrimary,
    accent: _lightAccent,
    onSurface: _lightOnSurface,
    muted: _lightMuted,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scaffoldBackground: _darkBackground,
    cardColor: _darkSurface,
    dividerColor: _darkDivider,
    primary: _darkPrimary,
    accent: _darkAccent,
    onSurface: _darkOnSurface,
    muted: _darkMuted,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color dividerColor,
    required Color primary,
    required Color accent,
    required Color onSurface,
    required Color muted,
  }) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? _darkBackground : Colors.white,
      secondary: accent,
      onSecondary: Colors.white,
      error: isDark ? const Color(0xFFF87171) : const Color(0xFFC53030),
      onError: Colors.white,
      surface: cardColor,
      onSurface: onSurface,
      surfaceContainerHighest: scaffoldBackground,
      outline: dividerColor,
      outlineVariant: dividerColor,
      onSurfaceVariant: muted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      dividerColor: dividerColor,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: dividerColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: primary.withValues(alpha: isDark ? 0.28 : 0.14),
        side: BorderSide(color: dividerColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: TextStyle(fontSize: 13, color: onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: primary.withValues(alpha: isDark ? 0.25 : 0.12),
        elevation: 0,
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: onSurface, height: 1.4),
        bodySmall: TextStyle(fontSize: 12, color: muted, height: 1.35),
      ),
    );
  }
}
