import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/cash_count.dart';
import '../common/l10n.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

Future<void> showCashCountDialog(BuildContext context, int expectedCents) =>
    showDialog<void>(context: context, builder: (_) => _CashCountDialog(expectedCents));

Future<void> showCashCountHistory(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _CashCountHistory());

/// Differenz eines Kassensturzes mit Einordnung (Überschuss/Fehlbetrag).
class CashDifference extends StatelessWidget {
  const CashDifference(this.count, {super.key});
  final CashCount count;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = count.differenceCents;
    final label = d == 0
        ? l.difference
        : d > 0
        ? l.differenceSurplus
        : l.differenceShortfall;
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        MoneyText(d, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(count.settled ? '$label, ${l.cashSettled}' : label, style: const TextStyle(color: KColors.muted)),
      ],
    );
  }
}

class _CashCountDialog extends ConsumerStatefulWidget {
  const _CashCountDialog(this.expectedCents);
  final int expectedCents;

  @override
  ConsumerState<_CashCountDialog> createState() => _CashCountDialogState();
}

class _CashCountDialogState extends ConsumerState<_CashCountDialog> {
  final _ctrl = TextEditingController();
  bool _settle = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cents = parseCents(_ctrl.text);
    if (cents == null || cents < 0) return setState(() => _error = context.l10n.cashCountInvalid);
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(cashCountRepoProvider).insert(countedCents: cents, settle: _settle);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cents = parseCents(_ctrl.text);
    final difference = cents == null || cents < 0 ? null : cents - widget.expectedCents;
    return AlertDialog(
      title: Text(l.cashCount),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _ctrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l.cashCounted,
                  suffixText: currencySymbol,
                  hintText: l.cashExample,
                  errorText: _error,
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
              _line(l.expected, MoneyText(widget.expectedCents)),
              _line(l.difference, difference == null ? const Text('–') : MoneyText(difference)),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.cashSettle),
                subtitle: Text(l.cashSettleHint),
                value: _settle && difference != 0,
                onChanged: difference == null || difference == 0 ? null : (v) => setState(() => _settle = v ?? false),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
      ],
    );
  }

  Widget _line(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        value,
      ],
    ),
  );
}

class _CashCountHistory extends ConsumerWidget {
  const _CashCountHistory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final counts = ref.watch(cashCountsProvider).value ?? const <CashCount>[];
    return AlertDialog(
      title: Text('${l.cashCount}: ${l.cashCountHistory}'),
      content: SizedBox(
        width: 560,
        child: counts.isEmpty
            ? Text(l.cashCountEmpty, style: const TextStyle(color: KColors.muted))
            : SingleChildScrollView(
                child: ZebraTable(
                  rows: [
                    Row(
                      children: [
                        Expanded(flex: 3, child: Text(l.date, style: _head)),
                        Expanded(
                          flex: 2,
                          child: Text(l.counted, style: _head, textAlign: TextAlign.right),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(l.expected, style: _head, textAlign: TextAlign.right),
                        ),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: Text(l.difference, style: _head)),
                      ],
                    ),
                    for (final c in counts)
                      Row(
                        children: [
                          Expanded(flex: 3, child: Text(formatDateTime(context, c.createdAt), style: _cell)),
                          Expanded(
                            flex: 2,
                            child: Text(formatCents(c.countedCents), style: _cell, textAlign: TextAlign.right),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(formatCents(c.expectedCents), style: _cell, textAlign: TextAlign.right),
                          ),
                          const SizedBox(width: 16),
                          Expanded(flex: 4, child: CashDifference(c)),
                        ],
                      ),
                  ],
                ),
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close))],
    );
  }

  static const _head = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: KColors.muted);
  static const _cell = TextStyle(fontSize: 15, fontFeatures: [FontFeature.tabularFigures()]);
}
