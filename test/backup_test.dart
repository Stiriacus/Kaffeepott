import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions, OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/data/db/connection.dart';
import 'package:kaffeepott/data/db/database.dart';
import 'package:kaffeepott/data/repositories/drift_repositories.dart';
import 'package:kaffeepott/domain/entities/app_settings.dart';
import 'package:kaffeepott/domain/usecases/booking.dart';
import 'package:kaffeepott/platform/file_services.dart';
import 'package:kaffeepott/platform/storage_paths.dart';
import 'package:path/path.dart' as p;

/// Schema von Version 1.5.0 mit etwas Inhalt.
const _v1 = '''
CREATE TABLE beverages (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
  price_cents INTEGER NOT NULL CHECK (price_cents >= 0), icon TEXT NOT NULL DEFAULT 'coffee',
  sort_order INTEGER NOT NULL DEFAULT 0, active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)));
CREATE TABLE members (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, first_name TEXT NOT NULL,
  last_name TEXT NOT NULL, short_name TEXT NULL, favorite_beverage_id INTEGER NULL REFERENCES beverages (id),
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
  created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)));
CREATE TABLE ledger_entries (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  member_id INTEGER NOT NULL REFERENCES members (id), amount_cents INTEGER NOT NULL, type TEXT NOT NULL,
  beverage_id INTEGER NULL REFERENCES beverages (id), beverage_name TEXT NULL,
  reverses_entry_id INTEGER NULL REFERENCES ledger_entries (id),
  reversed INTEGER NOT NULL DEFAULT 0 CHECK (reversed IN (0, 1)), note TEXT NULL, created_at INTEGER NOT NULL);
CREATE TABLE expenses (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, purpose TEXT NOT NULL,
  amount_cents INTEGER NOT NULL, created_at INTEGER NOT NULL);
CREATE TABLE settings (key TEXT NOT NULL, value TEXT NULL, PRIMARY KEY (key));
CREATE INDEX idx_ledger_member ON ledger_entries (member_id, created_at);
INSERT INTO beverages (name, price_cents) VALUES ('Alt-Kaffee', 45);
INSERT INTO members (first_name, last_name) VALUES ('Anna', 'Alt');
INSERT INTO ledger_entries (member_id, amount_cents, type, created_at) VALUES (1, 700, 'deposit', 1767225600);
INSERT INTO expenses (purpose, amount_cents, created_at) VALUES ('Milch', 120, 1767225600);
INSERT INTO settings VALUES ('countedCashCents', '500'), ('adminPin', '9999');
PRAGMA user_version = 1;
''';

