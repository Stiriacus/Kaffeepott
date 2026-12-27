import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/beverage.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/booking.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

/// Bild 1: Strichliste & Schnellbuchung.
class TallyPage extends ConsumerWidget {
  const TallyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final beverages = ref.watch(beveragesProvider).value ?? const <Beverage>[];
    final summaries = ref.watch(memberSummariesProvider);
    final selected = _selectedBeverage(beverages, ref.watch(selectedBeverageProvider), settings);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: 'Strichliste & Schnellbuchung', subtitle: 'Kiosk-Modus • ${settings.kioskName}'),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              for (final b in beverages)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _BeverageChip(
                    beverage: b,
                    selected: b.id == selected?.id,
                    onTap: () => ref.read(selectedBeverageProvider.notifier).set(b.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: summaries.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Fehler: $e')),
            data: (list) {
              final active = list.where((s) => s.member.active).toList();
              if (active.isEmpty) {
                return const Center(
                  child: Text('Noch keine aktiven Mitglieder – unter „Mitglieder“ anlegen.',
                      style: TextStyle(color: KColors.muted)),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 80),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisExtent: 160,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: active.length,
                itemBuilder: (context, i) => _MemberTile(
                  summary: active[i],
                  selected: selected,
                  beverages: beverages,
                  settings: settings,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  static Beverage? _selectedBeverage(List<Beverage> list, int? chosen, AppSettings settings) {
    if (list.isEmpty) return null;
    for (final id in [chosen, settings.defaultBeverageId]) {
      if (id == null) continue;
      for (final b in list) {
        if (b.id == id) return b;
      }
    }
    return list.first;
  }
}

class _BeverageChip extends StatelessWidget {
  const _BeverageChip({required this.beverage, required this.selected, required this.onTap});
  final Beverage beverage;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : KColors.text;
    return Material(
      color: selected ? KColors.copper : KColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? KColors.copper : KColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(children: [
            Icon(beverageIcon(beverage.icon), color: fg, size: 22),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(beverage.name, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                Text(formatCents(beverage.priceCents), style: TextStyle(color: fg, fontSize: 12)),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.summary, required this.selected, required this.beverages, required this.settings});
  final MemberSummary summary;
  final Beverage? selected;
  final List<Beverage> beverages;
  final AppSettings settings;

  Beverage? get _favorite {
    final id = summary.member.favoriteBeverageId;
    if (id == null) return null;
    for (final b in beverages) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> _book(BuildContext context, WidgetRef ref, Beverage? beverage) async {
    if (beverage == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final entry = await ref.read(bookBeverageProvider)(memberId: summary.member.id, beverageId: beverage.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          width: 520,
          duration: Duration(seconds: settings.undoSeconds),
          persist: false, // Undo-Fenster läuft nach X Sekunden ab
          content: Text('${summary.member.fullName}: ${formatCents(entry.amountCents)} (${beverage.name})'),
          action: SnackBarAction(
            label: 'Rückgängig',
            onPressed: () => ref.read(reverseEntryProvider)(entry.id),
          ),
        ));
    } on BookingException catch (e) {
      if (context.mounted) showMessage(context, e.message);
    }
  }

  Future<void> _undoLast(BuildContext context, WidgetRef ref) async {
    final reversal = await ref.read(reverseLastPurchaseProvider)(summary.member.id);
    if (!context.mounted) return;
    showMessage(
      context,
      reversal == null
          ? 'Keine Buchung zum Stornieren'
          : 'Storniert: ${summary.member.fullName} ${formatCents(reversal.amountCents, signed: true)} '
              '(${reversal.beverageName ?? 'Getränk'})',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = summary.balanceCents;
    final warn = balance < settings.warnThresholdCents;
    final fav = _favorite;
    return Material(
      color: warn ? KColors.warning : KColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: warn ? KColors.negative.withValues(alpha: 0.35) : KColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        // Tipp auf die Kachel bucht das Lieblingsgetränk (falls gesetzt).
        onTap: () => _book(context, ref, fav ?? selected),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                InitialsAvatar(summary.member.initials),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(summary.member.fullName,
                      overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
                if (fav != null) Icon(beverageIcon(fav.icon), size: 16, color: KColors.muted),
              ]),
              const SizedBox(height: 6),
              MoneyText(balance, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              Text('Heute: ${summary.todayCount}', style: const TextStyle(fontSize: 12, color: KColors.muted)),
              const Spacer(),
              Row(children: [
                SizedBox(
                  width: 56,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _undoLast(context, ref),
                    child: const Icon(Icons.remove, size: 20),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: selected == null ? null : () => _book(context, ref, selected),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(selected == null ? '' : formatCents(selected!.priceCents)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
