import 'package:drift/drift.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/beverage.dart';
import '../../domain/entities/cash_count.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/ledger_entry.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/statistics.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/usecases/cash_report.dart';
import '../db/database.dart';

DateTime _startOfDay(DateTime t) => DateTime(t.year, t.month, t.day);
DateTime _startOfMonth(DateTime t) => DateTime(t.year, t.month);

Member _member(MemberRow r) => Member(
  id: r.id,
  firstName: r.firstName,
  lastName: r.lastName,
  shortName: r.shortName,
  favoriteBeverageId: r.favoriteBeverageId,
  active: r.active,
  archived: r.archived,
  createdAt: r.createdAt,
);

Beverage _beverage(BeverageRow r) =>
    Beverage(id: r.id, name: r.name, priceCents: r.priceCents, icon: r.icon, sortOrder: r.sortOrder, active: r.active);

LedgerEntry _entry(LedgerRow r, {EntryType? reversesType}) => LedgerEntry(
  id: r.id,
  memberId: r.memberId,
  amountCents: r.amountCents,
  type: r.type,
  createdAt: r.createdAt,
  beverageId: r.beverageId,
  beverageName: r.beverageName,
  reversesEntryId: r.reversesEntryId,
  reversesType: reversesType,
  reversed: r.reversed,
  note: r.note,
);

Expense _expense(ExpenseRow r) => Expense(
  id: r.id,
  purpose: r.purpose,
  amountCents: r.amountCents,
  createdAt: r.createdAt,
  buyer: r.buyer,
  reversesExpenseId: r.reversesExpenseId,
  reversed: r.reversed,
);

CashCount _cashCount(CashCountRow r) => CashCount(
  id: r.id,
  countedCents: r.countedCents,
  expectedCents: r.expectedCents,
  adjustmentCents: r.adjustmentCents,
  createdAt: r.createdAt,
);

class DriftMemberRepository implements MemberRepository {
  DriftMemberRepository(this._db);
  final KaffeepottDatabase _db;

  @override
  Stream<List<MemberSummary>> watchSummaries({required DateTime now, bool archived = false}) {
    const purchase = "l.type = 'purchase' AND l.reversed = 0";
    final query = _db.customSelect(
      'SELECT m.*, '
      '  COALESCE((SELECT SUM(l.amount_cents) FROM ledger_entries l WHERE l.member_id = m.id), 0) AS balance, '
      '  (SELECT COUNT(*) FROM ledger_entries l WHERE l.member_id = m.id AND $purchase AND l.created_at >= ?1) AS today, '
      '  (SELECT COUNT(*) FROM ledger_entries l WHERE l.member_id = m.id AND $purchase AND l.created_at >= ?2) AS month, '
      '  (SELECT COUNT(*) FROM ledger_entries l WHERE l.member_id = m.id AND $purchase) AS total '
      'FROM members m WHERE m.archived = ?3 '
      'ORDER BY m.first_name COLLATE NOCASE, m.last_name COLLATE NOCASE',
      variables: [
        Variable.withDateTime(_startOfDay(now)),
        Variable.withDateTime(_startOfMonth(now)),
        Variable.withBool(archived),
      ],
      readsFrom: {_db.members, _db.ledgerEntries},
    );
    return query.watch().map((rows) => rows.map(_summary).toList());
  }

  MemberSummary _summary(QueryRow row) => MemberSummary(
    member: _member(_db.members.map(row.data)),
    balanceCents: row.read<int>('balance'),
    todayCount: row.read<int>('today'),
    monthCount: row.read<int>('month'),
    totalCount: row.read<int>('total'),
  );

