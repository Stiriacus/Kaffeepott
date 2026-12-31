import 'package:drift/drift.dart';

import '../../domain/entities/ledger_entry.dart';

part 'database.g.dart';

@DataClassName('MemberRow')
class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get shortName => text().nullable()();
  IntColumn get favoriteBeverageId => integer().nullable().references(Beverages, #id)();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('BeverageRow')
class Beverages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  // ignore: recursive_getters
  IntColumn get priceCents => integer().check(priceCents.isBiggerOrEqualValue(0))();
  TextColumn get icon => text().withDefault(const Constant('coffee'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Das Ledger: unveränderliche Buchungen. Einzig `reversed` wird beim Storno
/// gesetzt (als Index für schnelle Abfragen); die Gegenbuchung steht separat.
@DataClassName('LedgerRow')
class LedgerEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  IntColumn get amountCents => integer()();
  TextColumn get type => textEnum<EntryType>()();
  IntColumn get beverageId => integer().nullable().references(Beverages, #id)();
  TextColumn get beverageName => text().nullable()();
  IntColumn get reversesEntryId => integer().nullable().references(LedgerEntries, #id)();
  BoolColumn get reversed => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('ExpenseRow')
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get purpose => text()();
  IntColumn get amountCents => integer()();

  /// Wer eingekauft hat (Name zum Buchungszeitpunkt, nur zur Info).
  TextColumn get buyer => text().nullable()();

  /// Storno: Gegenbuchung mit negativem Betrag und Verweis aufs Original.
  IntColumn get reversesExpenseId => integer().nullable().references(Expenses, #id)();
  BoolColumn get reversed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Kassenstürze: gezählter Bestand und Soll-Kasse zum Zeitpunkt der Zählung.
@DataClassName('CashCountRow')
class CashCounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get countedCents => integer()();
  IntColumn get expectedCents => integer()();

  /// Ausgleichsbuchung: verändert die Soll-Kasse, aber kein Mitgliedskonto.
  IntColumn get adjustmentCents => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Members, Beverages, LedgerEntries, Expenses, CashCounts, Settings])
class KaffeepottDatabase extends _$KaffeepottDatabase {
  KaffeepottDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await m.createIndex(
        Index('idx_ledger_member', 'CREATE INDEX idx_ledger_member ON ledger_entries (member_id, created_at)'),
      );
      await _seedBeverages();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(expenses, expenses.buyer);
        await m.addColumn(expenses, expenses.reversesExpenseId);
        await m.addColumn(expenses, expenses.reversed);
        await m.createTable(cashCounts);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // WAL ist robuster bei Stromausfall und erlaubt Backups im Betrieb.
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  Future<void> _seedBeverages() async {
    const defaults = [
      ('Kaffee', 50, 'coffee'),
      ('Espresso', 40, 'espresso'),
      ('Cappuccino', 80, 'cappuccino'),
      ('Tee', 30, 'tea'),
      ('Milchkaffee', 70, 'latte'),
      ('Doppelter Espresso', 60, 'espresso'),
    ];
    var i = 0;
    for (final (name, price, icon) in defaults) {
      await into(beverages)
          .insert(BeveragesCompanion.insert(name: name, priceCents: price, icon: Value(icon), sortOrder: Value(i++)));
    }
  }
}
