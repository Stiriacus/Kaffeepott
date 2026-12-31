import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/app.dart';
import 'package:kaffeepott/data/db/connection.dart';
import 'package:kaffeepott/data/db/database.dart';
import 'package:kaffeepott/data/repositories/drift_repositories.dart';
import 'package:kaffeepott/domain/entities/app_settings.dart';
import 'package:kaffeepott/domain/usecases/booking.dart';
import 'package:kaffeepott/platform/file_services.dart';
import 'package:kaffeepott/platform/kiosk_display.dart';
import 'package:kaffeepott/platform/storage_paths.dart';
import 'package:kaffeepott/presentation/providers.dart';
import 'package:kaffeepott/presentation/shell/app_shell.dart';
import 'package:kaffeepott/presentation/theme.dart';
import 'package:material_ui/material_ui.dart';

class _Display implements KioskDisplay {
  @override
  bool get isSupported => true;
  @override
  Future<void> setKeepScreenOn(bool on) async {}
}

class _NoBackup extends BackupService {
  _NoBackup(super.db, super.paths);
  @override
  Future<String?> backupNow() async => null;
  @override
  void scheduleBackup({Duration delay = Duration.zero}) {}
  @override
  Stream<BackupStatus> watchStatus() => Stream.value(const BackupStatus(failed: true));
  @override
  Future<List<BackupFile>> listBackups() async => [
    BackupFile(path: '/usb/kaffeepott-2026-01-02.db', modified: DateTime(2026, 1, 2, 9), isSafetyCopy: false),
  ];
}

/// Mit `--dart-define=SHOTS=<Ordner>` werden Bilder der Seiten abgelegt.
const _shots = String.fromEnvironment('SHOTS');

