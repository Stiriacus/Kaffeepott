import '../entities/expense.dart';
import '../entities/ledger_entry.dart';
import '../entities/member.dart';

/// Kassenabgleich: Soll-Kasse (Summe der Nutzerguthaben) vs. gezählter
/// Bargeldbestand.
class CashStatus {
  const CashStatus({required this.expectedCents, this.countedCents});
  final int expectedCents;
  final int? countedCents;

  /// Positiv = Überschuss, negativ = Fehlbetrag.
  int? get differenceCents => countedCents == null ? null : countedCents! - expectedCents;
}

/// Erzeugt die CSV-Monatsabrechnung (Semikolon-getrennt, deutsches
/// Zahlenformat – öffnet direkt in Excel/LibreOffice).
class MonthlyCsvBuilder {
  String build({
    required DateTime month,
    required List<MemberSummary> members,
    required List<LedgerEntry> entries,
    required List<Expense> expenses,
    required Map<int, String> memberNames,
  }) {
    final b = StringBuffer();
    final label = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    b.writeln('Kaffeepott Monatsabrechnung;$label');
    b.writeln();
    b.writeln('Mitglied;Kürzel;Aktiv;Getränke im Monat;Einzahlungen im Monat;Verbrauch im Monat;Kontostand');
    for (final s in members) {
      final own = entries.where((e) => e.memberId == s.member.id);
      final deposits = own.where((e) => e.type == EntryType.deposit).fold<int>(0, (a, e) => a + e.amountCents);
      final spent = own
          .where((e) => e.type == EntryType.purchase || e.type == EntryType.reversal)
          .fold<int>(0, (a, e) => a + e.amountCents);
      b.writeln(
        [
          _esc(s.member.fullName),
          _esc(s.member.initials),
          s.member.active ? 'ja' : 'nein',
          s.monthCount,
          _num(deposits),
          _num(-spent),
          _num(s.balanceCents),
        ].join(';'),
      );
    }
    b.writeln();
    b.writeln('Buchungen');
    b.writeln('Zeitpunkt;Mitglied;Art;Beschreibung;Betrag;Storniert');
    for (final e in entries) {
      b.writeln(
        [
          _ts(e.createdAt),
          _esc(memberNames[e.memberId] ?? '#${e.memberId}'),
          e.type.name,
          _esc(e.label),
          _num(e.amountCents),
          e.reversed ? 'ja' : 'nein',
        ].join(';'),
      );
    }
    b.writeln();
    b.writeln('Ausgaben');
    b.writeln('Zeitpunkt;Zweck;Betrag');
    for (final x in expenses) {
      b.writeln([_ts(x.createdAt), _esc(x.purpose), _num(-x.amountCents)].join(';'));
    }
    return b.toString();
  }

  static String _num(int cents) {
    final neg = cents < 0;
    final a = cents.abs();
    return '${neg ? '-' : ''}${a ~/ 100},${(a % 100).toString().padLeft(2, '0')}';
  }

  static String _ts(DateTime t) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${p(t.month)}-${p(t.day)} ${p(t.hour)}:${p(t.minute)}';
  }

  static String _esc(String v) {
    if (v.contains(';') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
