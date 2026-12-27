import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../theme.dart';

const beverageIcons = <String, IconData>{
  'coffee': Icons.coffee_outlined,
  'espresso': Icons.coffee,
  'cappuccino': Icons.local_cafe_outlined,
  'latte': Icons.local_drink_outlined,
  'tea': Icons.emoji_food_beverage_outlined,
  'chocolate': Icons.free_breakfast_outlined,
  'water': Icons.water_drop_outlined,
  'other': Icons.local_bar_outlined,
};

IconData beverageIcon(String key) => beverageIcons[key] ?? Icons.coffee_outlined;

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.initials, {super.key, this.size = 32});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: KColors.avatar, shape: BoxShape.circle),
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
    final color = cents < 0
        ? KColors.negative
        : (colorPositive && cents > 0 ? KColors.positive : KColors.text);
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
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: KColors.copperLight, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: KColors.copper),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
              ]),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(subtitle!, style: const TextStyle(color: KColors.muted, fontSize: 13)),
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

String formatDateTime(DateTime t, {DateTime? now}) {
  now ??= DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final time = '${two(t.hour)}:${two(t.minute)} Uhr';
  if (day == today) return 'Heute, $time';
  if (day == today.subtract(const Duration(days: 1))) return 'Gestern, $time';
  return '${two(t.day)}.${two(t.month)}., $time';
}
