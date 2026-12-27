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

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', showComma ? ',' : '', '0', backspace];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: KColors.border),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            Expanded(
              child: Row(
                children: [for (var col = 0; col < 3; col++) Expanded(child: _key(keys[row * 3 + col], row, col))],
              ),
            ),
        ],
      ),
    );
  }

  Widget _key(String k, int row, int col) => Container(
    decoration: BoxDecoration(
      border: Border(
        right: col < 2 ? const BorderSide(color: KColors.border) : BorderSide.none,
        bottom: row < 3 ? const BorderSide(color: KColors.border) : BorderSide.none,
      ),
    ),
    child: k.isEmpty
        ? const SizedBox.expand()
        : InkWell(
            onTap: () => onKey(k),
            child: Center(
              child: k == backspace
                  ? const Icon(Icons.backspace_outlined, size: 20)
                  : Text(
                      k == ',' ? decimalSeparator() : k,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                    ),
            ),
          ),
  );
}