  @override
  Future<List<MemberSummary>> summariesForMonth(DateTime month, {bool archived = false}) async {
    // Stand zum Monatsende: Buchungen und Stornos danach zählen nicht mit.
    const purchase =
        "l.type = 'purchase' AND l.created_at < ?2 AND NOT EXISTS "
        '(SELECT 1 FROM ledger_entries r WHERE r.reverses_entry_id = l.id AND r.created_at < ?2)';
    final rows = await _db
        .customSelect(
          'SELECT m.*, '
          '  COALESCE((SELECT SUM(l.amount_cents) FROM ledger_entries l '
          '    WHERE l.member_id = m.id AND l.created_at < ?2), 0) AS balance, '
          '  0 AS today, '
          '  (SELECT COUNT(*) FROM ledger_entries l '
          '    WHERE l.member_id = m.id AND $purchase AND l.created_at >= ?1) AS month, '
          '  (SELECT COUNT(*) FROM ledger_entries l WHERE l.member_id = m.id AND $purchase) AS total '
          'FROM members m WHERE m.archived = ?3 AND (m.created_at < ?2 OR EXISTS '
          '  (SELECT 1 FROM ledger_entries l WHERE l.member_id = m.id AND l.created_at < ?2)) '
          'ORDER BY m.first_name COLLATE NOCASE, m.last_name COLLATE NOCASE',
          variables: [
            Variable.withDateTime(_startOfMonth(month)),
            Variable.withDateTime(DateTime(month.year, month.month + 1)),
            Variable.withBool(archived),
          ],
        )
        .get();
    return rows.map(_summary).toList();
  }

  @override
  Future<Member?> findById(int id) async {
    final row = await (_db.select(_db.members)..where((m) => m.id.equals(id))).getSingleOrNull();
    return row == null ? null : _member(row);
  }

  @override
  Future<int> insert({
    required String firstName,
    required String lastName,
    String? shortName,
    int? favoriteBeverageId,
    bool active = true,
  }) => _db
      .into(_db.members)
      .insert(
        MembersCompanion.insert(
          firstName: firstName,
          lastName: lastName,
          shortName: Value(shortName),
          favoriteBeverageId: Value(favoriteBeverageId),
          active: Value(active),
        ),
      );

  @override
  Future<void> update(Member m) => (_db.update(_db.members)..where((t) => t.id.equals(m.id))).write(
    MembersCompanion(
      firstName: Value(m.firstName),
      lastName: Value(m.lastName),
      shortName: Value(m.shortName),
      favoriteBeverageId: Value(m.favoriteBeverageId),
      active: Value(m.active),
      archived: Value(m.archived),
    ),
  );

  @override
  Future<bool> hasEntries(int memberId) async {
    final count = _db.ledgerEntries.id.count();
    final q = _db.selectOnly(_db.ledgerEntries)
      ..addColumns([count])
      ..where(_db.ledgerEntries.memberId.equals(memberId));
    return (await q.map((r) => r.read(count)).getSingle())! > 0;
  }

  @override
  Future<void> delete(int memberId) => (_db.delete(_db.members)..where((m) => m.id.equals(memberId))).go();

  @override
  Future<void> archive(int memberId) => (_db.update(
    _db.members,
  )..where((m) => m.id.equals(memberId))).write(const MembersCompanion(archived: Value(true), active: Value(false)));

  @override
  Future<void> restore(int memberId) => (_db.update(
    _db.members,
  )..where((m) => m.id.equals(memberId))).write(const MembersCompanion(archived: Value(false), active: Value(true)));
}

class DriftBeverageRepository implements BeverageRepository {
  DriftBeverageRepository(this._db);
  final KaffeepottDatabase _db;

  SimpleSelectStatement<$BeveragesTable, BeverageRow> _activeQuery() => _db.select(_db.beverages)
    ..where((b) => b.active.equals(true))
    ..orderBy([(b) => OrderingTerm(expression: b.sortOrder), (b) => OrderingTerm(expression: b.id)]);

  @override
  Stream<List<Beverage>> watchActive() => _activeQuery().watch().map((r) => r.map(_beverage).toList());

  @override
  Future<List<Beverage>> listActive() async => (await _activeQuery().get()).map(_beverage).toList();

  @override
  Future<Beverage?> findById(int id) async {
    final row = await (_db.select(_db.beverages)..where((b) => b.id.equals(id))).getSingleOrNull();
    return row == null ? null : _beverage(row);
  }

  @override
  Future<int> insert({required String name, required int priceCents, String icon = 'coffee'}) async {
    final max = _db.beverages.sortOrder.max();
    final q = _db.selectOnly(_db.beverages)..addColumns([max]);
    final next = ((await q.map((r) => r.read(max)).getSingleOrNull()) ?? -1) + 1;
    return _db
        .into(_db.beverages)
        .insert(
          BeveragesCompanion.insert(name: name, priceCents: priceCents, icon: Value(icon), sortOrder: Value(next)),
        );
  }

