import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../common/l10n.dart';

import '../../core/money.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/beverage.dart';
import '../../domain/entities/expense.dart';
import '../../domain/usecases/cash_report.dart';
import '../common/ui_scale.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../shell/pin_dialog.dart';
import '../theme.dart';
import 'beverage_dialog.dart';

/// Bild 4: Preise, Getränke & Kassen-Einstellungen.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: context.l10n.settingsTitle,
          subtitle: context.l10n.settingsSubtitle,
          trailing: settings.pinEnabled
              ? ActionChip(
                  avatar: const Icon(Icons.lock_outline, size: 16),
                  label: Text(context.l10n.pinLock),
                  onPressed: () {
                    ref.read(adminUnlockedProvider.notifier).set(false);
                    ref.read(sectionProvider.notifier).set(AppSection.tally);
                  },
                )
              : null,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: isPortrait(context)
                // Hochformat: Karten untereinander, Seite scrollt.
                // Karten sind so hoch wie ihr Inhalt, nur die Seite scrollt.
                ? ListView(
                    children: [
                      _BeveragesCard(settings: settings),
                      const SizedBox(height: 16),
                      _CashCard(settings: settings),
                      const SizedBox(height: 16),
                      _SystemCard(settings: settings),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _BeveragesCard(settings: settings)),
                      const SizedBox(width: 16),
                      Expanded(child: _CashCard(settings: settings)),
                      const SizedBox(width: 16),
                      Expanded(child: _SystemCard(settings: settings)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _BeveragesCard extends ConsumerWidget {
  const _BeveragesCard({required this.settings});
  final AppSettings settings;

  Future<void> _step(WidgetRef ref, Beverage b, int delta) async {
    final price = (b.priceCents + delta).clamp(0, 99999);
    await ref
        .read(beverageRepoProvider)
        .update(
          Beverage(id: b.id, name: b.name, priceCents: price, icon: b.icon, sortOrder: b.sortOrder, active: b.active),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beverages = ref.watch(beveragesProvider).value ?? const <Beverage>[];
    final defaultId = settings.defaultBeverageId ?? (beverages.isEmpty ? null : beverages.first.id);
    final portrait = isPortrait(context);
    return SectionCard(
      expand: !portrait,
      icon: Icons.coffee_outlined,
      title: context.l10n.beveragesCard,
      subtitle: context.l10n.beveragesCardHint,
      child: Column(
        mainAxisSize: portrait ? MainAxisSize.min : MainAxisSize.max,
        // Button immer volle Spaltenbreite – unabhängig von der Textlänge.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            fit: portrait ? FlexFit.loose : FlexFit.tight,
            child: ListView.separated(
              shrinkWrap: portrait,
              physics: portrait ? const NeverScrollableScrollPhysics() : null,
              itemCount: beverages.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final b = beverages[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(beverageIcon(b.icon), color: KColors.brass, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ),
                                if (b.id == defaultId)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(Icons.star, size: 18, color: KColors.brass),
                                  ),
                              ],
                            ),
                            Text(formatCents(b.priceCents), style: const TextStyle(color: KColors.muted, fontSize: 15)),
                          ],
                        ),
                      ),
                      TonalIconButton(
                        icon: Icons.remove,
                        tooltip: context.l10n.priceDown,
                        onPressed: () => _step(ref, b, -10),
                      ),
                      TonalIconButton(
                        icon: Icons.add,
                        tooltip: context.l10n.priceUp,
                        onPressed: () => _step(ref, b, 10),
                      ),
                      TonalIconButton(
                        icon: Icons.edit_outlined,
                        tooltip: context.l10n.edit,
                        onPressed: () => showBeverageDialog(context, existing: b, isDefault: b.id == defaultId),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => showBeverageDialog(context),
            icon: const Icon(Icons.add),
            label: Text(context.l10n.addBeverage),
          ),
        ],
      ),
    );
  }
}

class _CashCard extends ConsumerStatefulWidget {
  const _CashCard({required this.settings});
  final AppSettings settings;

  @override
  ConsumerState<_CashCard> createState() => _CashCardState();
}