/// Button-Texte haben im App-Theme keine Schriftfamilie (Systemschrift). Im
/// Test wäre das die breite Testschrift, deshalb hier ausdrücklich Roboto.
ThemeData _testTheme() {
  final t = buildTheme();
  ButtonStyle? roboto(ButtonStyle? s) => s?.copyWith(
    textStyle: WidgetStateProperty.resolveWith(
      (states) => (s.textStyle?.resolve(states) ?? const TextStyle()).copyWith(fontFamily: 'Roboto'),
    ),
  );
  return t.copyWith(
    filledButtonTheme: FilledButtonThemeData(style: roboto(t.filledButtonTheme.style)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: roboto(t.outlinedButtonTheme.style)),
    textButtonTheme: TextButtonThemeData(style: roboto(t.textButtonTheme.style)),
    segmentedButtonTheme: SegmentedButtonThemeData(style: roboto(t.segmentedButtonTheme.style)),
    chipTheme: t.chipTheme.copyWith(labelStyle: t.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto')),
    dialogTheme: t.dialogTheme.copyWith(titleTextStyle: t.dialogTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto')),
    listTileTheme: t.listTileTheme.copyWith(
      titleTextStyle: t.listTileTheme.titleTextStyle?.copyWith(fontFamily: 'Roboto'),
    ),
    snackBarTheme: t.snackBarTheme.copyWith(
      contentTextStyle: t.snackBarTheme.contentTextStyle?.copyWith(fontFamily: 'Roboto'),
    ),
  );
}

void main() {
  late KaffeepottDatabase db;
  late DriftLedgerRepository ledger;
  late ProviderContainer container;

  // Echte Schriften laden: Die Testschrift ist viel breiter und würde
  // Überläufe melden, die es in der App nicht gibt.
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    Future<void> load(String family, Iterable<Future<ByteData>> files) async {
      final loader = FontLoader(family);
      files.forEach(loader.addFont);
      await loader.load();
    }

    final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    await load('Roboto', [
      for (final w in ['Regular', 'Medium', 'Bold'])
        Future.value(ByteData.sublistView(File('$dir/Roboto-$w.ttf').readAsBytesSync())),
    ]);
    for (final font in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
      await load(font['family'] as String, [
        for (final f in font['fonts'] as List) rootBundle.load(f['asset'] as String),
      ]);
    }
  });

  Future<void> start(
    WidgetTester tester,
    Size size, {
    int people = 15,
    AppSettings settings = const AppSettings(),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = openInMemoryDatabase();
    final members = DriftMemberRepository(db);
    final beverages = DriftBeverageRepository(db);
    ledger = DriftLedgerRepository(db);
    final drinks = await beverages.listActive();
    const first = ['Anna', 'Bernd', 'Clara', 'Ömer', 'Emil', 'Frida', 'Gustav', 'Olga'];
    for (var i = 0; i < people; i++) {
      final id = await CreateMember(members, ledger)(
        firstName: first[i % first.length],
        lastName: 'Musterfrau-$i',
        openingBalanceCents: 1000,
      );
      for (var n = 0; n <= i % 4; n++) {
        await BookBeverage(members, beverages, ledger)(memberId: id, beverageId: drinks[(i + n) % 6].id);
      }
    }
    await DriftExpenseRepository(db).insert(purpose: 'Kaffeebohnen', amountCents: 1850, buyer: 'Anna Musterfrau-0');
    await DriftCashCountRepository(db).insert(countedCents: 13000, settle: true);
    await DriftSettingsRepository(db).save(settings);
    final paths = StoragePaths(dataDir: Directory.systemTemp, isThinClient: false);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        storagePathsProvider.overrideWithValue(paths),
        kioskDisplayProvider.overrideWithValue(_Display()),
        backupServiceProvider.overrideWithValue(_NoBackup(db, paths)),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: KaffeepottApp(theme: _testTheme()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  Future<void> go(WidgetTester tester, AppSection s) async {
    container.read(sectionProvider.notifier).set(s);
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(Uri.file('$_shots/$name.png')));
  }

  for (final (label, size) in [('quer', const Size(1280, 800)), ('hoch', const Size(800, 1280))]) {
    testWidgets('Alle Seiten ohne Überlauf ($label)', (tester) async {
      await start(tester, size, settings: const AppSettings(showRanking: true));
      for (final s in AppSection.values) {
        await go(tester, s);
        if (s == AppSection.balance) {
          await tester.tap(find.text('Anna Musterfrau-0'));
          await tester.pumpAndSettle();
        }
        await shot(tester, '${label}_${s.name}');
      }
      // Kassen- und Systemkarte bis ans Ende scrollen (hoch: ganze Seite).
      for (final x in size.width > size.height ? [700.0, 1070.0] : [400.0]) {
        for (var i = 0; i < 6; i++) {
          await tester.dragFrom(Offset(x, 600), const Offset(0, -400));
          await tester.pumpAndSettle();
        }
      }
      expect(find.text('Standortname'), findsOneWidget);
      await shot(tester, '${label}_settings_kasse');
      await stop(tester);
    });
  }

  testWidgets('Getränkeauswahl gilt für Mehrfachbuchung und springt dann zurück', (tester) async {
    await start(tester, const Size(1280, 800), people: 2);
    await tester.tap(find.text('Cappuccino'));
    await tester.pump();
    final plus = find.widgetWithIcon(FilledButton, Icons.add).first;
    await tester.tap(plus);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(plus);
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(tallySelectionProvider).beverageId, isNotNull);
    await tester.pump(const Duration(seconds: 5));
    expect(container.read(tallySelectionProvider).beverageId, isNull);
    final last = (await ledger.watchRecent(1).first).take(2);
    expect(last.map((e) => e.beverageName), ['Cappuccino', 'Cappuccino']);
    await stop(tester);
  });

  testWidgets('Buchstabenleiste filtert, Rückgängig klappt danach noch', (tester) async {
    await start(tester, const Size(1280, 800));
    expect(find.text('O'), findsOneWidget);
    await tester.tap(find.text('O')); // Ömer und Olga
    await tester.pumpAndSettle();
    expect(find.textContaining('Musterfrau'), findsNWidgets(3));
    final before = await ledger.cashFlow();
    await tester.tap(find.widgetWithIcon(FilledButton, Icons.add).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    container.read(tallySelectionProvider.notifier).selectLetter('A');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect((await ledger.cashFlow()).memberBalancesCents, before.memberBalancesCents);
    await stop(tester);
  });

  testWidgets('Einzahlung mit Notiz buchen und stornieren', (tester) async {
    await start(tester, const Size(1280, 800), people: 1);
    await go(tester, AppSection.balance);
    await tester.tap(find.text('Anna Musterfrau-0'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20').first);
    await tester.enterText(find.widgetWithText(TextField, 'Notiz (optional)'), 'Schein');
    await tester.pump();
    await tester.tap(find.text('Betrag verbuchen'));
    await tester.pumpAndSettle();
    final booked = await ledger.balanceOf(1);
    expect(find.text('Einzahlung (Schein)'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.undo).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.undo).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Stornieren'));
    await tester.pumpAndSettle();
    expect(await ledger.balanceOf(1), booked - 2000);
    await stop(tester);
  });

  testWidgets('Guthaben fragt nur mit Schalter nach der PIN', (tester) async {
    await start(tester, const Size(1280, 800), people: 1, settings: const AppSettings(adminPin: '1234'));
    final nav = find.descendant(of: find.byType(AppShell), matching: find.text('Guthaben'));
    await tester.tap(nav.first);
    await tester.pumpAndSettle();
    expect(container.read(sectionProvider), AppSection.balance);
    await go(tester, AppSection.tally);
    await container.read(settingsRepoProvider).save(const AppSettings(adminPin: '1234', protectBalance: true));
    await tester.pumpAndSettle();
    await tester.tap(nav.first);
    await tester.pumpAndSettle();
    expect(find.text('Admin-PIN eingeben'), findsOneWidget);
    expect(container.read(sectionProvider), AppSection.tally);
    await stop(tester);
  });

  testWidgets('Dialoge: Kassensturz, Verlauf, Wiederherstellen', (tester) async {
    await start(tester, const Size(1280, 800), people: 2);
    await go(tester, AppSection.settings);
    Future<void> open(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await open('Kasse zählen');
    await tester.enterText(find.widgetWithText(TextField, 'Bargeld gezählt'), '100,00');
    await tester.pump();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await shot(tester, 'dialog_kassensturz');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final c = container.read(cashCountsProvider).value!.first;
    expect((c.countedCents, c.settled), (10000, true));
    await open('Verlauf');
    await shot(tester, 'dialog_verlauf');
    await tester.tap(find.text('Schließen'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Backup wiederherstellen'),
      find.text('Daten-Export'),
      const Offset(0, -100),
    );
    await open('Backup wiederherstellen');
    await shot(tester, 'dialog_restore');
    expect(find.text('kaffeepott-2026-01-02.db'), findsOneWidget);
    await stop(tester);
  });
}
