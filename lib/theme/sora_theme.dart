import 'package:material_ui/material_ui.dart';

/// Swiss Monochrome Minimal Design System (92% Pure Neutrals / 6% Depth / 2% Cerulean)
/// Modeled on Apple Health / Stoic / iOS HIG precision — zero AI gradients or muddy pastels.
class SoraPalette {
  // Light — Cool Alabaster & Pure White
  static const lightBg = Color(0xFFF5F5F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceSubtle = Color(0xFFEBEBF0);
  static const lightInk = Color(0xFF1D1D1F);
  static const lightInkMuted = Color(0xFF6E6E73);
  static const lightHairline = Color(0x14000000);
  static const lightAccent = Color(0xFF0066CC);
  static const lightAccentSoft = Color(0x140066CC);

  // Dark — True OLED Black & Carbon Elevation
  static const darkBg = Color(0xFF000000);
  static const darkSurface = Color(0xFF161618);
  static const darkSurfaceSubtle = Color(0xFF242426);
  static const darkInk = Color(0xFFF5F5F7);
  static const darkInkMuted = Color(0xFF8E8E93);
  static const darkHairline = Color(0x1AFFFFFF);
  static const darkAccent = Color(0xFF0A84FF);
  static const darkAccentSoft = Color(0x220A84FF);
}

class SoraTheme {
  static ThemeData light() {
    final scheme = ColorScheme.light(
      primary: SoraPalette.lightAccent,
      onPrimary: Colors.white,
      primaryContainer: SoraPalette.lightAccentSoft,
      onPrimaryContainer: SoraPalette.lightAccent,
      secondary: SoraPalette.lightInk,
      onSecondary: Colors.white,
      surface: SoraPalette.lightSurface,
      onSurface: SoraPalette.lightInk,
      surfaceContainerHighest: SoraPalette.lightSurfaceSubtle,
      outlineVariant: SoraPalette.lightHairline,
    );
    return _build(
      scheme,
      SoraPalette.lightBg,
      SoraPalette.lightInk,
      SoraPalette.lightInkMuted,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: SoraPalette.darkAccent,
      onPrimary: Colors.white,
      primaryContainer: SoraPalette.darkAccentSoft,
      onPrimaryContainer: SoraPalette.darkAccent,
      secondary: SoraPalette.darkInk,
      onSecondary: Colors.black,
      surface: SoraPalette.darkSurface,
      onSurface: SoraPalette.darkInk,
      surfaceContainerHighest: SoraPalette.darkSurfaceSubtle,
      outlineVariant: SoraPalette.darkHairline,
    );
    return _build(
      scheme,
      SoraPalette.darkBg,
      SoraPalette.darkInk,
      SoraPalette.darkInkMuted,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    Color scaffoldBg,
    Color ink,
    Color muted,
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
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          color: ink,
          height: 1.1,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.7,
          color: ink,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
          color: ink,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: muted,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: ink,
        ),
      ),
    );
  }
}