void main() {
  late Directory dir;
  late KaffeepottDatabase db;
  late BackupService service;
  late DriftMemberRepository members;
  late DriftLedgerRepository ledger;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('kaffeepott_test');
    db = openDatabaseIn(dir);
    // KAFFEEPOTT_EXPORT_DIR ist im Test nicht gesetzt; ohne USB: <Daten>/export.
    service = BackupService(db, _TestPaths(dir));
    members = DriftMemberRepository(db);
    ledger = DriftLedgerRepository(db);
  });

  tearDown(() async {
    service.dispose();
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<String> v1File() async {
    final file = File(p.join(dir.path, 'v1.db'));
    // user_version steht schon auf dem Zielwert: drift fasst die Datei nicht an.
    final raw = NativeDatabase(file, setup: (d) => d.execute(_v1));
    await raw.ensureOpen(_NoMigration());
    await raw.close();
    return file.path;
  }

  test('Migration von 1.5.0 erhält Daten und ergänzt neue Felder', () async {
    final path = await v1File();
    final old = KaffeepottDatabase(NativeDatabase(File(path)));
    final x = (await DriftExpenseRepository(old).watchRecent().first).single;
    expect((x.purpose, x.amountCents, x.buyer, x.reversed), ('Milch', 120, null, false));
    expect(await DriftLedgerRepository(old).balanceOf(1), 700);
    expect((await DriftCashCountRepository(old).insert(countedCents: 580)).differenceCents, 0);
    await old.close();
  });

  test('Backup und Wiederherstellung: Daten zurück, PIN bleibt, Sicherheitskopie', () async {
    final id = await CreateMember(members, ledger)(firstName: 'Max', lastName: 'M', openingBalanceCents: 1000);
    final entry = await DepositMoney(ledger)(memberId: id, amountCents: 100);
    await ledger.reverse(entry);
    final path = (await service.backupNow())!;

    await DepositMoney(ledger)(memberId: id, amountCents: 5000);
    await DriftSettingsRepository(db).save(const AppSettings(adminPin: '1234'));
    final balances = <int>[];
    final sub = ledger.watchCashFlow().listen((f) => balances.add(f.memberBalancesCents));
    await pumpEventQueue();

    await service.restore(path);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(await ledger.balanceOf(id), 1000);
    expect((await DriftSettingsRepository(db).load()).adminPin, '1234');
    expect(balances.last, 1000, reason: 'offene Ansichten aktualisieren sich');
    await sub.cancel();

    // Fremdschlüssel sind wieder aktiv, neue Buchungen klappen.
    await expectLater(DepositMoney(ledger)(memberId: 999, amountCents: 1), throwsA(anything));
    await DepositMoney(ledger)(memberId: id, amountCents: 1);

    final safety = (await service.listBackups()).where((f) => f.isSafetyCopy).single;
    await service.restore(safety.path);
    expect(await ledger.balanceOf(id), 6000);
  });

  test('Backup aus 1.5.0 lässt sich wiederherstellen, Original bleibt unverändert', () async {
    final path = await v1File();
    final before = File(path).readAsBytesSync();
    await service.restore(path);
    expect(File(path).readAsBytesSync(), before);
    expect((await members.watchSummaries(now: DateTime.now()).first).single.balanceCents, 700);
    expect((await DriftBeverageRepository(db).listActive()).single.name, 'Alt-Kaffee');
    expect((await DriftSettingsRepository(db).load()).adminPin, isNull);
  });

  test('Ungültige und neuere Dateien werden abgelehnt, Daten bleiben', () async {
    final id = await CreateMember(members, ledger)(firstName: 'Max', lastName: 'M', openingBalanceCents: 1000);
    Matcher fails(RestoreError e) => throwsA(isA<RestoreException>().having((x) => x.error, 'error', e));

    final junk = File(p.join(dir.path, 'junk.db'))..writeAsStringSync('kein sqlite ' * 200);
    await expectLater(service.restore(junk.path), fails(RestoreError.invalidFile));
    final empty = File(p.join(dir.path, 'leer.db'))..writeAsBytesSync(const []);
    await expectLater(service.restore(empty.path), fails(RestoreError.invalidFile));

    final newer = (await service.backupNow())!;
    final raw = NativeDatabase(File(newer), setup: (d) => d.execute('PRAGMA user_version = 99'));
    await raw.ensureOpen(_NoMigration(99));
    await raw.close();
    await expectLater(service.restore(newer), fails(RestoreError.newerVersion));
    await expectLater(service.restore('${dir.path}/fehlt.db'), fails(RestoreError.failed));
    expect(await ledger.balanceOf(id), 1000);
  });

  test('Status meldet Erfolg und Fehler', () async {
    final seen = <BackupStatus>[];
    final sub = service.watchStatus().listen(seen.add);
    await pumpEventQueue();
    expect(seen.last.lastSuccess, isNull);
    await service.backupNow();
    await pumpEventQueue();
    expect((seen.last.failed, seen.last.lastSuccess != null), (false, true));
    // Zielordner durch eine Datei blockieren.
    Directory(p.join(dir.path, 'export')).deleteSync(recursive: true);
    File(p.join(dir.path, 'export')).writeAsStringSync('');
    expect(await service.backupNow(), isNull);
    await pumpEventQueue();
    expect((seen.last.failed, seen.last.lastSuccess != null), (true, true));
    await sub.cancel();
  });
}

class _TestPaths extends StoragePaths {
  _TestPaths(Directory dir) : super(dataDir: dir, isThinClient: false);
  @override
  Future<Directory> exportDir() async => Directory(p.join(dataDir.path, 'export'));
}

class _NoMigration extends QueryExecutorUser {
  _NoMigration([this.schemaVersion = 1]);
  @override
  final int schemaVersion;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
