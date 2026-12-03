import 'package:material_ui/material_ui.dart';

class SoraColors {
  // Light organic editorial palette (Warm Alabaster + Deep Sage + Terracotta)
  static const lightBg = Color(0xFFF6F4EE);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceSoft = Color(0xFFEDEAE1);
  static const lightPrimary = Color(0xFF3F6251);
  static const lightPrimarySoft = Color(0xFFDCE8E1);
  static const lightAccent = Color(0xFFC47A57);
  static const lightText = Color(0xFF1A211D);
  static const lightTextMuted = Color(0xFF66706A);

  // Dark organic night palette (Deep Pine Night + Muted Sage + Warm Sand)
  static const darkBg = Color(0xFF0C120F);
  static const darkSurface = Color(0xFF141E19);
  static const darkSurfaceSoft = Color(0xFF1D2A24);
  static const darkPrimary = Color(0xFF8BB39D);
  static const darkPrimarySoft = Color(0xFF1E3128);
  static const darkAccent = Color(0xFFDC9B77);
  static const darkText = Color(0xFFECF1EE);
  static const darkTextMuted = Color(0xFF91A098);
}

class SoraTheme {
  static ThemeData light() {
    final scheme = ColorScheme.light(
      primary: SoraColors.lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: SoraColors.lightPrimarySoft,
      onPrimaryContainer: SoraColors.lightPrimary,
      secondary: SoraColors.lightAccent,
      onSecondary: Colors.white,
      surface: SoraColors.lightSurface,
      onSurface: SoraColors.lightText,
      surfaceContainerHighest: SoraColors.lightSurfaceSoft,
      outlineVariant: const Color(0xFFE4E0D6),
    );
    return _base(
      scheme,
      SoraColors.lightBg,
      SoraColors.lightText,
      SoraColors.lightTextMuted,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: SoraColors.darkPrimary,
      onPrimary: const Color(0xFF0B1510),
      primaryContainer: SoraColors.darkPrimarySoft,
      onPrimaryContainer: SoraColors.darkPrimary,
      secondary: SoraColors.darkAccent,
      onSecondary: const Color(0xFF1A100A),
      surface: SoraColors.darkSurface,
      onSurface: SoraColors.darkText,
      surfaceContainerHighest: SoraColors.darkSurfaceSoft,
      outlineVariant: const Color(0xFF25342C),
    );
    return _base(
      scheme,
      SoraColors.darkBg,
      SoraColors.darkText,
      SoraColors.darkTextMuted,
    );
  }

  static ThemeData _base(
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
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.7,
          color: textColor,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: textColor,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: textColor, height: 1.5),
        bodyMedium: TextStyle(fontSize: 13.5, color: mutedColor, height: 1.45),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: textColor,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}
