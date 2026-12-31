/// Abstrakte Schnittstellen der Persistenz. Die Domain-Schicht kennt nur
/// diese Interfaces, nie die konkrete Datenbank.
library;

import '../entities/app_settings.dart';
import '../entities/beverage.dart';
import '../entities/cash_count.dart';
import '../entities/expense.dart';
import '../entities/ledger_entry.dart';
import '../entities/member.dart';
import '../entities/statistics.dart';

abstract interface class MemberRepository {
  /// Mitglieder inkl. Kennzahlen, alphabetisch: standardmäßig die aktiven
  /// und inaktiven, mit [archived] nur die archivierten.
  Stream<List<MemberSummary>> watchSummaries({required DateTime now, bool archived = false});

  /// Kennzahlen zum Ende von [month] (Kontostand am Monatsende, Getränke
  /// nur aus diesem Monat) – für die Monatsabrechnung.
  Future<List<MemberSummary>> summariesForMonth(DateTime month, {bool archived = false});
  Future<Member?> findById(int id);
  Future<int> insert({
    required String firstName,
    required String lastName,
    String? shortName,
    int? favoriteBeverageId,
    bool active = true,
  });
  Future<void> update(Member member);
  Future<bool> hasEntries(int memberId);
  Future<void> delete(int memberId);
  Future<void> archive(int memberId);

  /// Holt ein archiviertes Mitglied zurück (aktiv).
  Future<void> restore(int memberId);
}

abstract interface class BeverageRepository {
  Stream<List<Beverage>> watchActive();
  Future<List<Beverage>> listActive();
  Future<Beverage?> findById(int id);
  Future<int> insert({required String name, required int priceCents, String icon});
  Future<void> update(Beverage beverage);
  Future<void> deactivate(int id);

  /// Speichert die Reihenfolge wie in [ids].
  Future<void> reorder(List<int> ids);
}

abstract interface class LedgerRepository {
  Future<LedgerEntry> append({
    required int memberId,
    required int amountCents,
    required EntryType type,
    int? beverageId,
    String? beverageName,
    int? reversesEntryId,
    String? note,
    DateTime? at,
  });
  Future<LedgerEntry?> findById(int id);

  /// Fügt eine Gegenbuchung ein und markiert [original] atomar als storniert.
  /// Gibt `null` zurück, wenn die Buchung bereits storniert war.
  Future<LedgerEntry?> reverse(LedgerEntry original, {DateTime? at});
  Future<int> balanceOf(int memberId);

  /// Bargeldbewegungen aus dem Journal (siehe [CashFlow]).
  Future<CashFlow> cashFlow();
  Stream<CashFlow> watchCashFlow();

  /// Letzte, noch nicht stornierte Getränkebuchung eines Mitglieds.
  Future<LedgerEntry?> lastOpenPurchase(int memberId);
  Stream<List<LedgerEntry>> watchRecent(int memberId, {int limit = 20});
  Future<List<LedgerEntry>> entriesBetween(DateTime from, DateTime to);
}

abstract interface class ExpenseRepository {
  Future<Expense> insert({required String purpose, required int amountCents, String? buyer, DateTime? at});

  /// Gegenbuchung zu einer Ausgabe. `null`, wenn sie bereits storniert ist.
  Future<Expense?> reverse(Expense original, {DateTime? at});
  Stream<List<Expense>> watchRecent({int limit = 10});
  Future<List<Expense>> between(DateTime from, DateTime to);

  /// Summe aller Ausgaben (bar aus der Kasse bezahlt).
  Stream<int> watchTotal();
}

/// Was laut Journal in die Kasse geflossen ist.
class CashFlow {
  const CashFlow({required this.depositsCents, required this.correctionsCents, required this.memberBalancesCents});

  /// Bareinzahlungen inkl. Startguthaben (abzüglich etwaiger Stornos davon).
  final int depositsCents;

  /// Korrekturen: Gutschrift = Bareinzahlung, Abzug = Barauszahlung.
  final int correctionsCents;

  /// Summe der Guthaben aller Mitglieder, auch archivierter
  /// (Verbindlichkeit der Kasse gegenüber den Mitgliedern).
  final int memberBalancesCents;
}

abstract interface class CashCountRepository {
  /// Speichert eine Zählung samt aktueller Soll-Kasse. Mit [settle] wird die
  /// Differenz als Ausgleich gebucht, danach stimmt die Soll-Kasse.
  Future<CashCount> insert({required int countedCents, bool settle = false, DateTime? at});
  Stream<List<CashCount>> watchRecent({int limit = 50});
  Future<List<CashCount>> between(DateTime from, DateTime to);

  /// Summe aller Ausgleichsbuchungen.
  Stream<int> watchAdjustments();
}

abstract interface class StatisticsRepository {
  Stream<List<BeverageStat>> watchBeverages(DateTime from, DateTime to);

  /// Die [count] Monate bis einschließlich [last], ältester zuerst.
  Stream<List<MonthTotals>> watchMonths(DateTime last, {int count = 6});
  Stream<List<MemberStat>> watchMembers(DateTime from, DateTime to, {int limit = 10});
}

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}
