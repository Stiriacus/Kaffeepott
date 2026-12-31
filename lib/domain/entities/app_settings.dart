class AppSettings {
  const AppSettings({
    this.warnThresholdCents = 200,
    this.keepScreenOn = true,
    this.inactivityTimeoutSeconds = 30,
    this.adminPin,
    this.defaultBeverageId,
    this.undoSeconds = 5,
    this.kioskName = '',
    this.uiScalePercent = 100,
    this.localeCode = 'de',
    this.protectBalance = false,
    this.showRanking = false,
  });

  /// Kacheln werden ab einem Kontostand unterhalb dieses Werts gewarnt.
  final int warnThresholdCents;
  final bool keepScreenOn;

  /// 0 = keine automatische Rückkehr zur Strichliste.
  final int inactivityTimeoutSeconds;

  /// 4-stellige Admin-PIN; `null` = Admin-Bereich ungeschützt.
  final String? adminPin;
  final int? defaultBeverageId;

  final int undoSeconds;
  final String kioskName;

  /// Manuelle Feinjustierung der automatischen Skalierung (in Prozent).
  final int uiScalePercent;

  /// Sprache der Oberfläche: 'de' (Standard), 'en' oder '' = Systemsprache.
  final String localeCode;

  /// Auch „Guthaben“ mit der Admin-PIN schützen.
  final bool protectBalance;

  /// Rangliste der Personen in der Statistik zeigen (Datenschutz: aus).
  final bool showRanking;

  bool get pinEnabled => adminPin != null && adminPin!.isNotEmpty;

  AppSettings copyWith({
    int? warnThresholdCents,
    bool? keepScreenOn,
    int? inactivityTimeoutSeconds,
    String? adminPin,
    bool clearPin = false,
    int? defaultBeverageId,
    int? undoSeconds,
    String? kioskName,
    int? uiScalePercent,
    String? localeCode,
    bool? protectBalance,
    bool? showRanking,
  }) => AppSettings(
    warnThresholdCents: warnThresholdCents ?? this.warnThresholdCents,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    inactivityTimeoutSeconds: inactivityTimeoutSeconds ?? this.inactivityTimeoutSeconds,
    adminPin: clearPin ? null : (adminPin ?? this.adminPin),
    defaultBeverageId: defaultBeverageId ?? this.defaultBeverageId,
    undoSeconds: undoSeconds ?? this.undoSeconds,
    kioskName: kioskName ?? this.kioskName,
    uiScalePercent: uiScalePercent ?? this.uiScalePercent,
    localeCode: localeCode ?? this.localeCode,
    protectBalance: protectBalance ?? this.protectBalance,
    showRanking: showRanking ?? this.showRanking,
  );
}
