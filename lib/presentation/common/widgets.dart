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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.initials, {super.key, this.size = 32});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: KColors.surfaceAlt, shape: BoxShape.circle),
    child: Text(
      initials,
      style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w600, color: KColors.text),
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
  const SectionCard({super.key, required this.icon, required this.title, this.subtitle, required this.child});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: KColors.brassTint, borderRadius: BorderRadius.circular(8)),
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
          Expanded(child: child),
        ],
      ),
    ),
  );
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
