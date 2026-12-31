// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Kaffeepott';

  @override
  String get navTally => 'Strichliste';

  @override
  String get navBalance => 'Guthaben';

  @override
  String get navMembers => 'Mitglieder';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get modeKiosk => 'Kiosk-Modus';

  @override
  String get modeAdmin => 'Admin-Modus';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get close => 'Schließen';

  @override
  String get remove => 'Entfernen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get apply => 'Übernehmen';

  @override
  String errorGeneric(String error) {
    return 'Fehler: $error';
  }

  @override
  String get defaultKioskName => 'Kaffeemaschine';

  @override
  String get pinEnter => 'Admin-PIN eingeben';

  @override
  String get pinWrong => 'Falsche PIN';

  @override
  String get pinNew => 'Neue Admin-PIN';

  @override
  String get pinRepeat => 'PIN wiederholen';

  @override
  String get pinMismatch => 'PINs stimmen nicht überein';

  @override
  String get pinSet => 'Admin-PIN gesetzt';

  @override
  String dateToday(String time) {
    return 'Heute, $time';
  }

  @override
  String dateYesterday(String time) {
    return 'Gestern, $time';
  }

  @override
  String timeSuffix(String time) {
    return '$time Uhr';
  }

  @override
  String get entryBeverage => 'Getränk';

  @override
  String get entryDeposit => 'Einzahlung';

  @override
  String entryDepositNote(String note) {
    return 'Einzahlung ($note)';
  }

  @override
  String get entryCorrection => 'Korrektur';

  @override
  String entryCorrectionNote(String note) {
    return 'Korrektur ($note)';
  }

  @override
  String get entryReversal => 'Storno';

  @override
  String entryReversalOf(String beverage) {
    return 'Storno $beverage';
  }

  @override
  String get entryOpening => 'Startguthaben';

  @override
  String get errMemberNotFound => 'Mitglied nicht gefunden';

  @override
  String errMemberInactive(String name) {
    return '$name ist inaktiv';
  }

  @override
  String get errBeverageUnavailable => 'Getränk nicht verfügbar';

  @override
  String get errEntryNotFound => 'Buchung nicht gefunden';

  @override
  String get errReverseReversal => 'Ein Storno kann nicht storniert werden';

  @override
  String get errDepositPositive => 'Einzahlungen müssen größer als 0 sein';

  @override
  String get errAmountZero => 'Betrag darf nicht 0 sein';

  @override
  String get errNameRequired => 'Bitte einen Namen angeben';

  @override
  String get tallyTitle => 'Strichliste & Schnellbuchung';

  @override
  String tallySubtitle(String location) {
    return 'Kiosk-Modus • $location';
  }

  @override
  String tallySubtitleSingle(String location, String beverage, String price) {
    return 'Kiosk-Modus • $location • $beverage $price';
  }

  @override
  String get tallyEmpty =>
      'Noch keine aktiven Mitglieder – unter „Mitglieder“ anlegen.';

  @override
  String tallyBooked(String name, String amount, String beverage) {
    return '$name: $amount ($beverage)';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get tallyNothingToReverse => 'Keine Buchung zum Stornieren';

  @override
  String tallyReversed(String name, String amount, String beverage) {
    return 'Storniert: $name $amount ($beverage)';
  }

  @override
  String today(int count) {
    return 'Heute: $count';
  }

  @override
  String get balanceTitle => 'Guthaben verwalten & Einzahlungen';

  @override
  String get balanceSubtitle => 'Kontoaufladung & Kassenbuchung';

  @override
  String get filterAll => 'Alle';

  @override
  String filterNegative(int count) {
    return 'Im Minus  $count';
  }

  @override
  String get searchName => 'Name suchen…';

  @override
  String get selectPerson => 'Person auswählen';

  @override
  String get currentBalance => 'Aktueller Kontostand: ';

  @override
  String get quickDeposit => 'Schnell-Einzahlung';

  @override
  String get modeDeposit => 'Einzahlung';

  @override
  String get modeCorrection => 'Korrektur';

  @override
  String get correctionCredit => '+ Gutschrift';

  @override
  String get correctionDebit => '− Abzug/Auszahlung';

  @override
  String get inputLabel => 'Eingabe:';

  @override
  String get bookAmount => 'Betrag verbuchen';

  @override
  String recentTransactions(String name) {
    return 'Letzte Transaktionen ($name)';
  }

  @override
  String depositDone(String name, String amount) {
    return '$name: $amount eingezahlt';
  }

  @override
  String correctionDone(String name, String amount) {
    return '$name: $amount korrigiert';
  }

  @override
  String get membersTitle => 'Mitgliederliste & Statistik';

  @override
  String get membersSubtitle => 'Verwaltung des Teams & Kaffeeverbrauch';

  @override
  String get searchMember => 'Mitglied suchen…';

  @override
  String get sortLabel => 'Sortieren';

  @override
  String get sortAlpha => 'Alphabetisch';

  @override
  String get sortBalance => 'Guthaben';

  @override
  String get sortMonth => 'Verbrauch (Monat)';

  @override
  String get sortTotal => 'Verbrauch (Gesamt)';

  @override
  String get addMember => 'Mitglied anlegen';

  @override
  String get colName => 'Name';

  @override
  String get colActions => 'Aktionen';

  @override
  String get noMembers => 'Keine Mitglieder';

  @override
  String get inactive => 'inaktiv';

  @override
  String get actionDeposit => 'Einzahlung';

  @override
  String get actionRemove => 'Archivieren / Löschen';

  @override
  String removeTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeArchiveHint =>
      'Mitglieder mit Buchungen werden archiviert – die Historie bleibt für die Kassenprüfung erhalten.';

  @override
  String memberArchived(String name) {
    return '$name archiviert';
  }

  @override
  String memberDeleted(String name) {
    return '$name gelöscht';
  }

  @override
  String get editMember => 'Mitglied bearbeiten';

  @override
  String get firstName => 'Vorname';

  @override
  String get lastName => 'Nachname';

  @override
  String get shortName => 'Kürzel (optional)';

  @override
  String openingBalance(String currency) {
    return 'Startguthaben ($currency)';
  }

  @override
  String get openingBalanceInvalid => 'Startguthaben ungültig';

  @override
  String get openingBalanceViaBalance => 'Änderungen über „Guthaben“';

  @override
  String get favoriteBeverage => 'Lieblingsgetränk (optional)';

  @override
  String get favoriteNone => '– keins –';

  @override
  String get favoriteHint =>
      'Erscheint als eigener Button auf der Kachel in der Strichliste';

  @override
  String get activeInactive => 'Aktiv / Inaktiv';

  @override
  String get activeHint =>
      'Für Urlaub oder ausgeschiedene Kollegen, ohne Historie zu löschen';

  @override
  String get settingsTitle => 'Preise, Getränke & Kassen-Einstellungen';

  @override
  String get settingsSubtitle =>
      'Admin-Bereich • Kassenführung & Systemsteuerung';

  @override
  String get pinLock => 'PIN-geschützt • Sperren';

  @override
  String get beveragesCard => 'Getränke & Preise';

  @override
  String get beveragesCardHint =>
      'Produkte verwalten & Preise anpassen (Schritte à 10 ct)';

  @override
  String get priceDown => '−10 ct';

  @override
  String get priceUp => '+10 ct';

  @override
  String get addBeverage => 'Neues Getränk hinzufügen';

  @override
  String get cashCard => 'Kassenbestand & Einkäufe';

  @override
  String get cashCardHint => 'Bargeldabgleich & Kassenbuch';

  @override
  String get cashCounted => 'Bargeld gezählt';

  @override
  String get cashExample => 'z. B. 248,00';

  @override
  String get expectedCash => 'Soll-Kasse (Bargeld):';

  @override
  String get realCash => 'Realer Bargeldbestand:';

  @override
  String get notCounted => 'nicht gezählt';

  @override
  String get differenceSurplus => 'Differenz (Überschuss)';

  @override
  String get differenceShortfall => 'Differenz (Fehlbetrag)';

  @override
  String get bookExpense => 'Ausgabe verbuchen';

  @override
  String get bookExpenseHint => 'Einkäufe wie Bohnen, Milch, Entkalker';

  @override
  String get expensePurpose => 'Zweck / Artikel';

  @override
  String get expensePurposeExample => 'Kaffeebohnen';

  @override
  String expenseAmount(String currency) {
    return 'Betrag ($currency)';
  }

  @override
  String get expenseAmountExample => '18,50';

  @override
  String get expenseMissing => 'Bitte Zweck und Betrag angeben';

  @override
  String expenseBooked(String purpose, String amount) {
    return 'Ausgabe verbucht: $purpose $amount';
  }

  @override
  String get recentExpenses => 'Letzte Ausgaben:';

  @override
  String get systemCard => 'System & Export';

  @override
  String get systemCardHint => 'Schwellenwerte, Berichte & Display';

  @override
  String get balanceWarning => 'Guthaben-Warnung';

  @override
  String get balanceWarningHint => 'Warnung bei Kontostand:';

  @override
  String balanceWarningValue(String amount) {
    return '< $amount';
  }

  @override
  String get balanceWarningTile =>
      'Kachel in Strichliste rot/warnend markieren';

  @override
  String get dataExport => 'Daten-Export';

  @override
  String get dataExportHint =>
      'Monatsabrechnung als CSV (USB-Stick, sonst lokaler Ordner)';

  @override
  String csvExport(String month) {
    return 'CSV-Export $month';
  }

  @override
  String csvExportPrevious(String month) {
    return 'Vormonat $month exportieren';
  }

  @override
  String savedTo(String path) {
    return 'Gespeichert: $path';
  }

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get backupNow => 'Datenbank-Backup jetzt';

  @override
  String backupDone(String path) {
    return 'Backup: $path';
  }

  @override
  String get backupFailed => 'Backup fehlgeschlagen';

  @override
  String get displayOptions => 'Display-Optionen';

  @override
  String get displaySize =>
      'Anzeigegröße (passt sich automatisch an die Bildschirmgröße an):';

  @override
  String get smaller => 'Kleiner';

  @override
  String get larger => 'Größer';

  @override
  String get automatic => 'Automatisch';

  @override
  String automaticTimes(int percent) {
    return 'Automatisch × $percent %';
  }

  @override
  String get keepScreenOn => 'Bildschirm dauerhaft an lassen (Kiosk-Modus)';

  @override
  String get autoReturn => 'Auto-Rückkehr zur Strichliste nach Inaktivität:';

  @override
  String get timeoutOff => 'Aus';

  @override
  String timeoutSeconds(int count) {
    return '$count Sekunden';
  }

  @override
  String timeoutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get accessKiosk => 'Zugang & Kiosk';

  @override
  String get pinChange => 'Admin-PIN ändern';

  @override
  String get pinDefine => 'Admin-PIN festlegen';

  @override
  String get pinProtects => 'Schützt Mitglieder, Statistik & Einstellungen';

  @override
  String get locationName => 'Standortname';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get newBeverage => 'Neues Getränk';

  @override
  String get editBeverage => 'Getränk bearbeiten';

  @override
  String get beverageName => 'Name';

  @override
  String get beveragePrice => 'Preis';

  @override
  String get beveragePriceExample => '0,50';

  @override
  String get beveragePriceInvalid => 'Preis ungültig';

  @override
  String get beverageIcon => 'Icon';

  @override
  String get defaultBeverage =>
      'Standardgetränk (in der Strichliste vorausgewählt)';

  @override
  String get iconCoffee => 'Kaffee';

  @override
  String get iconEspresso => 'Espresso';

  @override
  String get iconCappuccino => 'Cappuccino';

  @override
  String get iconBean => 'Bohne';

  @override
  String get iconLatte => 'Latte / Glas';

  @override
  String get iconTea => 'Tee';

  @override
  String get iconHerbal => 'Kräutertee';

  @override
  String get iconChocolate => 'Kakao';

  @override
  String get iconMilk => 'Milch';

  @override
  String get iconIced => 'Eiskaffee';

  @override
  String get iconHot => 'Heiß';

  @override
  String get iconWater => 'Wasser';

  @override
  String get iconJuice => 'Saft';

  @override
  String get iconSoda => 'Flasche';

  @override
  String get iconBeer => 'Bier';

  @override
  String get iconWine => 'Wein';

  @override
  String get iconSparkling => 'Sekt';

  @override
  String get iconOther => 'Cocktail';

  @override
  String get iconCookie => 'Keks';

  @override
  String get iconCake => 'Kuchen';

  @override
  String get iconBread => 'Brot';

  @override
  String get iconIcecream => 'Eis';

  @override
  String get iconPopcorn => 'Snack';

  @override
  String get iconStar => 'Spezial';

  @override
  String get csvTitle => 'Kaffeepott Monatsabrechnung';

  @override
  String get csvMember => 'Mitglied';

  @override
  String get csvInitials => 'Kürzel';

  @override
  String get csvActive => 'Aktiv';

  @override
  String get csvDrinksMonth => 'Getränke im Monat';

  @override
  String get csvDepositsMonth => 'Einzahlungen im Monat';

  @override
  String get csvSpentMonth => 'Verbrauch im Monat';

  @override
  String get csvBalance => 'Kontostand';

  @override
  String get csvBookings => 'Buchungen';

  @override
  String get csvTime => 'Zeitpunkt';

  @override
  String get csvType => 'Art';

  @override
  String get csvDescription => 'Beschreibung';

  @override
  String get csvAmount => 'Betrag';

  @override
  String get csvReversed => 'Storniert';

  @override
  String get csvExpenses => 'Ausgaben';

  @override
  String get csvPurpose => 'Zweck';

  @override
  String get csvYes => 'ja';

  @override
  String get csvNo => 'nein';

  @override
  String get cashDeposits => 'Einzahlungen & Startguthaben';

  @override
  String get cashCorrections => 'Korrekturen / Auszahlungen';

  @override
  String get cashExpenses => 'Ausgaben (bar bezahlt)';

  @override
  String get memberBalances => 'Guthaben der Mitglieder';

  @override
  String get cashSurplus => 'Kassenüberschuss (Getränke − Einkäufe)';

  @override
  String get archive => 'Archiv';

  @override
  String archiveCount(int count) {
    return 'Archiv  $count';
  }

  @override
  String get archivedEmpty => 'Keine archivierten Mitglieder';

  @override
  String get archived => 'archiviert';

  @override
  String get restore => 'Zurückholen';

  @override
  String memberRestored(String name) {
    return '$name zurückgeholt';
  }

  @override
  String removeSettlePositive(String name, String amount) {
    return '$name hat noch $amount Guthaben. „Auszahlen und entfernen“ bucht die Barauszahlung aus der Kasse.';
  }

  @override
  String removeSettleNegative(String name, String amount) {
    return '$name hat $amount Schulden. „Kassieren und entfernen“ bucht die Barzahlung in die Kasse.';
  }

  @override
  String get settlePayout => 'Auszahlen und entfernen';

  @override
  String get settleCollect => 'Kassieren und entfernen';

  @override
  String get archiveWithoutSettle => 'Ohne Ausgleich archivieren';

  @override
  String get archiveWithoutSettleHint =>
      'Ohne Ausgleich bleibt der Betrag im Archiv stehen und zählt weiter zu den Guthaben.';

  @override
  String get removeDeleteHint =>
      'Ohne Buchungen wird das Mitglied endgültig gelöscht.';

  @override
  String removeBeverageTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeBeverageHint =>
      'Das Getränk verschwindet aus der Strichliste. Bisherige Buchungen bleiben erhalten.';

  @override
  String get tallyNoBeverages =>
      'Noch keine Getränke – unter „Einstellungen“ anlegen.';

  @override
  String get csvTypePurchase => 'Getränk';

  @override
  String get csvTypeDeposit => 'Einzahlung';

  @override
  String get csvTypeCorrection => 'Korrektur';

  @override
  String get csvTypeReversal => 'Storno';

  @override
  String get csvTypeOpening => 'Startguthaben';

  @override
  String get csvArchived => 'archiviert';

  @override
  String get navStatistics => 'Statistik';

  @override
  String get reverseAction => 'Stornieren';

  @override
  String get reverseTitle => 'Buchung stornieren?';

  @override
  String reverseHint(String entry, String amount) {
    return '$entry, $amount. Eine Gegenbuchung gleicht den Betrag aus, die Historie bleibt erhalten.';
  }

  @override
  String reverseDone(String entry, String amount) {
    return 'Storniert: $entry, $amount';
  }

  @override
  String get alreadyReversed => 'Bereits storniert';

  @override
  String get noteOptional => 'Notiz (optional)';

  @override
  String get noteExample => 'z. B. Grund der Korrektur';

  @override
  String get expenseBuyer => 'Eingekauft von (optional)';

  @override
  String get buyerNone => '– keine Angabe –';

  @override
  String get expenseCashHint =>
      'Der Betrag wird bar aus der Kasse entnommen, Guthaben ändern sich nicht.';

  @override
  String get reorderHint => 'Zum Sortieren am Symbol ziehen';

  @override
  String get letterAll => 'Alle';

  @override
  String get cashCount => 'Kassensturz';

  @override
  String get cashCountNow => 'Kasse zählen';

  @override
  String get cashCountHistory => 'Verlauf';

  @override
  String get cashCountEmpty => 'Noch kein Kassensturz';

  @override
  String get cashCountInvalid => 'Bitte einen gültigen Betrag eingeben';

  @override
  String get cashSettle => 'Differenz ausgleichen';

  @override
  String get cashSettleHint =>
      'Bucht die Differenz aus. Danach entspricht die Soll-Kasse dem gezählten Betrag.';

  @override
  String get cashSettled => 'ausgeglichen';

  @override
  String get cashAdjustments => 'Ausgleich aus Kassenstürzen';

  @override
  String get counted => 'Gezählt';

  @override
  String get expected => 'Soll';

  @override
  String get difference => 'Differenz';

  @override
  String get date => 'Datum';

  @override
  String lastBackup(String time) {
    return 'Letztes Backup: $time';
  }

  @override
  String get backupNever => 'Noch kein Backup vorhanden';

  @override
  String get backupWarning =>
      'Das letzte Backup ist fehlgeschlagen. USB-Stick und Speicherplatz prüfen.';

  @override
  String get restoreBackup => 'Backup wiederherstellen';

  @override
  String restoreEmpty(String path) {
    return 'Keine Backups gefunden. Gesucht wird in: $path';
  }

  @override
  String get restoreSafetyCopy => 'Stand vor einer Wiederherstellung';

  @override
  String get restoreConfirmTitle => 'Diesen Stand wiederherstellen?';

  @override
  String restoreConfirmHint(String time) {
    return 'Alle aktuellen Daten werden durch den Stand vom $time ersetzt. Vorher wird der jetzige Stand gesichert. Die aktuelle Admin-PIN bleibt bestehen.';
  }

  @override
  String get restoreDone => 'Backup wiederhergestellt';

  @override
  String get restoreInvalid => 'Die Datei ist kein gültiges Kaffeepott-Backup';

  @override
  String get restoreNewer => 'Das Backup stammt aus einer neueren App-Version';

  @override
  String get restoreNoSafety =>
      'Abgebrochen: Der aktuelle Stand konnte nicht gesichert werden';

  @override
  String get restoreFailed =>
      'Wiederherstellung fehlgeschlagen, die Daten sind unverändert';

  @override
  String get pinProtectBalance => 'Guthaben mit PIN schützen';

  @override
  String get pinProtectBalanceHint =>
      'Einzahlungen und Korrekturen nur mit Admin-PIN';

  @override
  String get showRanking => 'Rangliste in der Statistik';

  @override
  String get showRankingHint => 'Zeigt den Verbrauch einzelner Personen';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get statsSubtitle => 'Verbrauch, Erlös und Einkäufe';

  @override
  String get statsDrinks => 'Getränke';

  @override
  String get statsRevenue => 'Getränkeerlös';

  @override
  String get statsExpenses => 'Einkäufe';

  @override
  String get statsResult => 'Ergebnis';

  @override
  String get statsByDrink => 'Verbrauch pro Getränk';

  @override
  String get statsMonths => 'Erlös und Einkäufe, letzte 6 Monate';

  @override
  String get statsRanking => 'Rangliste';

  @override
  String get statsEmpty => 'Keine Buchungen in diesem Monat';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get csvBuyer => 'Eingekauft von';

  @override
  String get csvAdjustment => 'Ausgleich';
}
