import 'package:material_ui/material_ui.dart';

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

  /// Stufe 1 – Guthaben unter der Warnschwelle, aber noch positiv: Ocker.
  static const amber = Color(0xFFC08A2E);

  /// Stufe 2 – Schulden: dezenter Rot-Ton als Kachel-Hintergrund.
  static const debtTint = Color(0xFFF8EDEB);

  /// Aktiver Tab auf dunklem Grund: aufgehelltes Kupfer (Kontrast ≥ 4,5:1).
  static const copperOnDark = Color(0xFFD0805F);

  /// Status-Punkt „Kiosk-Modus“ in der Navigation.
  static const statusOk = Color(0xFF7FB38A);

  // Diagramme (Farbabstand auch bei Farbfehlsichtigkeit geprüft)
  static const chartRevenue = Color(0xFFA87B2F);
  static const chartExpenses = Color(0xFF3A72A8);

  // Linien & Tabellen (warmes Braun mit geringer Deckkraft)
  static const hairline = Color(0x1A2D1E14); // 10 % – Rahmen von Kacheln
  static const rowDivider = Color(0x142D1E14); // 8 % – Zeilentrenner
  static const zebra = Color(0xFFF8F5F0); // jede zweite Zeile

  // Deaktivierte Buttons (lesbar, aber klar inaktiv)
  static const disabledBg = Color(0xFFE8E5E0);
  static const disabledFg = Color(0xFF7A746E);
}

/// Zwei-Stufen-Radien: Flächen (Kacheln, Panels, Dialoge) 8 px, Bedien-
/// elemente (Buttons, Eingaben, Badges) 4 px, primäre Buchungs-Buttons als
/// Pille. Verschachtelt gilt: innen = außen − Abstand, also nie größer als
/// der umschließende Container.
abstract final class KRadius {
  static const container = 8.0;
  static const control = 4.0;
  static const pill = 999.0;

  static final containerBorder = BorderRadius.circular(container);
  static final controlBorder = BorderRadius.circular(control);
}

/// Warme, zweistufige Schatten für Tiefe statt reiner 1-px-Rahmen.
abstract final class KShadow {
  static const card = [
    BoxShadow(color: Color(0x0F2D1E14), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0A2D1E14), offset: Offset(0, 4), blurRadius: 10),
  ];

  /// Reduziert – für aktive/ausgewählte Elemente („gedrückt“).
  static const pressed = [BoxShadow(color: Color(0x0F2D1E14), offset: Offset(0, 1), blurRadius: 1)];

  /// Leichte Abhebung für Tasten (Ziffernfeld).
  static const key = [BoxShadow(color: Color(0x1A2D1E14), offset: Offset(0, 1), blurRadius: 2)];

  /// Unterkante einer fixierten Leiste über scrollendem Inhalt.
  static const stickyBar = [BoxShadow(color: Color(0x142D1E14), offset: Offset(0, 4), blurRadius: 8)];
}

/// Fläche + Schatten für Kacheln und Panels (Rahmen siehe [panelBorder]).
BoxDecoration panelDecoration({Color color = KColors.surface, List<BoxShadow> shadow = KShadow.card}) =>
    BoxDecoration(color: color, borderRadius: KRadius.containerBorder, boxShadow: shadow);

/// Rahmen als Vordergrund: liegt über dem Inhalt, damit Zebra-Streifen und
/// Auswahlflächen nicht über die Kante ragen.
final panelBorder = BoxDecoration(
  borderRadius: KRadius.containerBorder,
  border: Border.all(color: KColors.hairline),
);

/// Obere Innenkante (inset 0 1px 0 rgba(255,255,255,.18)) für gefüllte
/// Buttons – wird über `backgroundBuilder` in die Button-Form beschnitten.
Widget _primaryBackground(BuildContext context, Set<WidgetState> states, Widget? child) {
  if (states.contains(WidgetState.disabled)) return child ?? const SizedBox.shrink();
  return DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Color(0x2EFFFFFF))),
    ),
    child: child,
  );
}

/// Stil für primäre Buchungs-Buttons (Pille).
final ButtonStyle pillButtonStyle = FilledButton.styleFrom(
  shape: const StadiumBorder(),
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
);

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
    // Menüs, Dropdowns & Co. nutzen diese Töne – sonst leitet der Seed Rosa ab.
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: KColors.surface,
    surfaceContainer: KColors.surface,
    surfaceContainerHigh: KColors.surface,
    surfaceDim: KColors.surfaceAlt,
    surfaceBright: KColors.surface,
    outline: KColors.border,
    outlineVariant: KColors.border,
    surfaceTint: Colors.transparent,
    error: KColors.negative,
  );
  final shape = RoundedRectangleBorder(borderRadius: KRadius.controlBorder);
  final inputBorder = OutlineInputBorder(
    borderRadius: KRadius.controlBorder,
    borderSide: const BorderSide(color: KColors.border),
  );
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
        shape: shape,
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
        borderRadius: KRadius.containerBorder,
        side: const BorderSide(color: KColors.hairline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            backgroundColor: KColors.copper,
            foregroundColor: Colors.white,
            disabledBackgroundColor: KColors.disabledBg,
            disabledForegroundColor: KColors.disabledFg,
            minimumSize: const Size(KTouch.min, KTouch.primary),
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            shape: shape,
            shadowColor: const Color(0x592D1E14),
          ).copyWith(
            backgroundBuilder: _primaryBackground,
            elevation: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? 0 : 1),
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
      border: inputBorder,
      enabledBorder: inputBorder,
      // Aktives Eingabefeld: Messing-Rahmen.
      focusedBorder: OutlineInputBorder(
        borderRadius: KRadius.controlBorder,
        borderSide: const BorderSide(color: KColors.brass, width: 2),
      ),
      floatingLabelStyle: const TextStyle(color: KColors.brass),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: KColors.surface,
      selectedColor: KColors.brassTint,
      checkmarkColor: KColors.brass,
      side: const BorderSide(color: KColors.border),
      shape: RoundedRectangleBorder(borderRadius: KRadius.controlBorder),
      labelStyle: const TextStyle(fontSize: 16, color: KColors.text),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KColors.espressoDark,
      shape: RoundedRectangleBorder(borderRadius: KRadius.containerBorder),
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
      shape: RoundedRectangleBorder(borderRadius: KRadius.containerBorder),
      titleTextStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: KColors.text),
    ),
    dividerColor: KColors.border,
    dividerTheme: const DividerThemeData(color: KColors.border),
    menuTheme: MenuThemeData(
      style: MenuStyle(shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: KRadius.containerBorder))),
    ),
  );
}
