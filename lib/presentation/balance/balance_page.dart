import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../common/l10n.dart';

import '../../core/money.dart';
import '../../domain/entities/ledger_entry.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/booking.dart';
import '../common/numpad.dart';
import '../common/ui_scale.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

/// Bild 2: Guthaben verwalten & Einzahlungen.
class BalancePage extends ConsumerStatefulWidget {
  const BalancePage({super.key});

  @override
  ConsumerState<BalancePage> createState() => _BalancePageState();
}

class _BalancePageState extends ConsumerState<BalancePage> {
  bool _onlyNegative = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(memberSummariesProvider).value ?? const <MemberSummary>[];
    final negativeCount = all.where((s) => s.balanceCents < 0).length;
    final q = _query.toLowerCase();
    final list = all
        .where((s) => !_onlyNegative || s.balanceCents < 0)
        .where((s) => q.isEmpty || s.member.fullName.toLowerCase().contains(q) || s.member.initials.toLowerCase() == q)
        .toList();
    final selectedId = ref.watch(balanceMemberProvider);
    MemberSummary? selected;
    for (final s in all) {
      if (s.member.id == selectedId) selected = s;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: context.l10n.balanceTitle, subtitle: context.l10n.balanceSubtitle),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Builder(
              builder: (context) {
                final memberList = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.filterAll),
                          selected: !_onlyNegative,
                          onSelected: (_) => setState(() => _onlyNegative = false),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(context.l10n.filterNegative(negativeCount)),
                          selected: _onlyNegative,
                          onSelected: (_) => setState(() => _onlyNegative = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: context.l10n.searchName),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      // Geschlossene Liste: Trennlinien + Zebra, Auswahl mit
                      // kupferner Akzentkante links.
                      child: Panel(
                        child: ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final s = list[i];
                            final isSel = s.member.id == selectedId;
                            return InkWell(
                              onTap: () => ref.read(balanceMemberProvider.notifier).set(s.member.id),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 56),
                                padding: EdgeInsets.fromLTRB(isSel ? 7 : 10, 8, 10, 8),
                                decoration: BoxDecoration(
                                  color: isSel ? KColors.brassTint : (i.isOdd ? KColors.zebra : null),
                                  border: Border(
                                    left: isSel ? const BorderSide(color: KColors.copper, width: 3) : BorderSide.none,
                                    bottom: i == list.length - 1
                                        ? BorderSide.none
                                        : const BorderSide(color: KColors.rowDivider),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    InitialsAvatar(s.member.initials, size: 34, seed: s.member.id),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        s.member.fullName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: s.member.active ? KColors.text : KColors.muted,
                                          fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    MoneyText(
                                      s.balanceCents,
                                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
                final detail = selected == null
                    ? Panel(
                        child: Center(
                          child: Text(context.l10n.selectPerson, style: TextStyle(color: KColors.muted)),
                        ),
                      )
                    : _DepositPanel(key: ValueKey(selected.member.id), summary: selected);
                return isPortrait(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 2, child: memberList),
                          const SizedBox(height: 16),
                          Expanded(flex: 3, child: detail),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 320, child: memberList),
                          const SizedBox(width: 20),
                          Expanded(child: detail),
                        ],
                      );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DepositPanel extends ConsumerStatefulWidget {
  const _DepositPanel({super.key, required this.summary});
  final MemberSummary summary;

  @override
  ConsumerState<_DepositPanel> createState() => _DepositPanelState();
}

class _DepositPanelState extends ConsumerState<_DepositPanel> {
  bool _correction = false;
  bool _negative = false;
  String _input = '';

  int? get _cents {
    final v = parseCents(_input, locale: 'de'); // interne Eingabe nutzt immer ','
    if (v == null) return null;
    return _correction && _negative ? -v : v;
  }

  void _key(String k) {
    setState(() {
      if (k == NumPad.backspace) {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
        return;
      }
      if (k == ',' && _input.contains(',')) return;
      final commaAt = _input.indexOf(',');
      if (commaAt >= 0 && _input.length - commaAt > 2) return; // max. 2 Nachkommastellen
      if (commaAt < 0 && k != ',' && _input.length >= 4) return; // max. 9999 €
      _input = (_input.isEmpty && k == ',') ? '0,' : _input + k;
    });
  }

  void _quick(int euros) => setState(() {
    _correction = false;
    _input = '$euros';
  });

  Future<void> _submit() async {
    final cents = _cents;
    if (cents == null || cents == 0) return;
    final memberId = widget.summary.member.id;
    try {
      if (_correction) {
        await ref.read(correctBalanceProvider)(memberId: memberId, amountCents: cents);
      } else {
        await ref.read(depositMoneyProvider)(memberId: memberId, amountCents: cents, note: null);
      }
      if (!mounted) return;
      showMessage(
        context,
        _correction
            ? context.l10n.correctionDone(widget.summary.member.fullName, formatCents(cents, signed: true))
            : context.l10n.depositDone(widget.summary.member.fullName, formatCents(cents, signed: true)),
      );
      setState(() => _input = '');
    } on BookingException catch (e) {
      if (mounted) showMessage(context, bookingErrorText(context.l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final paypal = ref.watch(settingsProvider).value?.paypalLink;
    final entries = ref.watch(recentEntriesProvider(s.member.id)).value ?? const <LedgerEntry>[];
    final cents = _cents;

    return Panel(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              InitialsAvatar(s.member.initials, size: 52, seed: s.member.id),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.member.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  Row(
                    children: [
                      Text(context.l10n.currentBalance, style: const TextStyle(color: KColors.muted)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: KColors.surfaceAlt, borderRadius: KRadius.controlBorder),
                        child: MoneyText(s.balanceCents, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          SizedBox(
            height: 260,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  // Modus → Betrag → Schnelltasten, ohne Leerraum dazwischen.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(value: false, label: Text(context.l10n.modeDeposit)),
                          ButtonSegment(value: true, label: Text(context.l10n.modeCorrection)),
                        ],
                        selected: {_correction},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) => setState(() => _correction = v.first),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: KColors.border),
                          borderRadius: KRadius.controlBorder,
                        ),
                        child: Row(
                          children: [
                            Text(context.l10n.inputLabel, style: const TextStyle(color: KColors.muted)),
                            const Spacer(),
                            Text(
                              formatCents(cents ?? 0, signed: true),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_correction)
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(value: false, label: Text(context.l10n.correctionCredit)),
                            ButtonSegment(value: true, label: Text(context.l10n.correctionDebit)),
                          ],
                          selected: {_negative},
                          showSelectedIcon: false,
                          onSelectionChanged: (v) => setState(() => _negative = v.first),
                        )
                      else ...[
                        Text(context.l10n.quickDeposit, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final e in [5, 10, 20, 50]) ...[
                              Expanded(
                                child: FilledButton(
                                  style: pillButtonStyle,
                                  onPressed: () => _quick(e),
                                  child: FittedBox(child: Text(formatWholeEuros(e, signed: true))),
                                ),
                              ),
                              if (e != 50) const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(width: 270, child: NumPad(onKey: _key)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: cents == null || cents == 0 ? null : _submit,
            icon: const Icon(Icons.check),
            label: Text(context.l10n.bookAmount),
          ),
          const Divider(height: 28),
          Text(context.l10n.recentTransactions(s.member.fullName), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (entries.isNotEmpty)
            ZebraTable(
              rows: [
                for (final e in entries)
                  Row(
                    children: [
                      SizedBox(
                        width: 170,
                        child: Text(formatDateTime(context, e.createdAt), style: const TextStyle(fontSize: 15)),
                      ),
                      Expanded(
                        child: Text(
                          entryLabel(context.l10n, e),
                          style: TextStyle(
                            fontSize: 15,
                            decoration: e.reversed ? TextDecoration.lineThrough : null,
                            color: e.reversed ? KColors.muted : KColors.text,
                          ),
                        ),
                      ),
                      MoneyText(e.amountCents, colorPositive: true, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 10),
          if (paypal != null && paypal.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => _showQr(context, paypal),
                icon: const Icon(Icons.qr_code_2),
                label: Text(context.l10n.showPaypalQr),
              ),
            ),
        ],
      ),
    );
  }

  void _showQr(BuildContext context, String link) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.cashlessTitle),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: link, size: 260, backgroundColor: Colors.white),
            const SizedBox(height: 8),
            Text(
              link,
              textAlign: TextAlign.center,
              style: const TextStyle(color: KColors.muted),
            ),
            const SizedBox(height: 8),
            Text(context.l10n.cashlessHint, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close))],
    ),
  );
}
