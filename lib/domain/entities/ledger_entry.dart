/// Art einer Buchung im Ledger.
enum EntryType {
  /// Getränkebezug (negativer Betrag).
  purchase,

  /// Bareinzahlung (positiver Betrag).
  deposit,

  /// Manuelle Korrektur bzw. Auszahlung (beliebiges Vorzeichen).
  correction,

  /// Storno einer anderen Buchung (Gegenbuchung).
  reversal,

  /// Startguthaben beim Anlegen eines Mitglieds.
  opening,
}

/// Eine unveränderliche Buchung. Kontostände werden nie überschrieben, sondern
/// immer als Summe aller Buchungen berechnet.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.memberId,
    required this.amountCents,
    required this.type,
    required this.createdAt,
    this.beverageId,
    this.beverageName,
    this.reversesEntryId,
    this.reversesType,
    this.reversed = false,
    this.note,
  });

  final int id;
  final int memberId;

  /// Vorzeichenbehafteter Betrag in Cent (+ = Guthaben steigt).
  final int amountCents;
  final EntryType type;
  final DateTime createdAt;
  final int? beverageId;

  /// Getränkename zum Buchungszeitpunkt (bleibt auch nach Umbenennung gleich).
  final String? beverageName;

  /// Bei [EntryType.reversal]: die stornierte Buchung.
  final int? reversesEntryId;

  /// Bei [EntryType.reversal]: Art der stornierten Buchung.
  final EntryType? reversesType;

  /// Art, zu der die Buchung zählt – ein Storno zählt wie sein Original.
  EntryType get effectiveType => reversesType ?? type;

  /// `true`, wenn diese Buchung bereits storniert wurde.
  final bool reversed;
  final String? note;
}
