import 'package:material_ui/material_ui.dart';

class SoraColors {
  // Light organic palette (Warm Alabaster + Sage + Terracotta)
  static const lightBg = Color(0xFFF7F5F0);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceMuted = Color(0xFFEEECE5);
  static const lightPrimary = Color(0xFF4F6F5E);
  static const lightPrimarySoft = Color(0xFFE3ECE7);
  static const lightAccent = Color(0xFFC47D5B);
  static const lightText = Color(0xFF1E2421);
  static const lightTextMuted = Color(0xFF66706A);

  // Dark organic palette (Deep Forest Night + Muted Sage + Warm Sand)
  static const darkBg = Color(0xFF0F1512);
  static const darkSurface = Color(0xFF18211D);
  static const darkSurfaceMuted = Color(0xFF212D27);
  static const darkPrimary = Color(0xFF88AE99);
  static const darkPrimarySoft = Color(0xFF22332A);
  static const darkAccent = Color(0xFFD99A78);
  static const darkText = Color(0xFFE9EEEB);
  static const darkTextMuted = Color(0xFF96A39C);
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
      surfaceContainerHighest: SoraColors.lightSurfaceMuted,
      outlineVariant: const Color(0xFFE2DFD7),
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
      onPrimary: const Color(0xFF0D1712),
      primaryContainer: SoraColors.darkPrimarySoft,
      onPrimaryContainer: SoraColors.darkPrimary,
      secondary: SoraColors.darkAccent,
      onSecondary: const Color(0xFF1A110C),
      surface: SoraColors.darkSurface,
      onSurface: SoraColors.darkText,
      surfaceContainerHighest: SoraColors.darkSurfaceMuted,
      outlineVariant: const Color(0xFF2A3831),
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
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          color: textColor,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: textColor, height: 1.5),
        bodyMedium: TextStyle(fontSize: 14, color: mutedColor, height: 1.45),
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
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.primary : mutedColor,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.primary : mutedColor,
          );
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        trackHeight: 4,
      ),
    );
  }
}
