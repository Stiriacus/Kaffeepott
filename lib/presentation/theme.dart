import 'package:material_ui/material_ui.dart';

/// Farbwelt aus den Mockups: Creme-Hintergrund, Kupfer als Akzent,
/// Rostrot für negative Guthaben.
/// Mindestgrößen für Touch-Bedienung (Material Design: 48 dp,
/// Apple HIG: 44 pt). Primäre Aktionen im Kiosk etwas größer.
abstract final class KTouch {
  static const min = 48.0;
  static const primary = 56.0;
}

/// Zentrale Farbpalette – alle Farben der App kommen von hier.
abstract final class KColors {
  static const primary = Color(0xFFC05D3B);
  static const primaryTint = Color(0xFFF0DFD5);
  static const negative = Color(0xFFB53D2A);

  static const background = Color(0xFFF5EFE6);
  static const surface = Color(0xFFFAF6F0);
  static const surfaceAlt = Color(0xFFEFE7DC);
  static const border = Color(0xFFDFD6C9);

  static const text = Color(0xFF1F1A17);
  static const muted = Color(0xFF6E645E);
  static const snackbar = Color(0xFF7D4E38);

  // Abgeleitete Töne.
  static const positive = Color(0xFF3E7D4A);
  static const warning = Color(0xFFF8E4DC);

  // Bisherige Namen als Aliase, damit der übrige Code unverändert bleibt.
  static const copper = primary;
  static const copperLight = primaryTint;
  static const sidebar = surfaceAlt;
  static const avatar = primaryTint;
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
    // Desktop-Plattformen nutzen sonst eine kompakte Dichte und kleinere
    // Klickflächen – für Touch-Kiosk immer Standard + 48 dp Tap-Fläche.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: KColors.text, fontSize: 28),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, color: KColors.text, fontSize: 22),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: KColors.text, fontSize: 18),
      bodyLarge: TextStyle(color: KColors.text, fontSize: 17),
      bodyMedium: TextStyle(color: KColors.text, fontSize: 16),
      bodySmall: TextStyle(color: KColors.muted, fontSize: 14),
      labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(KTouch.min, KTouch.min), iconSize: 26),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(KTouch.min, KTouch.min),
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(KTouch.min, KTouch.min),
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      minTileHeight: 56,
      titleTextStyle: TextStyle(fontSize: 16, color: KColors.text),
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
        minimumSize: const Size(KTouch.min, KTouch.primary),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: KColors.text,
        backgroundColor: Colors.white,
        minimumSize: const Size(KTouch.min, KTouch.min),
        textStyle: const TextStyle(fontSize: 16),
        side: const BorderSide(color: KColors.border),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      hintStyle: const TextStyle(fontSize: 16, color: KColors.muted),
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
      labelStyle: const TextStyle(fontSize: 16, color: KColors.text),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KColors.snackbar,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      actionTextColor: Colors.white,
      contentTextStyle: const TextStyle(fontSize: 17, color: Colors.white),
    ),
    switchTheme: const SwitchThemeData(materialTapTargetSize: MaterialTapTargetSize.padded),
    dialogTheme: DialogThemeData(
      backgroundColor: KColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titleTextStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: KColors.text),
    ),
    dividerColor: KColors.border,
  );
}
