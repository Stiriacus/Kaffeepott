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

  /// `true`, wenn diese Buchung bereits storniert wurde.
  final bool reversed;
  final String? note;

  String get label {
    switch (type) {
      case EntryType.purchase:
        return beverageName ?? 'Getränk';
      case EntryType.deposit:
        return note == null || note!.isEmpty ? 'Einzahlung' : 'Einzahlung ($note)';
      case EntryType.correction:
        return note == null || note!.isEmpty ? 'Korrektur' : 'Korrektur ($note)';
      case EntryType.reversal:
        return beverageName == null ? 'Storno' : 'Storno $beverageName';
      case EntryType.opening:
        return 'Startguthaben';
    }
  }
}