  @override
  Future<void> update(Beverage b) => (_db.update(_db.beverages)..where((t) => t.id.equals(b.id))).write(
    BeveragesCompanion(
      name: Value(b.name),
      priceCents: Value(b.priceCents),
      icon: Value(b.icon),
      sortOrder: Value(b.sortOrder),
      active: Value(b.active),
    ),
  );

  @override
  Future<void> deactivate(int id) =>
      (_db.update(_db.beverages)..where((b) => b.id.equals(id))).write(const BeveragesCompanion(active: Value(false)));

  @override
  Future<void> reorder(List<int> ids) => _db.batch((b) {
    for (var i = 0; i < ids.length; i++) {
      b.update(_db.beverages, BeveragesCompanion(sortOrder: Value(i)), where: (t) => t.id.equals(ids[i]));
    }
  });
}

class DriftLedgerRepository implements LedgerRepository {
  DriftLedgerRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final KaffeepottDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<LedgerEntry> append({
    required int memberId,
    required int amountCents,
    required EntryType type,
    int? beverageId,
    String? beverageName,
    int? reversesEntryId,
    String? note,
    DateTime? at,
  }) async {
    final row = await _db
        .into(_db.ledgerEntries)
        .insertReturning(
          LedgerEntriesCompanion.insert(
            memberId: memberId,
            amountCents: amountCents,
            type: type,
            beverageId: Value(beverageId),
            beverageName: Value(beverageName),
            reversesEntryId: Value(reversesEntryId),
            note: Value(note),
            createdAt: at ?? _clock(),
          ),
        );
    return _entry(row);
  }

  @override
  Future<LedgerEntry?> findById(int id) async {
    final row = await (_db.select(_db.ledgerEntries)..where((l) => l.id.equals(id))).getSingleOrNull();
    return row == null ? null : _entry(row);
  }

  @override
  Future<LedgerEntry?> reverse(LedgerEntry original, {DateTime? at}) {
    return _db.transaction(() async {
      // Bedingtes Update verhindert doppeltes Storno auch bei schnellen Taps.
      final changed =
          await (_db.update(_db.ledgerEntries)..where((l) => l.id.equals(original.id) & l.reversed.equals(false)))
              .write(const LedgerEntriesCompanion(reversed: Value(true)));
      if (changed == 0) return null;
      return append(
        memberId: original.memberId,
        amountCents: -original.amountCents,
        type: EntryType.reversal,
        beverageId: original.beverageId,
        beverageName: original.beverageName,
        reversesEntryId: original.id,
        at: at,
      );
    });
  }

  /// Ergänzt bei Stornos die Art der stornierten Buchung.
  Future<List<LedgerEntry>> _withOriginalTypes(List<LedgerRow> rows) async {
    final ids = {for (final r in rows) ?r.reversesEntryId};
    final originals = ids.isEmpty
        ? const <LedgerRow>[]
        : await (_db.select(_db.ledgerEntries)..where((l) => l.id.isIn(ids))).get();
    final types = {for (final o in originals) o.id: o.type};
    return [for (final r in rows) _entry(r, reversesType: types[r.reversesEntryId])];
  }

  Selectable<int> _sum([int? memberId]) {
    final sum = _db.ledgerEntries.amountCents.sum();
    final q = _db.selectOnly(_db.ledgerEntries)..addColumns([sum]);
    if (memberId != null) q.where(_db.ledgerEntries.memberId.equals(memberId));
    return q.map((r) => r.read(sum) ?? 0);
  }

  @override
  Future<int> balanceOf(int memberId) => _sum(memberId).getSingle();

  @override
  Future<CashFlow> cashFlow() => _cashFlowQuery().getSingle();

  @override
  Stream<CashFlow> watchCashFlow() => _cashFlowQuery().watchSingle();

