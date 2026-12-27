class AppSettings {
  const AppSettings({
    this.warnThresholdCents = 200,
    this.keepScreenOn = true,
    this.inactivityTimeoutSeconds = 30,
    this.adminPin,
    this.defaultBeverageId,
    this.paypalLink,
    this.countedCashCents,
    this.undoSeconds = 5,
    this.kioskName = '',
    this.uiScalePercent = 100,
    this.localeCode = 'de',
  });

  /// Kacheln werden ab einem Kontostand unterhalb dieses Werts gewarnt.
  final int warnThresholdCents;
  final bool keepScreenOn;

  /// 0 = keine automatische Rückkehr zur Strichliste.
  final int inactivityTimeoutSeconds;

  /// 4-stellige Admin-PIN; `null` = Admin-Bereich ungeschützt.
  final String? adminPin;
  final int? defaultBeverageId;

  /// Link (z. B. paypal.me/…), der als QR-Code angezeigt wird.
  final String? paypalLink;

  /// Zuletzt gezählter realer Bargeldbestand in Cent.
  final int? countedCashCents;
  final int undoSeconds;
  final String kioskName;

  /// Manuelle Feinjustierung der automatischen Skalierung (in Prozent).
  final int uiScalePercent;

  /// Sprache der Oberfläche: 'de' (Standard), 'en' oder '' = Systemsprache.
  final String localeCode;

  bool get pinEnabled => adminPin != null && adminPin!.isNotEmpty;

  AppSettings copyWith({
    int? warnThresholdCents,
    bool? keepScreenOn,
    int? inactivityTimeoutSeconds,
    String? adminPin,
    bool clearPin = false,
    int? defaultBeverageId,
    String? paypalLink,
    int? countedCashCents,
    int? undoSeconds,
    String? kioskName,
    int? uiScalePercent,
    String? localeCode,
  }) => AppSettings(
    warnThresholdCents: warnThresholdCents ?? this.warnThresholdCents,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    inactivityTimeoutSeconds: inactivityTimeoutSeconds ?? this.inactivityTimeoutSeconds,
    adminPin: clearPin ? null : (adminPin ?? this.adminPin),
    defaultBeverageId: defaultBeverageId ?? this.defaultBeverageId,
    paypalLink: paypalLink ?? this.paypalLink,
    countedCashCents: countedCashCents ?? this.countedCashCents,
    undoSeconds: undoSeconds ?? this.undoSeconds,
    kioskName: kioskName ?? this.kioskName,
    uiScalePercent: uiScalePercent ?? this.uiScalePercent,
    localeCode: localeCode ?? this.localeCode,
  );
}