class _CashCardState extends ConsumerState<_CashCard> {
  final _purpose = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _purpose.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _countCash() async {
    final ctrl = TextEditingController(
      text: widget.settings.countedCashCents == null ? '' : formatCentsPlain(widget.settings.countedCashCents!),
    );
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.cashCounted),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(suffixText: currencySymbol, hintText: context.l10n.cashExample),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, parseCents(ctrl.text)), child: Text(context.l10n.apply)),
        ],
      ),
    );
    ctrl.dispose();
    if (value == null) return;
    await _saveSettings(ref, widget.settings, countedCashCents: value);
  }

  Future<void> _bookExpense() async {
    final purpose = _purpose.text.trim();
    final cents = parseCents(_amount.text);
    if (purpose.isEmpty || cents == null || cents == 0) {
      showMessage(context, context.l10n.expenseMissing);
      return;
    }
    await ref.read(expenseRepoProvider).insert(purpose: purpose, amountCents: cents.abs());
    _purpose.clear();
    _amount.clear();
    if (mounted) showMessage(context, context.l10n.expenseBooked(purpose, formatCents(-cents.abs())));
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(cashFlowProvider).value;
    final status = CashStatus(
      depositsCents: flow?.depositsCents ?? 0,
      correctionsCents: flow?.correctionsCents ?? 0,
      expensesCents: ref.watch(expensesTotalProvider).value ?? 0,
      memberBalancesCents: flow?.memberBalancesCents ?? 0,
      countedCents: widget.settings.countedCashCents,
    );
    final expenses = ref.watch(recentExpensesProvider).value ?? const <Expense>[];
    const big = TextStyle(fontSize: 26, fontWeight: FontWeight.w700);
    final portrait = isPortrait(context);
    return SectionCard(
      expand: !portrait,
      icon: Icons.point_of_sale_outlined,
      title: context.l10n.cashCard,
      subtitle: context.l10n.cashCardHint,
      child: ListView(
        shrinkWrap: portrait,
        physics: portrait ? const NeverScrollableScrollPhysics() : null,
        children: [
          Text(context.l10n.expectedCash, style: const TextStyle(color: KColors.muted)),
          MoneyText(status.expectedCents, style: big),
          const SizedBox(height: 6),
          // Herleitung der Soll-Kasse: was bar hinein- und hinausging.
          ZebraTable(
            rows: [
              _CashLine(context.l10n.cashDeposits, status.depositsCents),
              _CashLine(context.l10n.cashCorrections, status.correctionsCents),
              _CashLine(context.l10n.cashExpenses, -status.expensesCents),
            ],
          ),
          const SizedBox(height: 8),
          _CashLine(context.l10n.memberBalances, status.memberBalancesCents, muted: true),
          _CashLine(context.l10n.cashSurplus, status.surplusCents, muted: true),
          const SizedBox(height: 10),
          Text(context.l10n.realCash, style: TextStyle(color: KColors.muted)),
          Row(
            children: [
              Text(
                status.countedCents == null ? context.l10n.notCounted : formatCents(status.countedCents!),
                style: status.countedCents == null ? const TextStyle(color: KColors.muted, fontSize: 18) : big,
              ),
              const SizedBox(width: 8),
              // Volle Touch-Fläche statt kleinem Stift-Icon.
              TonalIconButton(
                icon: Icons.edit_outlined,
                color: KColors.brass,
                tooltip: context.l10n.cashCounted,
                onPressed: _countCash,
              ),
            ],
          ),
          if (status.differenceCents != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: KColors.surfaceAlt, borderRadius: KRadius.controlBorder),
                  child: MoneyText(status.differenceCents!, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Text(
                  status.differenceCents! >= 0 ? context.l10n.differenceSurplus : context.l10n.differenceShortfall,
                  style: const TextStyle(color: KColors.muted),
                ),
              ],
            ),
          ],
          const Divider(height: 28),
          Text(context.l10n.bookExpense, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(context.l10n.bookExpenseHint, style: TextStyle(color: KColors.muted, fontSize: 15)),
          const SizedBox(height: 10),
          Text(context.l10n.expensePurpose, style: TextStyle(fontSize: 15)),
          const SizedBox(height: 4),
          TextField(
            controller: _purpose,
            decoration: InputDecoration(hintText: context.l10n.expensePurposeExample),
          ),
          const SizedBox(height: 8),
          Text(context.l10n.expenseAmount(currencySymbol), style: TextStyle(fontSize: 15)),
          const SizedBox(height: 4),
          TextField(
            controller: _amount,
            decoration: InputDecoration(hintText: context.l10n.expenseAmountExample),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _bookExpense,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(context.l10n.bookExpense),
          ),
          const SizedBox(height: 14),
          Text(context.l10n.recentExpenses, style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (expenses.isNotEmpty)
            ZebraTable(
              rows: [
                for (final x in expenses)
                  Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(formatShortDate(context, x.createdAt), style: const TextStyle(fontSize: 15)),
                      ),
                      Expanded(child: Text(x.purpose, style: const TextStyle(fontSize: 15))),
                      MoneyText(-x.amountCents, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SystemCard extends ConsumerWidget {
  const _SystemCard({required this.settings});
  final AppSettings settings;

  static const _timeouts = [0, 15, 30, 60, 120, 300];

  static String _timeoutLabel(AppLocalizations l, int seconds) => switch (seconds) {
    0 => l.timeoutOff,
    < 60 => l.timeoutSeconds(seconds),
    _ => l.timeoutMinutes(seconds ~/ 60),
  };

  Future<void> _export(BuildContext context, WidgetRef ref, DateTime month) async {
    final l10n = context.l10n;
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final repo = ref.read(memberRepoProvider);
    final at = to.subtract(const Duration(seconds: 1));
    final current = await repo.watchSummaries(now: at).first;
    final archived = await repo.watchSummaries(now: at, archived: true).first;
    final entries = await ref.read(ledgerRepoProvider).entriesBetween(from, to);
    // Archivierte erscheinen, wenn sie im Monat gebucht haben oder noch
    // ein Restguthaben bzw. Schulden haben.
    final summaries = [
      ...current,
      ...archived.where((s) => s.balanceCents != 0 || entries.any((e) => e.memberId == s.member.id)),
    ];
    final expenses = await ref.read(expenseRepoProvider).between(from, to);
    final csv =
        MonthlyCsvBuilder(
          labels: csvLabels(l10n),
          describe: (e) => entryLabel(l10n, e),
          typeLabel: (t) => entryTypeLabel(l10n, t),
          decimalSeparator: decimalSeparator(),
          fieldSeparator: decimalSeparator() == ',' ? ';' : ',',
        ).build(
          month: from,
          members: summaries,
          entries: entries,
          expenses: expenses,
          memberNames: {
            for (final s in [...current, ...archived]) s.member.id: s.member.fullName,
          },
        );
    final name = 'kaffeepott-${from.year}-${from.month.toString().padLeft(2, '0')}.csv';
    try {
      final path = await ref.read(exportServiceProvider).writeText(name, csv);
      if (context.mounted) showMessage(context, context.l10n.savedTo(path));
    } catch (e) {
      if (context.mounted) showMessage(context, context.l10n.exportFailed('$e'));
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final path = await ref.read(backupServiceProvider).backupNow();
    if (context.mounted) showMessage(context, path == null ? context.l10n.backupFailed : context.l10n.backupDone(path));
  }

  Future<void> _changePin(BuildContext context, WidgetRef ref) async {
    final first = await showPinEntry(context, title: context.l10n.pinNew);
    if (first == null || !context.mounted) return;
    final second = await showPinEntry(context, title: context.l10n.pinRepeat);
    if (second == null || !context.mounted) return;
    if (first != second) {
      showMessage(context, context.l10n.pinMismatch);
      return;
    }
    await _saveSettings(ref, settings, adminPin: first);
    ref.read(adminUnlockedProvider.notifier).set(true);
    if (context.mounted) showMessage(context, context.l10n.pinSet);
  }

  Future<void> _editText(
    BuildContext context,
    WidgetRef ref,
    String title,
    String? current,
    Future<void> Function(String) onSave,
  ) async {
    final ctrl = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(width: 360, child: TextField(controller: ctrl, autofocus: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: Text(context.l10n.save)),
        ],
      ),
    );
    ctrl.dispose();
    if (value != null) await onSave(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);
    final display = ref.watch(kioskDisplayProvider);
    String monthLabel(DateTime m) => DateFormat.yM(Localizations.localeOf(context).toString()).format(m);
    const h = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);
    const sub = TextStyle(color: KColors.muted, fontSize: 15);

    final portrait = isPortrait(context);
    return SectionCard(
      expand: !portrait,
      icon: Icons.tune,
      title: context.l10n.systemCard,
      subtitle: context.l10n.systemCardHint,
      child: ListView(
        shrinkWrap: portrait,
        physics: portrait ? const NeverScrollableScrollPhysics() : null,
        children: [
          Text(context.l10n.balanceWarning, style: h),
          Text(context.l10n.balanceWarningHint, style: sub),
          const SizedBox(height: 6),
          Row(
            children: [
              TonalIconButton(
                icon: Icons.remove,
                onPressed: () => _saveSettings(ref, settings, warnThresholdCents: settings.warnThresholdCents - 50),
              ),
              Expanded(
                child: Text(
                  context.l10n.balanceWarningValue(formatCents(settings.warnThresholdCents)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              TonalIconButton(
                icon: Icons.add,
                onPressed: () => _saveSettings(ref, settings, warnThresholdCents: settings.warnThresholdCents + 50),
              ),
            ],
          ),
          Text(context.l10n.balanceWarningTile, style: sub),
          const Divider(height: 28),
          Text(context.l10n.dataExport, style: h),
          Text(context.l10n.dataExportHint, style: sub),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _export(context, ref, thisMonth),
            icon: const Icon(Icons.download),
            label: Text(context.l10n.csvExport(monthLabel(thisMonth))),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: () => _export(context, ref, lastMonth),
            child: Text(context.l10n.csvExportPrevious(monthLabel(lastMonth))),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => _backup(context, ref),
            icon: const Icon(Icons.backup_outlined),
            label: Text(context.l10n.backupNow),
          ),
          const Divider(height: 28),
          Text(context.l10n.displayOptions, style: h),
          Text(context.l10n.displaySize, style: sub),
          const SizedBox(height: 6),
          Row(
            children: [
              TonalIconButton(
                icon: Icons.text_decrease,
                tooltip: context.l10n.smaller,
                onPressed: settings.uiScalePercent <= 70
                    ? null
                    : () => _saveSettings(ref, settings, uiScalePercent: settings.uiScalePercent - 10),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => _saveSettings(ref, settings, uiScalePercent: 100),
                  child: Text(
                    settings.uiScalePercent == 100
                        ? context.l10n.automatic
                        : context.l10n.automaticTimes(settings.uiScalePercent),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              TonalIconButton(
                icon: Icons.text_increase,
                tooltip: context.l10n.larger,
                onPressed: settings.uiScalePercent >= 200
                    ? null
                    : () => _saveSettings(ref, settings, uiScalePercent: settings.uiScalePercent + 10),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (display.isSupported)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.keepScreenOn),
              value: settings.keepScreenOn,
              onChanged: (v) => _saveSettings(ref, settings, keepScreenOn: v),
            ),
          Text(context.l10n.autoReturn, style: sub),
          const SizedBox(height: 6),
          DropdownButtonFormField<int>(
            initialValue: _timeouts.contains(settings.inactivityTimeoutSeconds)
                ? settings.inactivityTimeoutSeconds
                : 30,
            items: [for (final t in _timeouts) DropdownMenuItem(value: t, child: Text(_timeoutLabel(context.l10n, t)))],
            onChanged: (v) => _saveSettings(ref, settings, inactivityTimeoutSeconds: v),
          ),
          const SizedBox(height: 12),
          Text(context.l10n.language, style: sub),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: supportedLanguages.containsKey(settings.localeCode) ? settings.localeCode : '',
            decoration: const InputDecoration(prefixIcon: Icon(Icons.translate)),
            items: [
              DropdownMenuItem(value: '', child: Text(context.l10n.languageSystem)),
              for (final e in supportedLanguages.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => _saveSettings(ref, settings, localeCode: v),
          ),
          const Divider(height: 28),
          Text(context.l10n.accessKiosk, style: h),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.pin_outlined),
            title: Text(settings.pinEnabled ? context.l10n.pinChange : context.l10n.pinDefine),
            subtitle: Text(context.l10n.pinProtects),
            onTap: () => _changePin(context, ref),
            trailing: settings.pinEnabled
                ? TextButton(
                    onPressed: () => _saveSettings(ref, settings, clearPin: true),
                    child: Text(context.l10n.remove),
                  )
                : null,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: Text(context.l10n.locationName),
            subtitle: Text(kioskNameOf(context.l10n, settings)),
            onTap: () => _editText(
              context,
              ref,
              context.l10n.locationName,
              settings.kioskName,
              (v) => _saveSettings(ref, settings, kioskName: v.trim()),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _saveSettings(
  WidgetRef ref,
  AppSettings s, {
  int? warnThresholdCents,
  bool? keepScreenOn,
  int? inactivityTimeoutSeconds,
  String? adminPin,
  bool clearPin = false,
  int? countedCashCents,
  String? kioskName,
  int? uiScalePercent,
  String? localeCode,
}) => ref
    .read(settingsRepoProvider)
    .save(
      s.copyWith(
        warnThresholdCents: warnThresholdCents,
        keepScreenOn: keepScreenOn,
        inactivityTimeoutSeconds: inactivityTimeoutSeconds,
        adminPin: adminPin,
        clearPin: clearPin,
        countedCashCents: countedCashCents,
        kioskName: kioskName,
        uiScalePercent: uiScalePercent,
        localeCode: localeCode,
      ),
    );

/// Zeile „Bezeichnung … Betrag“ in der Kassen-Herleitung.
class _CashLine extends StatelessWidget {
  const _CashLine(this.label, this.cents, {this.muted = false});
  final String label;
  final int cents;
  final bool muted;

  @override
  Widget build(BuildContext context) => Padding(
    padding: muted ? const EdgeInsets.symmetric(vertical: 2) : EdgeInsets.zero,
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 15, color: muted ? KColors.muted : KColors.text)),
        ),
        const SizedBox(width: 12),
        MoneyText(cents, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
