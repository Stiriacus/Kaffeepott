import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../common/l10n.dart';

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

    // Nur ein Getränk: keine Auswahl nötig, „+“ bucht einfach dieses.
    final single = beverages.length == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: context.l10n.tallyTitle,
          subtitle: single
              ? context.l10n.tallySubtitleSingle(
                  kioskNameOf(context.l10n, settings),
                  beverages.first.name,
                  formatCents(beverages.first.priceCents),
                )
              : context.l10n.tallySubtitle(kioskNameOf(context.l10n, settings)),
        ),
        if (!single)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            // Wrap statt Scroll-Leiste: alle Getränke sind sichtbar, im
            // Hochformat brechen sie in mehrere Zeilen um.
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final b in beverages)
                  _BeverageChip(
                    beverage: b,
                    selected: b.id == selected?.id,
                    onTap: () => ref.read(selectedBeverageProvider.notifier).set(b.id),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: summaries.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(context.l10n.errorGeneric('$e'))),
            data: (list) {
              final active = list.where((s) => s.member.active).toList();
              final showFavorites =
                  !single && active.any((s) => beverages.any((b) => b.id == s.member.favoriteBeverageId));
              if (active.isEmpty) {
                return Center(
                  child: Text(context.l10n.tallyEmpty, style: TextStyle(color: KColors.muted)),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 80),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 300,
                  mainAxisExtent: showFavorites ? 250 : 186,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: active.length,
                itemBuilder: (context, i) => _MemberTile(
                  summary: active[i],
                  selected: selected,
                  beverages: beverages,
                  settings: settings,
                  showFavorite: showFavorites,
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
      color: selected ? KColors.espressoDark : KColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? KColors.espressoDark : KColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(beverageIcon(beverage.icon), color: selected ? KColors.brass : fg, size: 28),
              const SizedBox(width: 2),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    beverage.name,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 17),
                  ),
                  Text(formatCents(beverage.priceCents), style: TextStyle(color: fg, fontSize: 14)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({
    required this.summary,
    required this.selected,
    required this.beverages,
    required this.settings,
    required this.showFavorite,
  });
  final MemberSummary summary;
  final Beverage? selected;
  final List<Beverage> beverages;
  final AppSettings settings;

  /// Platz für die Favoriten-Zeile reservieren (sobald irgendein Mitglied
  /// einen Favoriten hat, damit alle Kacheln gleich hoch sind).
  final bool showFavorite;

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
    final l = context.l10n;
    try {
      final entry = await ref.read(bookBeverageProvider)(memberId: summary.member.id, beverageId: beverage.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            width: 520,
            duration: Duration(seconds: settings.undoSeconds),
            persist: false, // Undo-Fenster läuft nach X Sekunden ab
            content: Text(l.tallyBooked(summary.member.fullName, formatCents(entry.amountCents), beverage.name)),
            action: SnackBarAction(label: l.undo, onPressed: () => ref.read(reverseEntryProvider)(entry.id)),
          ),
        );
    } on BookingException catch (e) {
      if (context.mounted) showMessage(context, bookingErrorText(context.l10n, e));
    }
  }

  Future<void> _undoLast(BuildContext context, WidgetRef ref) async {
    final reversal = await ref.read(reverseLastPurchaseProvider)(summary.member.id);
    if (!context.mounted) return;
    showMessage(
      context,
      reversal == null
          ? context.l10n.tallyNothingToReverse
          : context.l10n.tallyReversed(
              summary.member.fullName,
              formatCents(reversal.amountCents, signed: true),
              reversal.beverageName ?? context.l10n.entryBeverage,
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = summary.balanceCents;
    final warn = balance < settings.warnThresholdCents;
    final fav = showFavorite ? _favorite : null;
    return Material(
      color: warn ? KColors.warning : KColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: warn ? KColors.negative.withValues(alpha: 0.35) : KColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialsAvatar(summary.member.initials, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    summary.member.fullName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  // Betrag schrumpft bei Bedarf, statt umzubrechen.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(balance, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  context.l10n.today(summary.todayCount),
                  style: const TextStyle(fontSize: 15, color: KColors.muted),
                ),
              ],
            ),
            const Spacer(),
            if (showFavorite) ...[
              SizedBox(
                height: KTouch.primary,
                child: fav == null
                    ? const SizedBox.shrink()
                    : FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: KColors.brassTint,
                          foregroundColor: KColors.text,
                          side: const BorderSide(color: KColors.brass),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () => _book(context, ref, fav),
                        icon: Icon(beverageIcon(fav.icon), size: 24, color: KColors.brass),
                        label: Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('${fav.name} ${formatCents(fav.priceCents)}'),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              height: KTouch.primary,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 64,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _undoLast(context, ref),
                      child: const Icon(Icons.remove, size: 26),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: selected == null ? null : () => _book(context, ref, selected),
                      icon: const Icon(Icons.add, size: 26),
                      label: Text(selected == null ? '' : formatCents(selected!.priceCents)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