  /// Bargeld-Sicht auf das Journal. Getränkebuchungen bewegen kein Bargeld,
  /// Einzahlungen, Startguthaben und Korrekturen schon. Stornos zählen zur
  /// Art der stornierten Buchung. Archivierte Mitglieder zählen mit.
  Selectable<CashFlow> _cashFlowQuery() {
    // Art einer Buchung; bei Stornos die Art des Originals.
    const kind =
        "CASE WHEN l.type = 'reversal' THEN (SELECT o.type FROM ledger_entries o WHERE o.id = l.reverses_entry_id) "
        'ELSE l.type END';
    return _db
        .customSelect(
          'SELECT '
          "  COALESCE(SUM(CASE WHEN $kind IN ('deposit', 'opening') THEN l.amount_cents END), 0) AS deposits, "
          "  COALESCE(SUM(CASE WHEN $kind = 'correction' THEN l.amount_cents END), 0) AS corrections, "
          '  COALESCE(SUM(l.amount_cents), 0) AS balances '
          'FROM ledger_entries l',
          readsFrom: {_db.ledgerEntries},
        )
        .map(
          (r) => CashFlow(
            depositsCents: r.read<int>('deposits'),
            correctionsCents: r.read<int>('corrections'),
            memberBalancesCents: r.read<int>('balances'),
          ),
        );
  }

