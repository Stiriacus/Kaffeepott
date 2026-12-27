import 'package:wakelock_plus/wakelock_plus.dart';

/// Kapselt „Bildschirm dauerhaft an“. Plattformen ohne Unterstützung melden
/// [isSupported] = false, die UI blendet den Schalter dann aus.
abstract interface class KioskDisplay {
  bool get isSupported;
  Future<void> setKeepScreenOn(bool on);
}

class WakelockKioskDisplay implements KioskDisplay {
  bool _supported = true;

  @override
  bool get isSupported => _supported;

  @override
  Future<void> setKeepScreenOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {
      // z. B. Linux ohne D-Bus-ScreenSaver (IGEL): Bildschirmschoner dort
      // über das IGEL-Profil deaktivieren.
      _supported = false;
    }
  }
}
