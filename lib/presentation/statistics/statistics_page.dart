import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../domain/entities/statistics.dart';
import '../common/l10n.dart';
import '../common/ui_scale.dart';
import '../common/widgets.dart';
import '../providers.dart';
import '../theme.dart';

/// Monatsstatistik: Verbrauch pro Getränk, Erlös gegen Einkäufe und
/// (nur wenn eingeschaltet) eine Rangliste der Personen.
class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  late DateTime _month = _current;

  static DateTime get _current {
    final n = DateTime.now();
    return DateTime(n.year, n.month);
  }

  void _step(int delta) => setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final drinks = ref.watch(beverageStatsProvider(_month)).value ?? const <BeverageStat>[];
    final months = ref.watch(monthTotalsProvider(_month)).value ?? const <MonthTotals>[];
    final ranking = ref.watch(settingsProvider).value?.showRanking ?? false;
    final total = months.isEmpty ? MonthTotals(month: _month, revenueCents: 0, expensesCents: 0) : months.last;
    final portrait = isPortrait(context);

    final tiles = [
      _StatTile(l.statsDrinks, Text('${drinks.fold<int>(0, (a, d) => a + d.count)}', style: _big)),
      _StatTile(l.statsRevenue, Text(formatCents(total.revenueCents), style: _big)),
      _StatTile(l.statsExpenses, Text(formatCents(total.expensesCents), style: _big)),
      _StatTile(l.statsResult, MoneyText(total.resultCents, style: _big)),
    ];
    final byDrink = SectionCard(
      expand: false,
      icon: Icons.coffee_outlined,
      title: l.statsByDrink,
      child: drinks.isEmpty
          ? Text(l.statsEmpty, style: const TextStyle(color: KColors.muted))
          : _BarList([for (final d in drinks) (d.name, d.count, formatCents(d.revenueCents))]),
    );
    final byMonth = SectionCard(expand: false, icon: Icons.bar_chart, title: l.statsMonths, child: _MonthTable(months));
    final left = [
      byDrink,
      if (ranking) ...[const SizedBox(height: 16), _Ranking(_month)],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: l.statsTitle,
          subtitle: l.statsSubtitle,
          trailing: Row(
            children: [
              TonalIconButton(icon: Icons.chevron_left, tooltip: l.previousMonth, onPressed: () => _step(-1)),
              SizedBox(
                width: 160,
                child: Text(
                  DateFormat.yMMMM(Localizations.localeOf(context).toString()).format(_month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
              TonalIconButton(
                icon: Icons.chevron_right,
                tooltip: l.nextMonth,
                onPressed: _month.isBefore(_current) ? () => _step(1) : null,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            children: [
              Row(
                children: [
                  for (var i = 0; i < tiles.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tiles[i]),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (portrait) ...[
                ...left,
                const SizedBox(height: 16),
                byMonth,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left),
                    ),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: byMonth),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  static const _big = TextStyle(fontSize: 26, fontWeight: FontWeight.w700);
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: KColors.muted, fontSize: 15)),
        const SizedBox(height: 2),
        FittedBox(fit: BoxFit.scaleDown, child: value),
      ],
    ),
  );
}

class _Ranking extends ConsumerWidget {
  const _Ranking(this.month);
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(memberStatsProvider(month)).value ?? const <MemberStat>[];
    return SectionCard(
      expand: false,
      icon: Icons.emoji_events_outlined,
      title: context.l10n.statsRanking,
      child: people.isEmpty
          ? Text(context.l10n.statsEmpty, style: const TextStyle(color: KColors.muted))
          : _BarList([for (final p in people) (p.name, p.count, null)]),
    );
  }
}

/// Balken ab der linken Kante, Länge relativ zu [max].
class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.max, this.color = KColors.chartRevenue});
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    alignment: Alignment.centerLeft,
    widthFactor: max <= 0 ? 0 : (value / max).clamp(0.0, 1.0),
    child: Container(
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
      ),
    ),
  );
}

/// Name, Balken und Anzahl je Zeile, optional mit Betrag.
class _BarList extends StatelessWidget {
  const _BarList(this.rows);
  final List<(String, int, String?)> rows;

  @override
  Widget build(BuildContext context) {
    final max = rows.fold<int>(0, (a, r) => r.$2 > a ? r.$2 : a);
    return Column(
      children: [
        for (final (name, count, amount) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
                    Text('$count', style: _number.copyWith(fontWeight: FontWeight.w600)),
                    if (amount != null)
                      SizedBox(
                        width: 96,
                        child: Text(
                          amount,
                          textAlign: TextAlign.right,
                          style: _number.copyWith(color: KColors.muted),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                _Bar(value: count, max: max),
              ],
            ),
          ),
      ],
    );
  }
}

const _number = TextStyle(fontSize: 15, fontFeatures: [FontFeature.tabularFigures()]);

/// Diagramm und Tabelle in einem: je Monat zwei Balken plus die Werte.
class _MonthTable extends StatelessWidget {
  const _MonthTable(this.months);
  final List<MonthTotals> months;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final max = months.fold<int>(0, (a, m) => [a, m.revenueCents, m.expensesCents].reduce((x, y) => x > y ? x : y));
    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 15)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 20,
          children: [legend(KColors.chartRevenue, l.statsRevenue), legend(KColors.chartExpenses, l.statsExpenses)],
        ),
        const SizedBox(height: 10),
        for (final m in months)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox(width: 76, child: Text(DateFormat.yMMM(locale).format(m.month), style: _number)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Bar(value: m.revenueCents, max: max),
                      const SizedBox(height: 2),
                      _Bar(value: m.expensesCents, max: max, color: KColors.chartExpenses),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 84,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatCents(m.revenueCents), style: _number),
                      Text(formatCents(m.expensesCents), style: _number),
                    ],
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l.statsResult, style: const TextStyle(fontSize: 13, color: KColors.muted)),
                      MoneyText(m.resultCents, style: _number.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