  @override
  Future<LedgerEntry?> lastOpenPurchase(int memberId) async {
    final row =
        await (_db.select(_db.ledgerEntries)
              ..where(
                (l) => l.memberId.equals(memberId) & l.type.equalsValue(EntryType.purchase) & l.reversed.equals(false),
              )
              ..orderBy([(l) => OrderingTerm.desc(l.createdAt), (l) => OrderingTerm.desc(l.id)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _entry(row);
  }

  @override
  Stream<List<LedgerEntry>> watchRecent(int memberId, {int limit = 20}) =>
      (_db.select(_db.ledgerEntries)
            ..where((l) => l.memberId.equals(memberId))
            ..orderBy([(l) => OrderingTerm.desc(l.createdAt), (l) => OrderingTerm.desc(l.id)])
            ..limit(limit))
          .watch()
          .asyncMap(_withOriginalTypes);

  @override
  Future<List<LedgerEntry>> entriesBetween(DateTime from, DateTime to) async => _withOriginalTypes(
    await (_db.select(_db.ledgerEntries)
          ..where((l) => l.createdAt.isBiggerOrEqualValue(from) & l.createdAt.isSmallerThanValue(to))
          ..orderBy([(l) => OrderingTerm(expression: l.createdAt), (l) => OrderingTerm(expression: l.id)]))
        .get(),
  );
}

class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final KaffeepottDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<Expense> insert({required String purpose, required int amountCents, String? buyer, DateTime? at}) async {
    final row = await _db
        .into(_db.expenses)
        .insertReturning(
          ExpensesCompanion.insert(
            purpose: purpose,
            amountCents: amountCents,
            buyer: Value(buyer),
            createdAt: at ?? _clock(),
          ),
        );
    return _expense(row);
  }

  @override
  Future<Expense?> reverse(Expense original, {DateTime? at}) => _db.transaction(() async {
    // Ein Storno selbst ist nicht stornierbar; bedingtes Update wie im Ledger.
    final changed =
        await (_db.update(_db.expenses)
              ..where((e) => e.id.equals(original.id) & e.reversed.equals(false) & e.reversesExpenseId.isNull()))
            .write(const ExpensesCompanion(reversed: Value(true)));
    if (changed == 0) return null;
    final row = await _db
        .into(_db.expenses)
        .insertReturning(
          ExpensesCompanion.insert(
            purpose: original.purpose,
            amountCents: -original.amountCents,
            buyer: Value(original.buyer),
            reversesExpenseId: Value(original.id),
            createdAt: at ?? _clock(),
          ),
        );
    return _expense(row);
  });

  @override
  Stream<List<Expense>> watchRecent({int limit = 10}) =>
      (_db.select(_db.expenses)
            ..orderBy([(e) => OrderingTerm.desc(e.createdAt), (e) => OrderingTerm.desc(e.id)])
            ..limit(limit))
          .watch()
          .map((r) => r.map(_expense).toList());

  @override
  Stream<int> watchTotal() {
    final sum = _db.expenses.amountCents.sum();
    return (_db.selectOnly(_db.expenses)..addColumns([sum])).map((r) => r.read(sum) ?? 0).watchSingle();
  }

  @override
  Future<List<Expense>> between(DateTime from, DateTime to) async =>
      (await (_db.select(_db.expenses)
                ..where((e) => e.createdAt.isBiggerOrEqualValue(from) & e.createdAt.isSmallerThanValue(to))
                ..orderBy([(e) => OrderingTerm(expression: e.createdAt)]))
              .get())
          .map(_expense)
          .toList();
}

class DriftCashCountRepository implements CashCountRepository {
  DriftCashCountRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final KaffeepottDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<CashCount> insert({required int countedCents, bool settle = false, DateTime? at}) => _db.transaction(() async {
    // Soll-Kasse in derselben Transaktion bestimmen, damit keine Buchung
    // dazwischenrutscht.
    final flow = await DriftLedgerRepository(_db).cashFlow();
    final status = CashStatus(
      depositsCents: flow.depositsCents,
      correctionsCents: flow.correctionsCents,
      expensesCents: await _total(_db.expenses, _db.expenses.amountCents).getSingle(),
      adjustmentsCents: await _total(_db.cashCounts, _db.cashCounts.adjustmentCents).getSingle(),
      memberBalancesCents: flow.memberBalancesCents,
    );
    final expected = status.expectedCents;
    final row = await _db
        .into(_db.cashCounts)
        .insertReturning(
          CashCountsCompanion.insert(
            countedCents: countedCents,
            expectedCents: expected,
            adjustmentCents: Value(settle ? countedCents - expected : 0),
            createdAt: at ?? _clock(),
          ),
        );
    return _cashCount(row);
  });

  Selectable<int> _total(TableInfo<Table, dynamic> table, GeneratedColumn<int> column) {
    final sum = column.sum();
    return (_db.selectOnly(table)..addColumns([sum])).map((r) => r.read(sum) ?? 0);
  }

  @override
  Stream<List<CashCount>> watchRecent({int limit = 50}) =>
      (_db.select(_db.cashCounts)
            ..orderBy([(c) => OrderingTerm.desc(c.createdAt), (c) => OrderingTerm.desc(c.id)])
            ..limit(limit))
          .watch()
          .map((r) => r.map(_cashCount).toList());

  @override
  Future<List<CashCount>> between(DateTime from, DateTime to) async =>
      (await (_db.select(_db.cashCounts)
                ..where((c) => c.createdAt.isBiggerOrEqualValue(from) & c.createdAt.isSmallerThanValue(to))
                ..orderBy([(c) => OrderingTerm(expression: c.createdAt), (c) => OrderingTerm(expression: c.id)]))
              .get())
          .map(_cashCount)
          .toList();

  @override
  Stream<int> watchAdjustments() => _total(_db.cashCounts, _db.cashCounts.adjustmentCents).watchSingle();
}

/// Auswertungen. Stornierte Buchungen zählen nirgends mit.
class DriftStatisticsRepository implements StatisticsRepository {
  DriftStatisticsRepository(this._db);
  final KaffeepottDatabase _db;

  static const _purchase = "l.type = 'purchase' AND l.reversed = 0";

  @override
  Stream<List<BeverageStat>> watchBeverages(DateTime from, DateTime to) => _db
      .customSelect(
        "SELECT COALESCE(b.name, l.beverage_name, '?') AS name, COUNT(*) AS n, -SUM(l.amount_cents) AS revenue "
        'FROM ledger_entries l LEFT JOIN beverages b ON b.id = l.beverage_id '
        'WHERE $_purchase AND l.created_at >= ?1 AND l.created_at < ?2 '
        'GROUP BY l.beverage_id ORDER BY n DESC, name COLLATE NOCASE',
        variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
        readsFrom: {_db.ledgerEntries, _db.beverages},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            BeverageStat(name: r.read<String>('name'), count: r.read<int>('n'), revenueCents: r.read<int>('revenue')),
        ],
      );

  @override
  Stream<List<MonthTotals>> watchMonths(DateTime last, {int count = 6}) {
    // Monatsgrenzen in Dart (Ortszeit), eine Teilabfrage je Monat.
    final months = [for (var i = count - 1; i >= 0; i--) DateTime(last.year, last.month - i)];
    String range(String t) => '$t.created_at >= ? AND $t.created_at < ?';
    final one =
        'SELECT (SELECT COALESCE(-SUM(l.amount_cents), 0) FROM ledger_entries l WHERE $_purchase AND ${range('l')}) '
        'AS revenue, (SELECT COALESCE(SUM(e.amount_cents), 0) FROM expenses e '
        'WHERE e.reversed = 0 AND e.reverses_expense_id IS NULL AND ${range('e')}) AS expenses';
    return _db
        .customSelect(
          List.filled(count, one).join(' UNION ALL '),
          variables: [
            for (final m in months)
              for (var i = 0; i < 2; i++) ...[
                Variable.withDateTime(m),
                Variable.withDateTime(DateTime(m.year, m.month + 1)),
              ],
          ],
          readsFrom: {_db.ledgerEntries, _db.expenses},
        )
        .watch()
        .map(
          (rows) => [
            for (var i = 0; i < count; i++)
              MonthTotals(
                month: months[i],
                revenueCents: rows[i].read<int>('revenue'),
                expensesCents: rows[i].read<int>('expenses'),
              ),
          ],
        );
  }

  @override
  Stream<List<MemberStat>> watchMembers(DateTime from, DateTime to, {int limit = 10}) => _db
      .customSelect(
        "SELECT TRIM(m.first_name || ' ' || m.last_name) AS name, COUNT(*) AS n "
        'FROM ledger_entries l JOIN members m ON m.id = l.member_id '
        'WHERE $_purchase AND l.created_at >= ?1 AND l.created_at < ?2 '
        'GROUP BY m.id ORDER BY n DESC, name COLLATE NOCASE LIMIT ?3',
        variables: [Variable.withDateTime(from), Variable.withDateTime(to), Variable.withInt(limit)],
        readsFrom: {_db.ledgerEntries, _db.members},
      )
      .watch()
      .map((rows) => [for (final r in rows) MemberStat(name: r.read<String>('name'), count: r.read<int>('n'))]);
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);
  final KaffeepottDatabase _db;

