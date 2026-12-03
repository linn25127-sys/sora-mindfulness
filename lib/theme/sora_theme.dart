import 'package:material_ui/material_ui.dart';

/// 60-30-10 Editorial Color System
/// Dark (Nocturne): 60% Obsidian Slate, 30% Smoked Nocturne, 10% Champagne Sand
/// Light (Paper):   60% Warm Ivory,     30% Soft Limestone,  10% Burnished Sand
class SoraPalette {
  // Dark — Nocturne Obsidian
  static const darkBg = Color(0xFF0A0D12);
  static const darkSurface = Color(0xFF121720);
  static const darkSurfaceElevated = Color(0xFF1A212E);
  static const darkHairline = Color(0x14FFFFFF);
  static const darkAccent = Color(0xFFE5C19B); // Warm Champagne Sand
  static const darkAccentSoft = Color(0x22E5C19B);
  static const darkSecondary = Color(0xFF8FA8D6); // Serene Moonlight Blue
  static const darkText = Color(0xFFF3F4F6);
  static const darkTextMuted = Color(0xFF8A93A2);

  // Light — Editorial Ivory Paper
  static const lightBg = Color(0xFFFAF8F4);
  static const lightSurface = Color(0xFFF1EDE6);
  static const lightSurfaceElevated = Color(0xFFFFFFFF);
  static const lightHairline = Color(0x12161618);
  static const lightAccent = Color(0xFF9E6E43); // Burnished Warm Sand
  static const lightAccentSoft = Color(0x1A9E6E43);
  static const lightSecondary = Color(0xFF4B6287); // Muted Dusk Slate
  static const lightText = Color(0xFF151619);
  static const lightTextMuted = Color(0xFF6B6E75);
}

class SoraTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: SoraPalette.darkAccent,
      onPrimary: const Color(0xFF14110D),
      primaryContainer: SoraPalette.darkAccentSoft,
      onPrimaryContainer: SoraPalette.darkAccent,
      secondary: SoraPalette.darkSecondary,
      onSecondary: const Color(0xFF0D131F),
      surface: SoraPalette.darkSurface,
      onSurface: SoraPalette.darkText,
      surfaceContainerHighest: SoraPalette.darkSurfaceElevated,
      outlineVariant: SoraPalette.darkHairline,
    );
    return _build(
      scheme,
      SoraPalette.darkBg,
      SoraPalette.darkText,
      SoraPalette.darkTextMuted,
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.light(
      primary: SoraPalette.lightAccent,
      onPrimary: Colors.white,
      primaryContainer: SoraPalette.lightAccentSoft,
      onPrimaryContainer: SoraPalette.lightAccent,
      secondary: SoraPalette.lightSecondary,
      onSecondary: Colors.white,
      surface: SoraPalette.lightSurface,
      onSurface: SoraPalette.lightText,
      surfaceContainerHighest: SoraPalette.lightSurfaceElevated,
      outlineVariant: SoraPalette.lightHairline,
    );
    return _build(
      scheme,
      SoraPalette.lightBg,
      SoraPalette.lightText,
      SoraPalette.lightTextMuted,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    Color scaffoldBg,
    Color textColor,
    Color mutedColor,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: scheme.outlineVariant,
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w300,
          letterSpacing: -1.1,
          color: textColor,
          height: 1.12,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.7,
          color: textColor,
          height: 1.16,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.3,
          color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.1,
          color: textColor,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: textColor,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: mutedColor,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: textColor,
        ),
      ),
    );
  }
}
