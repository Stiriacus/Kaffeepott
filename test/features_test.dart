import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/data/db/connection.dart';
import 'package:kaffeepott/data/db/database.dart';
import 'package:kaffeepott/data/repositories/drift_repositories.dart';
import 'package:kaffeepott/domain/entities/ledger_entry.dart';
import 'package:kaffeepott/domain/usecases/booking.dart';
import 'package:kaffeepott/domain/usecases/cash_report.dart';
import 'package:kaffeepott/presentation/common/l10n.dart';

void main() {
  late KaffeepottDatabase db;
  late DriftMemberRepository members;
  late DriftBeverageRepository beverages;
  late DriftLedgerRepository ledger;
  late DriftExpenseRepository expenses;
  late DriftCashCountRepository counts;
  late BookBeverage book;
  late int maxId;
  late int kaffeeId;

  setUp(() async {
    db = openInMemoryDatabase();
    members = DriftMemberRepository(db);
    beverages = DriftBeverageRepository(db);
    ledger = DriftLedgerRepository(db);
    expenses = DriftExpenseRepository(db);
    counts = DriftCashCountRepository(db);
    book = BookBeverage(members, beverages, ledger);
    maxId = await CreateMember(members, ledger)(firstName: 'Max', lastName: 'Mustermann');
    kaffeeId = (await beverages.listActive()).firstWhere((b) => b.name == 'Kaffee').id;
  });

  tearDown(() => db.close());

  test('Monatsabrechnung: Folgemonat verändert Vormonat nicht', () async {
    await DepositMoney(ledger)(memberId: maxId, amountCents: 1000, at: DateTime(2026, 2, 1));
    final late = await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 2, 28, 23, 59, 59));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 1));
    await ledger.reverse(late, at: DateTime(2026, 3, 2));

    final feb = (await members.summariesForMonth(DateTime(2026, 2))).single;
    expect(feb.monthCount, 1); // Storno kam erst im März
    expect(feb.balanceCents, 950);
    final mar = (await members.summariesForMonth(DateTime(2026, 3))).single;
    expect(mar.monthCount, 1);
    expect(mar.totalCount, 1);
    expect(mar.balanceCents, 950);
    // Vor der ersten Buchung und vor dem Anlegen: nicht aufgeführt.
    expect(await members.summariesForMonth(DateTime(2026, 1)), isEmpty);
  });

  test('CSV: Storno einer Einzahlung mindert Einzahlungen, nicht den Verbrauch', () async {
    final dep = await DepositMoney(ledger)(memberId: maxId, amountCents: 2000, at: DateTime(2026, 3, 1));
    await ledger.reverse(dep, at: DateTime(2026, 3, 2));
    await DepositMoney(ledger)(memberId: maxId, amountCents: 500, at: DateTime(2026, 3, 3));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 4));
    await expenses.insert(purpose: 'Bohnen', amountCents: 300, buyer: 'Max Mustermann', at: DateTime(2026, 3, 5));
    await counts.insert(countedCents: 150, settle: true, at: DateTime(2026, 3, 6));
    final entries = await ledger.entriesBetween(DateTime(2026, 3), DateTime(2026, 4));
    final l = lookupAppLocalizations(const Locale('de'));
    expect(entryLabel(l, entries[1]), 'Storno Einzahlung');
    final csv =
        MonthlyCsvBuilder(
          labels: csvLabels(l),
          describe: (e) => entryLabel(l, e),
          typeLabel: (t) => entryTypeLabel(l, t),
        ).build(
          month: DateTime(2026, 3),
          members: await members.summariesForMonth(DateTime(2026, 3)),
          entries: entries,
          expenses: await expenses.between(DateTime(2026, 3), DateTime(2026, 4)),
          cashCounts: await counts.between(DateTime(2026, 3), DateTime(2026, 4)),
          memberNames: {maxId: 'Max Mustermann'},
        );
    expect(csv, contains('Max Mustermann;MM;ja;1;5,00;0,50;4,50'));
    expect(csv, contains('Bohnen;-3,00;Max Mustermann;nein'));
    expect(csv, contains('1,50;2,00;-0,50;-0,50'));
  });

  test('Einkauf mindert die Kasse, nicht das Guthaben; Storno nur einmal', () async {
    await DepositMoney(ledger)(memberId: maxId, amountCents: 5000);
    final x = await expenses.insert(purpose: 'Bohnen', amountCents: 1500, buyer: 'Max Mustermann');
    expect(await ledger.balanceOf(maxId), 5000);
    expect((await counts.insert(countedCents: 3500)).differenceCents, 0);

    final reversal = await expenses.reverse(x);
    expect(reversal!.amountCents, -1500);
    expect(await expenses.reverse(x), isNull);
    expect(await expenses.reverse(reversal), isNull);
    expect(await expenses.watchTotal().first, 0);
  });

  test('Kassensturz: nur der Ausgleich verändert die Soll-Kasse', () async {
    await DepositMoney(ledger)(memberId: maxId, amountCents: 1000);
    final open = await counts.insert(countedCents: 900);
    expect((open.expectedCents, open.differenceCents, open.settled), (1000, -100, false));
    final settled = await counts.insert(countedCents: 900, settle: true);
    expect((settled.expectedCents, settled.adjustmentCents), (1000, -100));
    final after = await counts.insert(countedCents: 900);
    expect((after.expectedCents, after.differenceCents), (900, 0));
    expect(await counts.watchAdjustments().first, -100);
    expect((await counts.watchRecent().first).map((c) => c.id), [after.id, settled.id, open.id]);
    expect(await ledger.balanceOf(maxId), 1000);
  });

  test('Notiz bleibt an Korrektur und Einzahlung', () async {
    await CorrectBalance(ledger)(memberId: maxId, amountCents: -100, note: 'Tippfehler');
    final e = (await ledger.watchRecent(maxId).first).first;
    expect(e.note, 'Tippfehler');
    expect(entryLabel(lookupAppLocalizations(const Locale('de')), e), 'Korrektur (Tippfehler)');
  });

  test('Getränke-Reihenfolge wird gespeichert', () async {
    final ids = [for (final b in await beverages.listActive()) b.id];
    final next = ids.reversed.toList();
    await beverages.reorder(next);
    expect([for (final b in await beverages.listActive()) b.id], next);
  });

  test('Statistik zählt ohne Stornos und trennt Monate', () async {
    final stats = DriftStatisticsRepository(db);
    final espresso = (await beverages.listActive()).firstWhere((b) => b.name == 'Espresso').id;
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 1, 31, 23));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 2, 1));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 2, 2));
    await book(memberId: maxId, beverageId: espresso, at: DateTime(2026, 2, 3));
    await ledger.reverse(await book(memberId: maxId, beverageId: espresso, at: DateTime(2026, 2, 4)));
    await expenses.insert(purpose: 'Bohnen', amountCents: 1200, at: DateTime(2026, 2, 5));
    final wrong = await expenses.insert(purpose: 'Falsch', amountCents: 9900, at: DateTime(2026, 2, 5));
    await expenses.reverse(wrong, at: DateTime(2026, 2, 6));

    final feb = await stats.watchBeverages(DateTime(2026, 2), DateTime(2026, 3)).first;
    expect([for (final b in feb) (b.name, b.count, b.revenueCents)], [('Kaffee', 2, 100), ('Espresso', 1, 40)]);
    final months = await stats.watchMonths(DateTime(2026, 2), count: 3).first;
    expect(
      [for (final m in months) (m.month, m.revenueCents, m.expensesCents)],
      [(DateTime(2025, 12), 0, 0), (DateTime(2026, 1), 50, 0), (DateTime(2026, 2), 140, 1200)],
    );
    final people = await stats.watchMembers(DateTime(2026, 2), DateTime(2026, 3)).first;
    expect((people.single.name, people.single.count), ('Max Mustermann', 3));
  });

  test('Neue Einstellungen sind aus und werden gespeichert', () async {
    final repo = DriftSettingsRepository(db);
    final s = await repo.load();
    expect((s.protectBalance, s.showRanking), (false, false));
    await repo.save(s.copyWith(protectBalance: true, showRanking: true));
    final t = await repo.load();
    expect((t.protectBalance, t.showRanking), (true, true));
  });

  test('Storno kennt die Art des Originals', () async {
    final c = await CorrectBalance(ledger)(memberId: maxId, amountCents: 100);
    await ledger.reverse(c);
    final r = (await ledger.watchRecent(maxId).first).firstWhere((e) => e.type == EntryType.reversal);
    expect(r.effectiveType, EntryType.correction);
  });
}
