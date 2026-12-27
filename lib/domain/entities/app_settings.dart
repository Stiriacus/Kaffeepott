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
    this.kioskName = 'Kaffeemaschine',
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

  bool get pinEnabled => adminPin != null && adminPin!.isNotEmpty;
}