  static AppSettings _fromMap(Map<String, String?> m) {
    int? i(String k) => m[k] == null ? null : int.tryParse(m[k]!);
    const d = AppSettings();
    return AppSettings(
      warnThresholdCents: i('warnThresholdCents') ?? d.warnThresholdCents,
      keepScreenOn: m['keepScreenOn'] == null ? d.keepScreenOn : m['keepScreenOn'] == 'true',
      inactivityTimeoutSeconds: i('inactivityTimeoutSeconds') ?? d.inactivityTimeoutSeconds,
      adminPin: m['adminPin'],
      defaultBeverageId: i('defaultBeverageId'),
      undoSeconds: i('undoSeconds') ?? d.undoSeconds,
      kioskName: m['kioskName'] ?? d.kioskName,
      uiScalePercent: i('uiScalePercent') ?? d.uiScalePercent,
      localeCode: m['localeCode'] ?? d.localeCode,
      protectBalance: m['protectBalance'] == 'true',
      showRanking: m['showRanking'] == 'true',
    );
  }

  static Map<String, String?> _toMap(AppSettings s) => {
    'warnThresholdCents': '${s.warnThresholdCents}',
    'keepScreenOn': '${s.keepScreenOn}',
    'inactivityTimeoutSeconds': '${s.inactivityTimeoutSeconds}',
    'adminPin': s.adminPin,
    'defaultBeverageId': s.defaultBeverageId?.toString(),
    'undoSeconds': '${s.undoSeconds}',
    'kioskName': s.kioskName,
    'uiScalePercent': '${s.uiScalePercent}',
    'localeCode': s.localeCode,
    'protectBalance': '${s.protectBalance}',
    'showRanking': '${s.showRanking}',
  };

  @override
  Stream<AppSettings> watch() =>
      _db.select(_db.settings).watch().map((rows) => _fromMap({for (final r in rows) r.key: r.value}));

  @override
  Future<AppSettings> load() async => _fromMap({for (final r in await _db.select(_db.settings).get()) r.key: r.value});

  @override
  Future<void> save(AppSettings s) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.settings, [
      for (final e in _toMap(s).entries) SettingsCompanion.insert(key: e.key, value: Value(e.value)),
    ]);
  });
}
