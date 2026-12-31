import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../theme.dart';
import 'l10n.dart';

// Phosphor Icons (MIT): Die Schriftdateien kommen aus dem Paket
// `phosphor_flutter`. Dessen Dart-Klassen erweitern `IconData`, was in aktuellen
// Flutter-Versionen nicht mehr erlaubt ist. Deshalb werden die Icons hier
// direkt per Codepoint angelegt.
const _pkg = 'phosphor_flutter';

/// Auswahl an Getränke-Icons. Die Schlüssel werden in der Datenbank
/// gespeichert – bestehende Schlüssel nie umbenennen.
const beverageIconChoices = <String, IconData>{
  'coffee': IconData(0xe1c2, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'espresso': IconData(0xe1c2, fontFamily: 'PhosphorFill', fontPackage: _pkg),
  'cappuccino': IconData(0xe8e4, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'bean': IconData(0xe1c0, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'latte': IconData(0xedd0, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'tea': IconData(0xe8e6, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'herbal': IconData(0xe2da, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'chocolate': IconData(0xe8e4, fontFamily: 'PhosphorFill', fontPackage: _pkg),
  'milk': IconData(0xeabe, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'iced': IconData(0xe5aa, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'hot': IconData(0xe242, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'water': IconData(0xe210, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'juice': IconData(0xed36, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'soda': IconData(0xe7b0, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'beer': IconData(0xeb62, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'wine': IconData(0xe6b2, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'sparkling': IconData(0xeaca, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'other': IconData(0xe31c, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'cookie': IconData(0xe6ca, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'cake': IconData(0xe780, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'bread': IconData(0xe81c, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'icecream': IconData(0xe804, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'popcorn': IconData(0xeb4e, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
  'star': IconData(0xe46a, fontFamily: 'PhosphorRegular', fontPackage: _pkg),
};

IconData beverageIcon(String key) => beverageIconChoices[key] ?? beverageIconChoices['coffee']!;

/// Icon-Schaltfläche mit leicht getönter Fläche, damit sie auf Touch-
/// Bildschirmen klar als Button erkennbar ist (mind. 48 dp).
class TonalIconButton extends StatelessWidget {
  const TonalIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 48,
    this.color = KColors.text,
  });
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(3),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: Size(size, size),
        backgroundColor: KColors.surfaceAlt,
        foregroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: KRadius.controlBorder),
      ),
    ),
  );
}

/// Gedeckte, warme Avatar-Töne (Hintergrund, Schrift): Sand, Salbei,
/// Terrakotta, Schiefer, Ocker, Pflaume. Kontrast der Schrift ≥ 4,5:1.
const _avatarTones = <(Color, Color)>[
  (Color(0xFFE9DCC6), Color(0xFF5E4A2C)), // Sand
  (Color(0xFFD5E0D2), Color(0xFF3A5440)), // Salbei
  (Color(0xFFEED3C7), Color(0xFF7E3D2B)), // Terrakotta
  (Color(0xFFD6DDE3), Color(0xFF384A59)), // Schiefer
  (Color(0xFFEFE0BE), Color(0xFF6E5118)), // Ocker
  (Color(0xFFE3D6DE), Color(0xFF5F4254)), // Pflaume
];

/// Initialen-Kreis. Mit [seed] (z. B. Mitglieds-ID) bekommt jede Person
/// dauerhaft denselben Farbton – das Auge findet den eigenen Namen schneller.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.initials, {super.key, this.size = 32, this.seed});
  final String initials;
  final double size;
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = seed == null ? (KColors.surfaceAlt, KColors.text) : _avatarTones[seed! % _avatarTones.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

/// Fläche (Kachel/Panel) mit 8-px-Radius, feinem Rahmen und warmem Schatten.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = EdgeInsets.zero, this.color = KColors.surface});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    decoration: panelDecoration(color: color),
    foregroundDecoration: panelBorder,
    clipBehavior: Clip.antiAlias,
    child: Material(
      type: MaterialType.transparency,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Tabellenzeile mit Zebra-Streifen und feiner Trennlinie (nicht nach der
/// letzten Zeile). Einheitliches Padding 8 × 10 px.
class ZebraRow extends StatelessWidget {
  const ZebraRow({
    super.key,
    required this.index,
    required this.isLast,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
  });
  final int index;
  final bool isLast;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: index.isOdd ? KColors.zebra : null,
      border: isLast ? null : const Border(bottom: BorderSide(color: KColors.rowDivider)),
    ),
    child: child,
  );
}

/// Kompakte Tabelle aus [ZebraRow]s mit Rahmen (für kurze Listen in Panels).
class ZebraTable extends StatelessWidget {
  const ZebraTable({super.key, required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(borderRadius: KRadius.controlBorder),
    // Rahmen im Vordergrund, damit die Zebra-Streifen nicht überstehen.
    foregroundDecoration: BoxDecoration(
      border: Border.all(color: KColors.rowDivider),
      borderRadius: KRadius.controlBorder,
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ZebraRow(index: i, isLast: i == rows.length - 1, child: rows[i]),
      ],
    ),
  );
}

/// Betrag mit Vorzeichen; schwarz bei Plus, rostrot bei Minus.
class MoneyText extends StatelessWidget {
  const MoneyText(this.cents, {super.key, this.style, this.colorPositive = false});
  final int cents;
  final TextStyle? style;

  /// Positive Beträge grün statt schwarz (z. B. Einzahlungen in der Historie).
  final bool colorPositive;

  @override
  Widget build(BuildContext context) {
    final color = cents < 0 ? KColors.negative : (colorPositive && cents > 0 ? KColors.positive : KColors.text);
    return Text(
      formatCents(cents, signed: true),
      style: (style ?? const TextStyle()).copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!, style: const TextStyle(color: KColors.muted)),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
    this.expand = true,
  });
  final IconData icon;

  /// `true`: füllt die verfügbare Höhe, der Inhalt scrollt selbst.
  /// `false`: so hoch wie der Inhalt (z. B. in einer scrollenden Seite).
  final bool expand;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Panel(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: KColors.brassTint, borderRadius: KRadius.controlBorder),
                child: Icon(icon, size: 22, color: KColors.brass),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(subtitle!, style: const TextStyle(color: KColors.muted, fontSize: 15)),
            ),
          const Divider(height: 24),
          if (expand) Expanded(child: child) else child,
        ],
      ),
    ),
  );
}

/// Storno-Schaltfläche am Zeilenende. Ohne [onPressed] bleibt der Platz frei,
/// damit die Beträge untereinander stehen.
class ReverseButton extends StatelessWidget {
  const ReverseButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => onPressed == null
      ? const SizedBox(width: 54, height: 54)
      : TonalIconButton(icon: Icons.undo, tooltip: context.l10n.reverseAction, onPressed: onPressed);
}

Future<bool> confirmReversal(BuildContext context, String label, String amount) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.reverseTitle),
      content: SizedBox(width: 400, child: Text(l.reverseHint(label, amount))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.reverseAction)),
      ],
    ),
  );
  return ok ?? false;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3), width: 480));
}

String formatDateTime(BuildContext context, DateTime t, {DateTime? now}) {
  final l = context.l10n;
  final locale = Localizations.localeOf(context).toString();
  now ??= DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final time = l.timeSuffix(DateFormat.Hm(locale).format(t));
  if (day == today) return l.dateToday(time);
  if (day == today.subtract(const Duration(days: 1))) return l.dateYesterday(time);
  return '${DateFormat.Md(locale).format(t)}, $time';
}

/// Kurzes Datum (z. B. „24.12.“ bzw. „12/24“).
String formatShortDate(BuildContext context, DateTime t) =>
    DateFormat.Md(Localizations.localeOf(context).toString()).format(t);
