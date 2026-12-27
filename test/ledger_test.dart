import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/presentation/common/l10n.dart';
import 'package:kaffeepott/data/db/connection.dart';
import 'package:kaffeepott/data/db/database.dart';
import 'package:kaffeepott/data/repositories/drift_repositories.dart';
import 'package:kaffeepott/domain/entities/app_settings.dart';
import 'package:kaffeepott/domain/entities/ledger_entry.dart';
import 'package:kaffeepott/domain/entities/member.dart';
import 'package:kaffeepott/domain/usecases/booking.dart';
import 'package:kaffeepott/domain/usecases/cash_report.dart';

void main() {
  late KaffeepottDatabase db;
  late DriftMemberRepository members;
  late DriftBeverageRepository beverages;
  late DriftLedgerRepository ledger;
  late BookBeverage book;
  late int maxId;
  late int kaffeeId;

  setUp(() async {
    db = openInMemoryDatabase();
    members = DriftMemberRepository(db);
    beverages = DriftBeverageRepository(db);
    ledger = DriftLedgerRepository(db);
    book = BookBeverage(members, beverages, ledger);
    maxId = await CreateMember(members, ledger)(firstName: 'Max', lastName: 'Mustermann', openingBalanceCents: 1000);
    kaffeeId = (await beverages.listActive()).firstWhere((b) => b.name == 'Kaffee').id;
  });

  tearDown(() => db.close());

  test('Standardgetränke werden angelegt', () async {
    final list = await beverages.listActive();
    expect(list.map((b) => b.name), contains('Espresso'));
    expect(list.firstWhere((b) => b.name == 'Kaffee').priceCents, 50);
  });

  test('Startguthaben und Buchung ergeben den Kontostand als Summe', () async {
    await book(memberId: maxId, beverageId: kaffeeId);
    await book(memberId: maxId, beverageId: kaffeeId);
    expect(await ledger.balanceOf(maxId), 900);
  });

  test('Storno erzeugt Gegenbuchung und ist nur einmal möglich', () async {
    final entry = await book(memberId: maxId, beverageId: kaffeeId);
    final reversal = await ReverseEntry(ledger)(entry.id);
    expect(reversal, isNotNull);
    expect(reversal!.type, EntryType.reversal);
    expect(reversal.amountCents, 50);
    expect(reversal.reversesEntryId, entry.id);
    expect(await ReverseEntry(ledger)(entry.id), isNull);
    expect(await ledger.balanceOf(maxId), 1000);
  });

  test('Minus-Button storniert die letzte offene Getränkebuchung', () async {
    final first = await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 1, 1, 8));
    final second = await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 1, 1, 9));
    final r1 = await ReverseLastPurchase(ledger)(maxId);
    expect(r1!.reversesEntryId, second.id);
    final r2 = await ReverseLastPurchase(ledger)(maxId);
    expect(r2!.reversesEntryId, first.id);
    expect(await ReverseLastPurchase(ledger)(maxId), isNull);
  });

  test('Einzahlung und Korrektur', () async {
    await DepositMoney(ledger)(memberId: maxId, amountCents: 2000);
    await CorrectBalance(ledger)(memberId: maxId, amountCents: -300, note: 'Auszahlung');
    expect(await ledger.balanceOf(maxId), 2700);
    expect(() => DepositMoney(ledger)(memberId: maxId, amountCents: 0), throwsA(isA<BookingException>()));
    expect(() => CorrectBalance(ledger)(memberId: maxId, amountCents: 0), throwsA(isA<BookingException>()));
  });

  test('Inaktive Mitglieder können nicht buchen', () async {
    final m = await members.findById(maxId);
    await members.update(
      Member(id: m!.id, firstName: m.firstName, lastName: m.lastName, active: false, createdAt: m.createdAt),
    );
    expect(() => book(memberId: maxId, beverageId: kaffeeId), throwsA(isA<BookingException>()));
  });

  test('Zusammenfassung zählt heute/Monat/gesamt ohne Stornos', () async {
    final now = DateTime(2026, 3, 15, 12);
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 2, 10));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 2));
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 15, 8));
    final cancelled = await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 15, 9));
    await ledger.reverse(cancelled, at: DateTime(2026, 3, 15, 9));
    final s = (await members.watchSummaries(now: now).first).single;
    expect(s.todayCount, 1);
    expect(s.monthCount, 2);
    expect(s.totalCount, 3);
    expect(s.balanceCents, 1000 - 150);
  });

  test('Mitglied ohne Buchungen wird gelöscht, mit Buchungen archiviert', () async {
    final emptyId = await CreateMember(members, ledger)(firstName: 'Lisa', lastName: 'Müller');
    expect(await RemoveMember(members)(emptyId), isFalse);
    expect(await members.findById(emptyId), isNull);
    expect(await RemoveMember(members)(maxId), isTrue);
    expect((await members.findById(maxId))!.archived, isTrue);
    expect(await members.watchSummaries(now: DateTime.now()).first, isEmpty);
  });

  test('Soll-Kasse ist Summe aller Guthaben', () async {
    final lisa = await CreateMember(members, ledger)(firstName: 'Lisa', lastName: 'Müller');
    await book(memberId: lisa, beverageId: kaffeeId);
    expect(await ledger.totalBalance(), 950);
    const status = CashStatus(expectedCents: 950, countedCents: 1000);
    expect(status.differenceCents, 50);
  });

  test('Einstellungen werden gespeichert', () async {
    final repo = DriftSettingsRepository(db);
    expect((await repo.load()).warnThresholdCents, 200);
    await repo.save(const AppSettings(warnThresholdCents: 0, adminPin: '1234', keepScreenOn: false));
    final s = await repo.load();
    expect(s.warnThresholdCents, 0);
    expect(s.adminPin, '1234');
    expect(s.keepScreenOn, isFalse);
    expect(s.pinEnabled, isTrue);
  });

  test('CSV-Export enthält Mitglieder, Buchungen und Ausgaben', () async {
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 2));
    final expenses = DriftExpenseRepository(db);
    await expenses.insert(purpose: 'Kaffeebohnen; 1kg', amountCents: 1850, at: DateTime(2026, 3, 3));
    final summaries = await members.watchSummaries(now: DateTime(2026, 3, 20)).first;
    final l10n = lookupAppLocalizations(const Locale('de'));
    final csv = MonthlyCsvBuilder(labels: csvLabels(l10n), describe: (e) => entryLabel(l10n, e)).build(
      month: DateTime(2026, 3),
      members: summaries,
      entries: await ledger.entriesBetween(DateTime(2026, 3), DateTime(2026, 4)),
      expenses: await expenses.between(DateTime(2026, 3), DateTime(2026, 4)),
      memberNames: {maxId: 'Max Mustermann'},
    );
    expect(csv, contains('Max Mustermann;MM;ja;1;0,00;0,50;9,50'));
    expect(csv, contains('"Kaffeebohnen; 1kg";-18,50'));
  });

  test('CSV-Export auf Englisch nutzt Komma und Punkt', () async {
    await book(memberId: maxId, beverageId: kaffeeId, at: DateTime(2026, 3, 2));
    final summaries = await members.watchSummaries(now: DateTime(2026, 3, 20)).first;
    final l10n = lookupAppLocalizations(const Locale('en'));
    final csv =
        MonthlyCsvBuilder(
          labels: csvLabels(l10n),
          describe: (e) => entryLabel(l10n, e),
          fieldSeparator: ',',
          decimalSeparator: '.',
        ).build(
          month: DateTime(2026, 3),
          members: summaries,
          entries: await ledger.entriesBetween(DateTime(2026, 3), DateTime(2026, 4)),
          expenses: const [],
          memberNames: {maxId: 'Max Mustermann'},
        );
    expect(csv, contains('Member,Initials,Active'));
    expect(csv, contains('Max Mustermann,MM,yes,1,0.00,0.50,9.50'));
  });
}
