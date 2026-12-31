/// Ausgabe aus der Kaffeekasse (Kassenbuch), z. B. Bohnen oder Milch. Das
/// Geld verlässt die Kasse bar; Mitgliedskonten bleiben unberührt.
class Expense {
  const Expense({
    required this.id,
    required this.purpose,
    required this.amountCents,
    required this.createdAt,
    this.buyer,
    this.reversesExpenseId,
    this.reversed = false,
  });

  final int id;
  final String purpose;

  /// Betrag in Cent, der die Kasse verlassen hat (negativ bei Storno).
  final int amountCents;
  final DateTime createdAt;

  /// Wer eingekauft hat – nur zur Information.
  final String? buyer;

  /// Bei einem Storno: die stornierte Ausgabe.
  final int? reversesExpenseId;
  bool get isReversal => reversesExpenseId != null;

  /// `true`, wenn diese Ausgabe bereits storniert wurde.
  final bool reversed;
}
