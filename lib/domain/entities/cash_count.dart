/// Ein Kassensturz: gezähltes Bargeld gegen die Soll-Kasse zu diesem Zeitpunkt.
class CashCount {
  const CashCount({
    required this.id,
    required this.countedCents,
    required this.expectedCents,
    required this.adjustmentCents,
    required this.createdAt,
  });

  final int id;
  final int countedCents;
  final int expectedCents;

  /// Gebuchter Ausgleich (0 = Differenz wurde stehen gelassen).
  final int adjustmentCents;
  final DateTime createdAt;

  /// Positiv = Überschuss, negativ = Fehlbetrag.
  int get differenceCents => countedCents - expectedCents;
  bool get settled => adjustmentCents != 0;
}
