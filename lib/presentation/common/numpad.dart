import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../theme.dart';

/// Ziffernfeld wie im Mockup (1–9, Komma, 0, Löschen). Die Kommataste
/// meldet immer `,`, beschriftet ist sie mit dem Trennzeichen der Sprache.
class NumPad extends StatelessWidget {
  const NumPad({super.key, required this.onKey, this.showComma = true});
  static const backspace = '⌫';
  final ValueChanged<String> onKey;
  final bool showComma;

  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', showComma ? ',' : '', '0', backspace];
    // Einzelne Tasten mit Abstand, 4-px-Radius und leichtem Schatten:
    // höhere Treffsicherheit auf Touchscreens.
    return Column(
      children: [
        for (var row = 0; row < 4; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: _gap),
                  Expanded(child: _key(keys[row * 3 + col])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _key(String k) {
    if (k.isEmpty) return const SizedBox.expand();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: k == backspace ? KColors.surfaceAlt : Colors.white,
        borderRadius: KRadius.controlBorder,
        border: Border.all(color: KColors.hairline),
        boxShadow: KShadow.key,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: KRadius.controlBorder,
          onTap: () => onKey(k),
          child: Center(
            child: k == backspace
                ? const Icon(Icons.backspace_outlined, size: 22)
                : Text(
                    k == ',' ? decimalSeparator() : k,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                  ),
          ),
        ),
      ),
    );
  }
}
