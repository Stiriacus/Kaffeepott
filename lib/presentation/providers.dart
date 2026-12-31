import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database.dart';
import '../data/repositories/drift_repositories.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/beverage.dart';
import '../domain/entities/cash_count.dart';
import '../domain/entities/expense.dart';
import '../domain/entities/ledger_entry.dart';
import '../domain/entities/member.dart';
import '../domain/entities/statistics.dart';
import '../domain/repositories/repositories.dart';
import '../domain/usecases/booking.dart';
import '../platform/file_services.dart';
import '../platform/kiosk_display.dart';
import '../platform/storage_paths.dart';

// --- Infrastruktur (werden in main() überschrieben) -------------------------

final databaseProvider = Provider<KaffeepottDatabase>((ref) => throw UnimplementedError());
final storagePathsProvider = Provider<StoragePaths>((ref) => throw UnimplementedError());
final kioskDisplayProvider = Provider<KioskDisplay>((ref) => WakelockKioskDisplay());

final exportServiceProvider = Provider<ExportService>((ref) => FileExportService(ref.watch(storagePathsProvider)));
final backupServiceProvider = Provider<BackupService>((ref) {
  final s = BackupService(ref.watch(databaseProvider), ref.watch(storagePathsProvider));
  ref.onDispose(s.dispose);
  return s;
});

final backupStatusProvider = StreamProvider<BackupStatus>((ref) => ref.watch(backupServiceProvider).watchStatus());

// --- Repositories ---------------------------------------------------------

final memberRepoProvider = Provider<MemberRepository>((ref) => DriftMemberRepository(ref.watch(databaseProvider)));
final beverageRepoProvider = Provider<BeverageRepository>(
  (ref) => DriftBeverageRepository(ref.watch(databaseProvider)),
);
final ledgerRepoProvider = Provider<LedgerRepository>((ref) => DriftLedgerRepository(ref.watch(databaseProvider)));
final expenseRepoProvider = Provider<ExpenseRepository>((ref) => DriftExpenseRepository(ref.watch(databaseProvider)));
final cashCountRepoProvider = Provider<CashCountRepository>(
  (ref) => DriftCashCountRepository(ref.watch(databaseProvider)),
);
final statisticsRepoProvider = Provider<StatisticsRepository>(
  (ref) => DriftStatisticsRepository(ref.watch(databaseProvider)),
);
final settingsRepoProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
);

// --- Use Cases ------------------------------------------------------------

final bookBeverageProvider = Provider(
  (ref) => BookBeverage(ref.watch(memberRepoProvider), ref.watch(beverageRepoProvider), ref.watch(ledgerRepoProvider)),
);
final reverseEntryProvider = Provider((ref) => ReverseEntry(ref.watch(ledgerRepoProvider)));
final reverseLastPurchaseProvider = Provider((ref) => ReverseLastPurchase(ref.watch(ledgerRepoProvider)));
final depositMoneyProvider = Provider((ref) => DepositMoney(ref.watch(ledgerRepoProvider)));
final correctBalanceProvider = Provider((ref) => CorrectBalance(ref.watch(ledgerRepoProvider)));
final createMemberProvider = Provider(
  (ref) => CreateMember(ref.watch(memberRepoProvider), ref.watch(ledgerRepoProvider)),
);
final removeMemberProvider = Provider((ref) => RemoveMember(ref.watch(memberRepoProvider)));
final settleAndRemoveMemberProvider = Provider(
  (ref) => SettleAndRemoveMember(ref.watch(memberRepoProvider), ref.watch(ledgerRepoProvider)),
);
final restoreMemberProvider = Provider((ref) => RestoreMember(ref.watch(memberRepoProvider)));

// --- Daten-Streams --------------------------------------------------------

