/// Verkaufte Menge und Erlös eines Getränks in einem Zeitraum.
class BeverageStat {
  const BeverageStat({required this.name, required this.count, required this.revenueCents});
  final String name;
  final int count;
  final int revenueCents;
}

/// Getränkeerlös und Einkäufe eines Monats (ohne stornierte Buchungen).
class MonthTotals {
  const MonthTotals({required this.month, required this.revenueCents, required this.expensesCents});
  final DateTime month;
  final int revenueCents;
  final int expensesCents;
  int get resultCents => revenueCents - expensesCents;
}

/// Verbrauch einer Person in einem Zeitraum (nur für die optionale Rangliste).
class MemberStat {
  const MemberStat({required this.name, required this.count});
  final String name;
  final int count;
}
