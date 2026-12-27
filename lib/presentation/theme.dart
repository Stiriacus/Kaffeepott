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
/// Leitidee: helle, warmweiße Flächen, gerahmt von dunklem Espresso-Braun
/// (wie eine Siebträgermaschine). Kupfer nur für echte Hauptaktionen,
/// Messing für Akzente (Karten-Icons, Favoriten, Auswahl, Fokus).
abstract final class KColors {
  // Neutral & Flächen
  static const background = Color(0xFFF6F5F2);
  static const surface = Color(0xFFFDFCFB);
  static const surfaceAlt = Color(0xFFECE8E1);
  static const border = Color(0xFFDCD5CB);

  // Braun
  static const espressoDark = Color(0xFF231B17);
  static const text = Color(0xFF1E1714);
  static const muted = Color(0xFF6B5F57);
  static const onDark = Color(0xFFC8BFB5);

  // Metalle
  static const copper = Color(0xFF9E4B2F);
  static const brass = Color(0xFFB08D57);
  static const brassTint = Color(0xFFF3EFE8);

  // Status
  static const negative = Color(0xFF9B2C2C);
  static const positive = Color(0xFF3E7D4A);

  /// Hintergrund für Kacheln unter der Warnschwelle (dezent, kein Rosa).
  static const warning = Color(0xFFF5EDEA);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KColors.copper,
    primary: KColors.copper,
    onPrimary: Colors.white,
    // Container-Töne explizit setzen, sonst erzeugt der Seed Rosatöne.
    primaryContainer: KColors.brassTint,
    onPrimaryContainer: KColors.text,
    secondary: KColors.brass,
    onSecondary: Colors.white,
    secondaryContainer: KColors.surfaceAlt,
    onSecondaryContainer: KColors.text,
    tertiary: KColors.brass,
    surface: KColors.surface,
    onSurface: KColors.text,
    onSurfaceVariant: KColors.muted,
    surfaceContainerHighest: KColors.surfaceAlt,
    outline: KColors.border,
    outlineVariant: KColors.border,
    surfaceTint: Colors.transparent,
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
      // Aktives Eingabefeld: Messing-Rahmen.
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: KColors.brass, width: 2),
      ),
      floatingLabelStyle: const TextStyle(color: KColors.brass),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: KColors.surface,
      selectedColor: KColors.brassTint,
      checkmarkColor: KColors.brass,
      side: const BorderSide(color: KColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: const TextStyle(fontSize: 16, color: KColors.text),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KColors.espressoDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      actionTextColor: KColors.brass,
      contentTextStyle: const TextStyle(fontSize: 17, color: Colors.white),
    ),
    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? KColors.brass : KColors.surfaceAlt,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : KColors.muted,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(KColors.border),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? KColors.brass : null),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: KColors.brass),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: KColors.brass, selectionHandleColor: KColors.brass),
    dialogTheme: DialogThemeData(
      backgroundColor: KColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titleTextStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: KColors.text),
    ),
    dividerColor: KColors.border,
    dividerTheme: const DividerThemeData(color: KColors.border),
  );
}
