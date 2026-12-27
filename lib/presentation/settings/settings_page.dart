import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final beverageCount = ref.watch(beveragesProvider).value?.length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Preise, Getränke & Kassen-Einstellungen',
          subtitle: 'Admin-Bereich • Kassenführung & Systemsteuerung',
          trailing: settings.pinEnabled
              ? ActionChip(
                  avatar: const Icon(Icons.lock_outline, size: 16),
                  label: const Text('PIN-geschützt • Sperren'),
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
                ? ListView(
                    children: [
                      SizedBox(
                        height: 260.0 + 101 * beverageCount,
                        child: _BeveragesCard(settings: settings),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(height: 640, child: _CashCard(settings: settings)),
                      const SizedBox(height: 16),
                      SizedBox(height: 760, child: _SystemCard(settings: settings)),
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
    return SectionCard(
      icon: Icons.coffee_outlined,
      title: 'Getränke & Preise',
      subtitle: 'Produkte verwalten & Preise anpassen (Schritte à 10 ct)',
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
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
                      TonalIconButton(icon: Icons.remove, tooltip: '−10 ct', onPressed: () => _step(ref, b, -10)),
                      TonalIconButton(icon: Icons.add, tooltip: '+10 ct', onPressed: () => _step(ref, b, 10)),
                      TonalIconButton(
                        icon: Icons.edit_outlined,
                        tooltip: 'Bearbeiten',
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
            label: const Text('Neues Getränk hinzufügen'),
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
      text: widget.settings.countedCashCents == null
          ? ''
          : formatCents(widget.settings.countedCashCents!).replaceAll(' €', ''),
    );
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bargeld gezählt'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(suffixText: '€', hintText: 'z. B. 248,00'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(context, parseCents(ctrl.text)), child: const Text('Übernehmen')),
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
      showMessage(context, 'Bitte Zweck und Betrag angeben');
      return;
    }
    await ref.read(expenseRepoProvider).insert(purpose: purpose, amountCents: cents.abs());
    _purpose.clear();
    _amount.clear();
    if (mounted) showMessage(context, 'Ausgabe verbucht: $purpose ${formatCents(-cents.abs())}');
  }

  @override
  Widget build(BuildContext context) {
    final expected = ref.watch(totalBalanceProvider).value ?? 0;
    final status = CashStatus(expectedCents: expected, countedCents: widget.settings.countedCashCents);
    final expenses = ref.watch(recentExpensesProvider).value ?? const <Expense>[];
    const big = TextStyle(fontSize: 26, fontWeight: FontWeight.w700);
    return SectionCard(
      icon: Icons.point_of_sale_outlined,
      title: 'Kassenbestand & Einkäufe',
      subtitle: 'Bargeldabgleich & Kassenbuch',
      child: ListView(
        children: [
          const Text('Soll-Kasse (Nutzerguthaben):', style: TextStyle(color: KColors.muted)),
          MoneyText(expected, style: big),
          const SizedBox(height: 8),
          const Text('Realer Bargeldbestand:', style: TextStyle(color: KColors.muted)),
          InkWell(
            onTap: _countCash,
            child: Row(
              children: [
                Text(
                  status.countedCents == null ? 'nicht gezählt' : formatCents(status.countedCents!),
                  style: status.countedCents == null ? const TextStyle(color: KColors.muted, fontSize: 18) : big,
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit_outlined, size: 20, color: KColors.brass),
              ],
            ),
          ),
          if (status.differenceCents != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: KColors.surfaceAlt, borderRadius: BorderRadius.circular(4)),
                  child: MoneyText(status.differenceCents!, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Text(
                  status.differenceCents! >= 0 ? 'Differenz (Überschuss)' : 'Differenz (Fehlbetrag)',
                  style: const TextStyle(color: KColors.muted),
                ),
              ],
            ),
          ],
          const Divider(height: 28),
          const Text('Ausgabe verbuchen', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Text('Einkäufe wie Bohnen, Milch, Entkalker', style: TextStyle(color: KColors.muted, fontSize: 15)),
          const SizedBox(height: 10),
          const Text('Zweck / Artikel', style: TextStyle(fontSize: 15)),
          const SizedBox(height: 4),
          TextField(
            controller: _purpose,
            decoration: const InputDecoration(hintText: 'Kaffeebohnen'),
          ),
          const SizedBox(height: 8),
          const Text('Betrag (€)', style: TextStyle(fontSize: 15)),
          const SizedBox(height: 4),
          TextField(
            controller: _amount,
            decoration: const InputDecoration(hintText: '18,50'),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _bookExpense,
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Ausgabe verbuchen'),
          ),
          const SizedBox(height: 14),
          const Text('Letzte Ausgaben:', style: TextStyle(fontWeight: FontWeight.w600)),
          for (final x in expenses)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: Text(
                      '${x.createdAt.day.toString().padLeft(2, '0')}.${x.createdAt.month.toString().padLeft(2, '0')}.',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  Expanded(child: Text(x.purpose, style: const TextStyle(fontSize: 15))),
                  MoneyText(-x.amountCents, style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SystemCard extends ConsumerWidget {
  const _SystemCard({required this.settings});
  final AppSettings settings;

  static const _timeouts = {
    0: 'Aus',
    15: '15 Sekunden',
    30: '30 Sekunden',
    60: '1 Minute',
    120: '2 Minuten',
    300: '5 Minuten',
  };

  Future<void> _export(BuildContext context, WidgetRef ref, DateTime month) async {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final summaries = await ref
        .read(memberRepoProvider)
        .watchSummaries(now: to.subtract(const Duration(seconds: 1)))
        .first;
    final entries = await ref.read(ledgerRepoProvider).entriesBetween(from, to);
    final expenses = await ref.read(expenseRepoProvider).between(from, to);
    final csv = MonthlyCsvBuilder().build(
      month: from,
      members: summaries,
      entries: entries,
      expenses: expenses,
      memberNames: {for (final s in summaries) s.member.id: s.member.fullName},
    );
    final name = 'kaffeepott-${from.year}-${from.month.toString().padLeft(2, '0')}.csv';
    try {
      final path = await ref.read(exportServiceProvider).writeText(name, csv);
      if (context.mounted) showMessage(context, 'Gespeichert: $path');
    } catch (e) {
      if (context.mounted) showMessage(context, 'Export fehlgeschlagen: $e');
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final path = await ref.read(backupServiceProvider).backupNow();
    if (context.mounted) showMessage(context, path == null ? 'Backup fehlgeschlagen' : 'Backup: $path');
  }

  Future<void> _changePin(BuildContext context, WidgetRef ref) async {
    final first = await showPinEntry(context, title: 'Neue Admin-PIN');
    if (first == null || !context.mounted) return;
    final second = await showPinEntry(context, title: 'PIN wiederholen');
    if (second == null || !context.mounted) return;
    if (first != second) {
      showMessage(context, 'PINs stimmen nicht überein');
      return;
    }
    await _saveSettings(ref, settings, adminPin: first);
    ref.read(adminUnlockedProvider.notifier).set(true);
    if (context.mounted) showMessage(context, 'Admin-PIN gesetzt');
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Speichern')),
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
    String monthLabel(DateTime m) => '${m.month.toString().padLeft(2, '0')}/${m.year}';
    const h = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);
    const sub = TextStyle(color: KColors.muted, fontSize: 15);

    return SectionCard(
      icon: Icons.tune,
      title: 'System & Export',
      subtitle: 'Schwellenwerte, Berichte & Display',
      child: ListView(
        children: [
          const Text('Guthaben-Warnung', style: h),
          const Text('Warnung bei Kontostand:', style: sub),
          const SizedBox(height: 6),
          Row(
            children: [
              TonalIconButton(
                icon: Icons.remove,
                onPressed: () => _saveSettings(ref, settings, warnThresholdCents: settings.warnThresholdCents - 50),
              ),
              Expanded(
                child: Text(
                  '< ${formatCents(settings.warnThresholdCents)}',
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
          const Text('Kachel in Strichliste rot/warnend markieren', style: sub),
          const Divider(height: 28),
          const Text('Daten-Export', style: h),
          const Text('Monatsabrechnung als CSV (USB-Stick, sonst lokaler Ordner)', style: sub),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _export(context, ref, thisMonth),
            icon: const Icon(Icons.download),
            label: Text('CSV-Export ${monthLabel(thisMonth)}'),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: () => _export(context, ref, lastMonth),
            child: Text('Vormonat ${monthLabel(lastMonth)} exportieren'),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => _backup(context, ref),
            icon: const Icon(Icons.backup_outlined),
            label: const Text('Datenbank-Backup jetzt'),
          ),
          const Divider(height: 28),
          const Text('Display-Optionen', style: h),
          const Text('Anzeigegröße (passt sich automatisch an die Bildschirmgröße an):', style: sub),
          const SizedBox(height: 6),
          Row(
            children: [
              TonalIconButton(
                icon: Icons.text_decrease,
                tooltip: 'Kleiner',
                onPressed: settings.uiScalePercent <= 70
                    ? null
                    : () => _saveSettings(ref, settings, uiScalePercent: settings.uiScalePercent - 10),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => _saveSettings(ref, settings, uiScalePercent: 100),
                  child: Text(
                    settings.uiScalePercent == 100 ? 'Automatisch' : 'Automatisch × ${settings.uiScalePercent} %',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              TonalIconButton(
                icon: Icons.text_increase,
                tooltip: 'Größer',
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
              title: const Text('Bildschirm dauerhaft an lassen (Kiosk-Modus)'),
              value: settings.keepScreenOn,
              onChanged: (v) => _saveSettings(ref, settings, keepScreenOn: v),
            ),
          const Text('Auto-Rückkehr zur Strichliste nach Inaktivität:', style: sub),
          const SizedBox(height: 6),
          DropdownButtonFormField<int>(
            initialValue: _timeouts.containsKey(settings.inactivityTimeoutSeconds)
                ? settings.inactivityTimeoutSeconds
                : 30,
            items: [for (final e in _timeouts.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => _saveSettings(ref, settings, inactivityTimeoutSeconds: v),
          ),
          const Divider(height: 28),
          const Text('Zugang & Kiosk', style: h),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.pin_outlined),
            title: Text(settings.pinEnabled ? 'Admin-PIN ändern' : 'Admin-PIN festlegen'),
            subtitle: const Text('Schützt Mitglieder & Einstellungen'),
            onTap: () => _changePin(context, ref),
            trailing: settings.pinEnabled
                ? TextButton(
                    onPressed: () => _saveSettings(ref, settings, clearPin: true),
                    child: const Text('Entfernen'),
                  )
                : null,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.qr_code_2),
            title: const Text('PayPal-Link für QR-Code'),
            subtitle: Text(settings.paypalLink?.isNotEmpty == true ? settings.paypalLink! : 'nicht hinterlegt'),
            onTap: () => _editText(
              context,
              ref,
              'PayPal-Link (z. B. https://paypal.me/name)',
              settings.paypalLink,
              (v) => _saveSettings(ref, settings, paypalLink: v),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: const Text('Standortname'),
            subtitle: Text(settings.kioskName),
            onTap: () => _editText(
              context,
              ref,
              'Standortname',
              settings.kioskName,
              (v) => _saveSettings(ref, settings, kioskName: v.isEmpty ? 'Kaffeemaschine' : v),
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
  String? paypalLink,
  int? countedCashCents,
  String? kioskName,
  int? uiScalePercent,
}) => ref
    .read(settingsRepoProvider)
    .save(
      s.copyWith(
        warnThresholdCents: warnThresholdCents,
        keepScreenOn: keepScreenOn,
        inactivityTimeoutSeconds: inactivityTimeoutSeconds,
        adminPin: adminPin,
        clearPin: clearPin,
        paypalLink: paypalLink,
        countedCashCents: countedCashCents,
        kioskName: kioskName,
        uiScalePercent: uiScalePercent,
      ),
    );
