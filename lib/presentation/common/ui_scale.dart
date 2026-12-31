import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Referenzgröße, für die das Layout entworfen ist (logische Pixel).
/// Größere Fenster/Bildschirme werden proportional hochskaliert, sodass
/// Schrift und Schaltflächen auf 11" wie auf 15" passend groß erscheinen.
const _refLong = 1280.0;
const _refShort = 800.0;

double autoScaleFor(Size size) {
  final landscape = size.width >= size.height;
  final refW = landscape ? _refLong : _refShort;
  final refH = landscape ? _refShort : _refLong;
  return math.min(size.width / refW, size.height / refH).clamp(0.6, 4.0);
}

/// Skaliert die gesamte App (inkl. Dialoge und Banner) um [userFactor] ×
/// automatischen Faktor. Layouts sehen dadurch immer die Referenzgröße.
class UiScale extends StatelessWidget {
  const UiScale({super.key, required this.userFactor, required this.child});
  final double userFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final scale = autoScaleFor(mq.size) * userFactor;
    if ((scale - 1).abs() < 0.01) return child;
    final logical = mq.size / scale;
    return MediaQuery(
      data: mq.copyWith(
        size: logical,
        devicePixelRatio: mq.devicePixelRatio * scale,
        padding: mq.padding / scale,
        viewPadding: mq.viewPadding / scale,
        viewInsets: mq.viewInsets / scale,
      ),
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topLeft,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: logical.width,
          maxWidth: logical.width,
          minHeight: logical.height,
          maxHeight: logical.height,
          child: child,
        ),
      ),
    );
  }
}

/// Erlaubt Scrollen per Ziehen mit Finger, Stift UND Maus. Viele
/// Linux-Touchscreens (auch unter ThinClient) melden sich als Maus.
class KioskScrollBehavior extends MaterialScrollBehavior {
  const KioskScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

bool isPortrait(BuildContext context) {
  final s = MediaQuery.sizeOf(context);
  return s.width < s.height;
}
