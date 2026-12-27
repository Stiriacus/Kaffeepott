import 'package:material_ui/material_ui.dart';

import '../common/l10n.dart';

import '../common/numpad.dart';
import '../theme.dart';

/// Fragt eine 4-stellige PIN ab. Mit [expected] wird geprüft und `true`
/// geliefert; ohne wird die eingegebene PIN über [showPinEntry] zurückgegeben.
Future<bool> showPinDialog(BuildContext context, {required String expected}) async {
  final pin = await showPinEntry(context, title: context.l10n.pinEnter, verify: (p) => p == expected);
  return pin != null;
}

Future<String?> showPinEntry(BuildContext context, {required String title, bool Function(String pin)? verify}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _PinDialog(title: title, verify: verify),
    );

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.title, this.verify});
  final String title;
  final bool Function(String pin)? verify;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  String _pin = '';
  bool _error = false;

  void _key(String k) {
    setState(() {
      _error = false;
      if (k == NumPad.backspace) {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
        return;
      }
      if (k == ',' || _pin.length >= 4) return;
      _pin += k;
    });
    if (_pin.length == 4) {
      if (widget.verify == null || widget.verify!(_pin)) {
        Navigator.of(context).pop(_pin);
      } else {
        setState(() {
          _error = true;
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  margin: const EdgeInsets.all(8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? KColors.brass : Colors.transparent,
                    border: Border.all(color: _error ? KColors.negative : KColors.brass, width: 2),
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 20,
            child: _error ? Text(context.l10n.pinWrong, style: TextStyle(color: KColors.negative)) : null,
          ),
          SizedBox(height: 220, child: NumPad(onKey: _key, showComma: false)),
        ],
      ),
    ),
    actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel))],
  );
}