/// Liefert den aktuellen Tag und aktualisiert sich nach Mitternacht, damit
/// die Tageszähler („Heute: n“) zurückgesetzt werden.
final todayProvider = StreamProvider<DateTime>((ref) {
  DateTime day() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  final controller = StreamController<DateTime>();
  var current = day();
  controller.add(current);
  final timer = Timer.periodic(const Duration(minutes: 1), (_) {
    final d = day();
    if (d != current) {
      current = d;
      controller.add(d);
    }
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

final memberSummariesProvider = StreamProvider<List<MemberSummary>>((ref) {
  final today = ref.watch(todayProvider).value ?? DateTime.now();
  return ref.watch(memberRepoProvider).watchSummaries(now: today);
});

final beveragesProvider = StreamProvider<List<Beverage>>((ref) => ref.watch(beverageRepoProvider).watchActive());

final settingsProvider = StreamProvider<AppSettings>((ref) => ref.watch(settingsRepoProvider).watch());

final archivedSummariesProvider = StreamProvider<List<MemberSummary>>((ref) {
  final today = ref.watch(todayProvider).value ?? DateTime.now();
  return ref.watch(memberRepoProvider).watchSummaries(now: today, archived: true);
});

/// Bargeldbewegungen laut Journal (für die Soll-Kasse).
final cashFlowProvider = StreamProvider<CashFlow>((ref) => ref.watch(ledgerRepoProvider).watchCashFlow());

/// Summe aller bar bezahlten Ausgaben.
final expensesTotalProvider = StreamProvider<int>((ref) => ref.watch(expenseRepoProvider).watchTotal());

final recentEntriesProvider = StreamProvider.family<List<LedgerEntry>, int>(
  (ref, memberId) => ref.watch(ledgerRepoProvider).watchRecent(memberId, limit: 12),
);

final recentExpensesProvider = StreamProvider<List<Expense>>(
  (ref) => ref.watch(expenseRepoProvider).watchRecent(limit: 6),
);

/// Kassenstürze, neueste zuerst.
final cashCountsProvider = StreamProvider<List<CashCount>>((ref) => ref.watch(cashCountRepoProvider).watchRecent());
final cashAdjustmentsProvider = StreamProvider<int>((ref) => ref.watch(cashCountRepoProvider).watchAdjustments());

// Statistik, jeweils für den Monat (erster Tag) als Schlüssel.
final beverageStatsProvider = StreamProvider.autoDispose.family<List<BeverageStat>, DateTime>(
  (ref, m) => ref.watch(statisticsRepoProvider).watchBeverages(m, DateTime(m.year, m.month + 1)),
);
final monthTotalsProvider = StreamProvider.autoDispose.family<List<MonthTotals>, DateTime>(
  (ref, m) => ref.watch(statisticsRepoProvider).watchMonths(m),
);
final memberStatsProvider = StreamProvider.autoDispose.family<List<MemberStat>, DateTime>(
  (ref, m) => ref.watch(statisticsRepoProvider).watchMembers(m, DateTime(m.year, m.month + 1)),
);

// --- UI-Zustand -----------------------------------------------------------

class ValueNotifierOf<T> extends Notifier<T> {
  ValueNotifierOf(this._initial);
  final T _initial;
  @override
  T build() => _initial;
  void set(T value) => state = value;
}

enum AppSection { tally, balance, members, statistics, settings }

/// Aktuell sichtbarer Bereich.
final sectionProvider = NotifierProvider<ValueNotifierOf<AppSection>, AppSection>(
  () => ValueNotifierOf(AppSection.tally),
);

/// Auswahl in der Strichliste: Getränk (null = Standardgetränk) und
/// Buchstabenfilter (null = alle).
typedef TallySelection = ({int? beverageId, String? letter});

/// Setzt sich von selbst zurück, damit die nächste Person nicht mit der
/// Auswahl der vorigen bucht: kurz nach einer Buchung (mehrfaches Antippen
/// bleibt möglich), spätestens aber nach [_idle] ohne Buchung.
class TallySelectionNotifier extends Notifier<TallySelection> {
  static const _idle = Duration(seconds: 30);
  static const _none = (beverageId: null, letter: null);
  Timer? _timer;

  @override
  TallySelection build() {
    ref.onDispose(() => _timer?.cancel());
    return _none;
  }

  void selectBeverage(int id) => _set((beverageId: id, letter: state.letter));
  void selectLetter(String? letter) => _set((beverageId: state.beverageId, letter: letter));

  /// Nach einer Buchung: Auswahl noch [grace] lang behalten.
  void booked(Duration grace) => _resetAfter(grace);

  void reset() {
    _timer?.cancel();
    state = _none;
  }

  void _set(TallySelection s) {
    state = s;
    _resetAfter(_idle);
  }

  void _resetAfter(Duration d) {
    _timer?.cancel();
    if (state != _none) _timer = Timer(d, reset);
  }
}

final tallySelectionProvider = NotifierProvider<TallySelectionNotifier, TallySelection>(TallySelectionNotifier.new);

/// Ausgewähltes Mitglied im Guthaben-Bereich.
final balanceMemberProvider = NotifierProvider<ValueNotifierOf<int?>, int?>(() => ValueNotifierOf(null));

/// Admin-Bereich per PIN entsperrt.
final adminUnlockedProvider = NotifierProvider<ValueNotifierOf<bool>, bool>(() => ValueNotifierOf(false));
