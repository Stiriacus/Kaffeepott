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
class TallyPage extends ConsumerStatefulWidget {
  const TallyPage({super.key});

  @override
  ConsumerState<TallyPage> createState() => _TallyPageState();
}

class _TallyPageState extends ConsumerState<TallyPage> {
  /// Kacheln laufen unter der Getränkeleiste durch → Schatten an der Leiste.
  bool _scrolled = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final beverages = ref.watch(beveragesProvider).value ?? const <Beverage>[];
    final summaries = ref.watch(memberSummariesProvider);
    final selection = ref.watch(tallySelectionProvider);
    final selected = _selectedBeverage(beverages, selection.beverageId, settings);

    // Nur ein Getränk: keine Auswahl nötig, „+“ bucht einfach dieses.
    final single = beverages.length == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kopf + Getränkeleiste bleiben fixiert, nur die Kacheln scrollen.
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(color: KColors.background, boxShadow: _scrolled ? KShadow.stickyBar : const []),
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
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
                  child: _BeverageGrid(
                    beverages: beverages,
                    selectedId: selected?.id,
                    onSelect: (b) => ref.read(tallySelectionProvider.notifier).selectBeverage(b.id),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: summaries.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(context.l10n.errorGeneric('$e'))),
            data: (list) {
              final everyone = list.where((s) => s.member.active).toList();
              // Große Teams: Buchstabenleiste statt langem Scrollen.
              final letters = everyone.length > _letterThreshold
                  ? ({for (final s in everyone) nameLetter(s.member)}.toList()..sort())
                  : const <String>[];
              final letter = letters.contains(selection.letter) ? selection.letter : null;
              final active = letter == null ? everyone : everyone.where((s) => nameLetter(s.member) == letter).toList();
              final showFavorites =
                  !single && everyone.any((s) => beverages.any((b) => b.id == s.member.favoriteBeverageId));
              if (ref.watch(beveragesProvider).hasValue && beverages.isEmpty) {
                return Center(
                  child: Text(context.l10n.tallyNoBeverages, style: const TextStyle(color: KColors.muted)),
                );
              }
              if (active.isEmpty) {
                return Center(
                  child: Text(context.l10n.tallyEmpty, style: const TextStyle(color: KColors.muted)),
                );
              }
              final grid = NotificationListener<ScrollUpdateNotification>(
                onNotification: (n) {
                  final scrolled = n.metrics.pixels > 4;
                  if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
                  return false;
                },
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 80),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 300,
                    mainAxisExtent: showFavorites ? 222 : 166,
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
                ),
              );
              if (letters.isEmpty) return grid;
              return Column(
                children: [
                  _LetterBar(
                    letters: letters,
                    selected: letter,
                    onSelect: ref.read(tallySelectionProvider.notifier).selectLetter,
                  ),
                  Expanded(child: grid),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Ab so vielen aktiven Mitgliedern erscheint die Buchstabenleiste.
  static const _letterThreshold = 12;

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

/// Anfangsbuchstabe für die Buchstabenleiste (Umlaute wie im Telefonbuch).
String nameLetter(Member m) {
  if (m.fullName.isEmpty) return '#';
  final c = m.fullName.characters.first.toUpperCase();
  return const {'Ä': 'A', 'Ö': 'O', 'Ü': 'U'}[c] ?? c;
}

/// Filter nach Anfangsbuchstabe; nur vorhandene Buchstaben, waagerecht
/// scrollbar.
class _LetterBar extends StatelessWidget {
  const _LetterBar({required this.letters, required this.selected, required this.onSelect});
  final List<String> letters;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: KTouch.min + 8,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      children: [
        for (final l in [null, ...letters])
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Material(
              color: l == selected ? KColors.espressoDark : KColors.surfaceAlt,
              borderRadius: KRadius.controlBorder,
              child: InkWell(
                borderRadius: KRadius.controlBorder,
                onTap: () => onSelect(l),
                child: Container(
                  constraints: const BoxConstraints(minWidth: KTouch.min),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: Text(
                    l ?? context.l10n.letterAll,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: l == selected ? Colors.white : KColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Getränkeauswahl als gleichmäßiges Raster: alle Felder gleich breit,
/// Spaltenzahl ergibt sich aus der verfügbaren Breite (min. 180 px).
class _BeverageGrid extends StatelessWidget {
  const _BeverageGrid({required this.beverages, required this.selectedId, required this.onSelect});
  final List<Beverage> beverages;
  final int? selectedId;
  final ValueChanged<Beverage> onSelect;

  static const _minWidth = 170.0;
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    if (beverages.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, c) {
        final maxPerRow = ((c.maxWidth + _gap) / (_minWidth + _gap)).floor().clamp(1, beverages.length);
        // Gleichmäßig verteilen: lieber 3 + 3 als 5 + 1.
        final rows = (beverages.length / maxPerRow).ceil();
        final perRow = (beverages.length / rows).ceil();
        final width = (c.maxWidth - _gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final b in beverages)
              SizedBox(
                width: width,
                height: 68,
                child: _BeverageChip(beverage: b, selected: b.id == selectedId, onTap: () => onSelect(b)),
              ),
          ],
        );
      },
    );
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: selected ? KColors.espressoDark : KColors.surface,
        borderRadius: KRadius.containerBorder,
        border: Border.all(color: selected ? KColors.espressoDark : KColors.hairline),
        // Aktiv: flacher (gedrückt) statt nur andersfarbig.
        boxShadow: selected ? KShadow.pressed : KShadow.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: KRadius.containerBorder,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(beverageIcon(beverage.icon), color: selected ? KColors.brass : fg, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        beverage.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 16, height: 1.15),
                      ),
                      Text(
                        formatCents(beverage.priceCents),
                        style: TextStyle(
                          color: selected ? KColors.onDark : KColors.muted,
                          fontSize: 14,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Zustand einer Kachel: normal, Warnung (unter Schwelle, aber positiv) oder
/// Schulden (unter 0).
enum _Level { ok, warn, debt }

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
    // Vorab lesen: Die Kachel kann verschwinden, solange das Banner steht.
    final reverse = ref.read(reverseEntryProvider);
    final selection = ref.read(tallySelectionProvider.notifier);
    try {
      final entry = await ref.read(bookBeverageProvider)(memberId: summary.member.id, beverageId: beverage.id);
      selection.booked(Duration(seconds: settings.undoSeconds));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            width: 520,
            duration: Duration(seconds: settings.undoSeconds),
            persist: false, // Undo-Fenster läuft nach X Sekunden ab
            content: Text(l.tallyBooked(summary.member.fullName, formatCents(entry.amountCents), beverage.name)),
            action: SnackBarAction(label: l.undo, onPressed: () => reverse(entry.id)),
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
    final level = balance < 0
        ? _Level.debt
        : balance < settings.warnThresholdCents
        ? _Level.warn
        : _Level.ok;
    final fav = showFavorite ? _favorite : null;
    final accent = switch (level) {
      _Level.ok => null,
      _Level.warn => KColors.amber,
      _Level.debt => KColors.negative,
    };
    return Container(
      decoration: panelDecoration(color: level == _Level.debt ? KColors.debtTint : KColors.surface),
      foregroundDecoration: panelBorder,
      child: ClipRRect(
        borderRadius: KRadius.containerBorder,
        child: Stack(
          children: [
            // Akzentbalken links: Ocker = Warnung, Rot = Schulden.
            if (accent != null) Positioned(left: 0, top: 0, bottom: 0, width: 3, child: ColoredBox(color: accent)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      InitialsAvatar(summary.member.initials, size: 38, seed: summary.member.id),
                      const SizedBox(width: 10),
                      Expanded(
                        // Lange Namen: zwei Zeilen statt „Max Musterma…“.
                        child: Text(
                          summary.member.fullName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, height: 1.2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _TodayBadge(count: summary.todayCount, tooltip: context.l10n.today(summary.todayCount)),
                    ],
                  ),
                  // Kontostand steht allein und mittig im freien Raum.
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: MoneyText(balance, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  if (fav != null) ...[
                    SizedBox(
                      height: KTouch.min,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KColors.text,
                          backgroundColor: KColors.brassTint,
                          side: const BorderSide(color: KColors.brass),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () => _book(context, ref, fav),
                        icon: Icon(beverageIcon(fav.icon), size: 22, color: KColors.brass),
                        label: Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('${fav.name} ${formatCents(fav.priceCents)}'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ] else if (showFavorite)
                    const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Sekundär: kompakter, runder Rahmen-Button.
                      SizedBox.square(
                        dimension: KTouch.min,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                            minimumSize: const Size.square(KTouch.min),
                          ),
                          onPressed: () => _undoLast(context, ref),
                          child: const Icon(Icons.remove, size: 22),
                        ),
                      ),
                      // Primär: Pille, rechtsbündig, mit Icon des gewählten Getränks.
                      FilledButton(
                        style: pillButtonStyle.copyWith(minimumSize: const WidgetStatePropertyAll(Size(112, 52))),
                        onPressed: selected == null ? null : () => _book(context, ref, selected),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add, size: 22),
                            if (selected != null) ...[
                              const SizedBox(width: 6),
                              Icon(beverageIcon(selected!.icon), size: 20),
                              const SizedBox(width: 6),
                              Text(
                                formatCents(selected!.priceCents),
                                style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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

/// Dezentes Badge „☕ 2“ – Getränke heute.
class _TodayBadge extends StatelessWidget {
  const _TodayBadge({required this.count, required this.tooltip});
  final int count;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: KColors.surfaceAlt, borderRadius: KRadius.controlBorder),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.coffee_outlined, size: 15, color: KColors.muted),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: KColors.muted,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );
}
