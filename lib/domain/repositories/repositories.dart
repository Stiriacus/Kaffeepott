/// Abstrakte Schnittstellen der Persistenz. Die Domain-Schicht kennt nur
/// diese Interfaces, nie die konkrete Datenbank.
library;

import '../entities/app_settings.dart';
import '../entities/beverage.dart';
import '../entities/expense.dart';
import '../entities/ledger_entry.dart';
import '../entities/member.dart';

abstract interface class MemberRepository {
  /// Alle nicht archivierten Mitglieder inkl. Kennzahlen, alphabetisch.
  Stream<List<MemberSummary>> watchSummaries({required DateTime now});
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
}

abstract interface class BeverageRepository {
  Stream<List<Beverage>> watchActive();
  Future<List<Beverage>> listActive();
  Future<Beverage?> findById(int id);
  Future<int> insert({required String name, required int priceCents, String icon});
  Future<void> update(Beverage beverage);
  Future<void> deactivate(int id);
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
  Future<int> totalBalance();
  Stream<int> watchTotalBalance();

  /// Letzte, noch nicht stornierte Getränkebuchung eines Mitglieds.
  Future<LedgerEntry?> lastOpenPurchase(int memberId);
  Stream<List<LedgerEntry>> watchRecent(int memberId, {int limit = 20});
  Future<List<LedgerEntry>> entriesBetween(DateTime from, DateTime to);
}

abstract interface class ExpenseRepository {
  Future<Expense> insert({required String purpose, required int amountCents, DateTime? at});
  Stream<List<Expense>> watchRecent({int limit = 10});
  Future<List<Expense>> between(DateTime from, DateTime to);
}

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}
