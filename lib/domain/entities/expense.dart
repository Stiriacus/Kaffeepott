/// Ausgabe aus der Kaffeekasse (Kassenbuch), z. B. Bohnen oder Milch.
class Expense {
  const Expense({
    required this.id,
    required this.purpose,
    required this.amountCents,
    required this.createdAt,
  });

  final int id;
  final String purpose;

  /// Positiver Betrag in Cent, der die Kasse verlassen hat.
  final int amountCents;
  final DateTime createdAt;
}
