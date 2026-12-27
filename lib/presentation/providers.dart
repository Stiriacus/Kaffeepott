import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database.dart';
import '../data/repositories/drift_repositories.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/beverage.dart';
import '../domain/entities/expense.dart';
import '../domain/entities/ledger_entry.dart';
import '../domain/entities/member.dart';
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

// --- Repositories ---------------------------------------------------------

final memberRepoProvider = Provider<MemberRepository>((ref) => DriftMemberRepository(ref.watch(databaseProvider)));
final beverageRepoProvider = Provider<BeverageRepository>(
  (ref) => DriftBeverageRepository(ref.watch(databaseProvider)),
);
final ledgerRepoProvider = Provider<LedgerRepository>((ref) => DriftLedgerRepository(ref.watch(databaseProvider)));
final expenseRepoProvider = Provider<ExpenseRepository>((ref) => DriftExpenseRepository(ref.watch(databaseProvider)));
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

// --- UI-Zustand -----------------------------------------------------------

class ValueNotifierOf<T> extends Notifier<T> {
  ValueNotifierOf(this._initial);
  final T _initial;
  @override
  T build() => _initial;
  void set(T value) => state = value;
}

enum AppSection { tally, balance, members, settings }

/// Aktuell sichtbarer Bereich.
final sectionProvider = NotifierProvider<ValueNotifierOf<AppSection>, AppSection>(
  () => ValueNotifierOf(AppSection.tally),
);

/// Getränke-Chip in der Strichliste (null = Standardgetränk).
final selectedBeverageProvider = NotifierProvider<ValueNotifierOf<int?>, int?>(() => ValueNotifierOf(null));

/// Ausgewähltes Mitglied im Guthaben-Bereich.
final balanceMemberProvider = NotifierProvider<ValueNotifierOf<int?>, int?>(() => ValueNotifierOf(null));

/// Admin-Bereich per PIN entsperrt.
final adminUnlockedProvider = NotifierProvider<ValueNotifierOf<bool>, bool>(() => ValueNotifierOf(false));
