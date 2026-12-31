import '../entities/cash_count.dart';
import '../entities/expense.dart';
import '../entities/ledger_entry.dart';
import '../entities/member.dart';

/// Kassenabgleich. Soll-Kasse = was bar hineingeflossen ist (Einzahlungen,
/// Startguthaben, Korrekturen) minus bar bezahlte Ausgaben, plus gebuchte
/// Ausgleiche aus Kassenstürzen. Getränke-
/// buchungen bewegen kein Bargeld – sie verschieben nur Geld vom Guthaben
/// der Mitglieder zum Kassenüberschuss.
class CashStatus {
  const CashStatus({
    required this.depositsCents,
    required this.correctionsCents,
    required this.expensesCents,
    required this.memberBalancesCents,
    this.adjustmentsCents = 0,
  });

  final int depositsCents;
  final int correctionsCents;

  /// Summe der Ausgaben (positiv).
  final int expensesCents;

  /// Guthaben aller Mitglieder – gehört den Mitgliedern, nicht der Kasse.
  final int memberBalancesCents;

  /// Summe der Ausgleichsbuchungen aus Kassenstürzen.
  final int adjustmentsCents;

  /// Soll-Bargeldbestand.
  int get expectedCents => depositsCents + correctionsCents - expensesCents + adjustmentsCents;

  /// Kassenüberschuss: Bargeld, das nicht als Guthaben verbucht ist
  /// (= verkaufte Getränke minus Einkäufe). Negativ = Kasse im Minus.
  int get surplusCents => expectedCents - memberBalancesCents;
}

/// Spaltenüberschriften und Texte der CSV – kommen aus der Lokalisierung.
class CsvLabels {
  const CsvLabels({
    required this.title,
    required this.member,
    required this.initials,
    required this.active,
    required this.drinksMonth,
    required this.depositsMonth,
    required this.spentMonth,
    required this.balance,
    required this.bookings,
    required this.time,
    required this.type,
    required this.description,
    required this.amount,
    required this.reversed,
    required this.expenses,
    required this.purpose,
    required this.yes,
    required this.no,
    required this.archived,
    required this.buyer,
    required this.cashCounts,
    required this.counted,
    required this.expected,
    required this.difference,
    required this.adjustment,
  });

  final String title, member, initials, active, drinksMonth, depositsMonth, spentMonth, balance;
  final String bookings, time, type, description, amount, reversed, expenses, purpose, yes, no, archived;
  final String buyer, cashCounts, counted, expected, difference, adjustment;
}

/// Erzeugt die CSV-Monatsabrechnung. Feld- und Dezimaltrennzeichen richten
/// sich nach der Sprache (DE: `;` und `,` – öffnet direkt in Excel).
class MonthlyCsvBuilder {
  MonthlyCsvBuilder({
    required this.labels,
    required this.describe,
    required this.typeLabel,
    this.fieldSeparator = ';',
    this.decimalSeparator = ',',
  });

  final CsvLabels labels;

  /// Liefert die lesbare Beschreibung einer Buchung (lokalisiert).
  final String Function(LedgerEntry entry) describe;

  /// Lesbarer Name einer Buchungsart (lokalisiert).
  final String Function(EntryType type) typeLabel;
  final String fieldSeparator;
  final String decimalSeparator;

  String build({
    required DateTime month,
    required List<MemberSummary> members,
    required List<LedgerEntry> entries,
    required List<Expense> expenses,
    required Map<int, String> memberNames,
    List<CashCount> cashCounts = const [],
  }) {
    final l = labels;
    final sep = fieldSeparator;
    final b = StringBuffer();
    final label = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    b.writeln('${_esc(l.title)}$sep$label');
    b.writeln();
    b.writeln(
      [l.member, l.initials, l.active, l.drinksMonth, l.depositsMonth, l.spentMonth, l.balance].map(_esc).join(sep),
    );
    for (final s in members) {
      final own = entries.where((e) => e.memberId == s.member.id);
      final deposits = own.where((e) => e.effectiveType == EntryType.deposit).fold<int>(0, (a, e) => a + e.amountCents);
      final spent = own.where((e) => e.effectiveType == EntryType.purchase).fold<int>(0, (a, e) => a + e.amountCents);
      b.writeln(
        [
          _esc(s.member.fullName),
          _esc(s.member.initials),
          s.member.archived
              ? l.archived
              : s.member.active
              ? l.yes
              : l.no,
          s.monthCount,
          _num(deposits),
          _num(-spent),
          _num(s.balanceCents),
        ].join(sep),
      );
    }
    b.writeln();
    b.writeln(_esc(l.bookings));
    b.writeln([l.time, l.member, l.type, l.description, l.amount, l.reversed].map(_esc).join(sep));
    for (final e in entries) {
      b.writeln(
        [
          _ts(e.createdAt),
          _esc(memberNames[e.memberId] ?? '#${e.memberId}'),
          _esc(typeLabel(e.type)),
          _esc(describe(e)),
          _num(e.amountCents),
          e.reversed ? l.yes : l.no,
        ].join(sep),
      );
    }
    b.writeln();
    b.writeln(_esc(l.expenses));
    b.writeln([l.time, l.purpose, l.amount, l.buyer, l.reversed].map(_esc).join(sep));
    for (final x in expenses) {
      b.writeln(
        [
          _ts(x.createdAt),
          _esc(x.purpose),
          _num(-x.amountCents),
          _esc(x.buyer ?? ''),
          x.reversed ? l.yes : l.no,
        ].join(sep),
      );
    }
    if (cashCounts.isNotEmpty) {
      b.writeln();
      b.writeln(_esc(l.cashCounts));
      b.writeln([l.time, l.counted, l.expected, l.difference, l.adjustment].map(_esc).join(sep));
      for (final c in cashCounts) {
        b.writeln(
          [
            _ts(c.createdAt),
            _num(c.countedCents),
            _num(c.expectedCents),
            _num(c.differenceCents),
            _num(c.adjustmentCents),
          ].join(sep),
        );
      }
    }
    return b.toString();
  }

  String _num(int cents) {
    final neg = cents < 0;
    final a = cents.abs();
    return '${neg ? '-' : ''}${a ~/ 100}$decimalSeparator${(a % 100).toString().padLeft(2, '0')}';
  }

  static String _ts(DateTime t) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${p(t.month)}-${p(t.day)} ${p(t.hour)}:${p(t.minute)}';
  }

  String _esc(String v) {
    if (v.contains(fieldSeparator) || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
