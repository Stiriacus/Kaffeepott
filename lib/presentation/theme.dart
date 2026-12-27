import 'package:material_ui/material_ui.dart';

/// Farbwelt aus den Mockups: Creme-Hintergrund, Kupfer als Akzent,
/// Rostrot für negative Guthaben.
abstract final class KColors {
  static const background = Color(0xFFF3ECE2);
  static const surface = Color(0xFFFBF7F1);
  static const sidebar = Color(0xFFF7F1E8);
  static const border = Color(0xFFE3D6C6);
  static const copper = Color(0xFFB85C38);
  static const copperLight = Color(0xFFF3DED2);
  static const text = Color(0xFF2B211C);
  static const muted = Color(0xFF7A6A5E);
  static const negative = Color(0xFFA23B2A);
  static const positive = Color(0xFF3E7D4A);
  static const warning = Color(0xFFFBE7DF);
  static const avatar = Color(0xFFEFDDD0);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KColors.copper,
    primary: KColors.copper,
    onPrimary: Colors.white,
    surface: KColors.surface,
    onSurface: KColors.text,
    error: KColors.negative,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: KColors.background,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: KColors.text, fontSize: 26),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: KColors.text),
      bodyMedium: TextStyle(color: KColors.text),
      bodySmall: TextStyle(color: KColors.muted),
    ),
    cardTheme: CardThemeData(
      color: KColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: KColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: KColors.copper,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 44),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: KColors.text,
        backgroundColor: Colors.white,
        minimumSize: const Size(48, 44),
        side: const BorderSide(color: KColors.border),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: KColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: KColors.border),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: KColors.surface,
      selectedColor: KColors.copperLight,
      side: const BorderSide(color: KColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF8A4A2F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      actionTextColor: Colors.white,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: KColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerColor: KColors.border,
  );
}
