import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Kaffeepott'**
  String get appTitle;

  /// No description provided for @navTally.
  ///
  /// In de, this message translates to:
  /// **'Strichliste'**
  String get navTally;

  /// No description provided for @navBalance.
  ///
  /// In de, this message translates to:
  /// **'Guthaben'**
  String get navBalance;

  /// No description provided for @navMembers.
  ///
  /// In de, this message translates to:
  /// **'Mitglieder'**
  String get navMembers;

  /// No description provided for @navSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get navSettings;

  /// No description provided for @modeKiosk.
  ///
  /// In de, this message translates to:
  /// **'Kiosk-Modus'**
  String get modeKiosk;

  /// No description provided for @modeAdmin.
  ///
  /// In de, this message translates to:
  /// **'Admin-Modus'**
  String get modeAdmin;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get close;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get remove;

  /// No description provided for @edit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get edit;

  /// No description provided for @apply.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get apply;

  /// No description provided for @errorGeneric.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {error}'**
  String errorGeneric(String error);

  /// No description provided for @defaultKioskName.
  ///
  /// In de, this message translates to:
  /// **'Kaffeemaschine'**
  String get defaultKioskName;

  /// No description provided for @pinEnter.
  ///
  /// In de, this message translates to:
  /// **'Admin-PIN eingeben'**
  String get pinEnter;

  /// No description provided for @pinWrong.
  ///
  /// In de, this message translates to:
  /// **'Falsche PIN'**
  String get pinWrong;

  /// No description provided for @pinNew.
  ///
  /// In de, this message translates to:
  /// **'Neue Admin-PIN'**
  String get pinNew;

  /// No description provided for @pinRepeat.
  ///
  /// In de, this message translates to:
  /// **'PIN wiederholen'**
  String get pinRepeat;

  /// No description provided for @pinMismatch.
  ///
  /// In de, this message translates to:
  /// **'PINs stimmen nicht überein'**
  String get pinMismatch;

  /// No description provided for @pinSet.
  ///
  /// In de, this message translates to:
  /// **'Admin-PIN gesetzt'**
  String get pinSet;

  /// No description provided for @dateToday.
  ///
  /// In de, this message translates to:
  /// **'Heute, {time}'**
  String dateToday(String time);

  /// No description provided for @dateYesterday.
  ///
  /// In de, this message translates to:
  /// **'Gestern, {time}'**
  String dateYesterday(String time);

  /// No description provided for @timeSuffix.
  ///
  /// In de, this message translates to:
  /// **'{time} Uhr'**
  String timeSuffix(String time);

  /// No description provided for @entryBeverage.
  ///
  /// In de, this message translates to:
  /// **'Getränk'**
  String get entryBeverage;

  /// No description provided for @entryDeposit.
  ///
  /// In de, this message translates to:
  /// **'Einzahlung'**
  String get entryDeposit;

  /// No description provided for @entryDepositNote.
  ///
  /// In de, this message translates to:
  /// **'Einzahlung ({note})'**
  String entryDepositNote(String note);

  /// No description provided for @entryCorrection.
  ///
  /// In de, this message translates to:
  /// **'Korrektur'**
  String get entryCorrection;

  /// No description provided for @entryCorrectionNote.
  ///
  /// In de, this message translates to:
  /// **'Korrektur ({note})'**
  String entryCorrectionNote(String note);

  /// No description provided for @entryReversal.
  ///
  /// In de, this message translates to:
  /// **'Storno'**
  String get entryReversal;

  /// No description provided for @entryReversalOf.
  ///
  /// In de, this message translates to:
  /// **'Storno {beverage}'**
  String entryReversalOf(String beverage);

  /// No description provided for @entryOpening.
  ///
  /// In de, this message translates to:
  /// **'Startguthaben'**
  String get entryOpening;

  /// No description provided for @errMemberNotFound.
  ///
  /// In de, this message translates to:
  /// **'Mitglied nicht gefunden'**
  String get errMemberNotFound;

  /// No description provided for @errMemberInactive.
  ///
  /// In de, this message translates to:
  /// **'{name} ist inaktiv'**
  String errMemberInactive(String name);

  /// No description provided for @errBeverageUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Getränk nicht verfügbar'**
  String get errBeverageUnavailable;

  /// No description provided for @errEntryNotFound.
  ///
  /// In de, this message translates to:
  /// **'Buchung nicht gefunden'**
  String get errEntryNotFound;

  /// No description provided for @errReverseReversal.
  ///
  /// In de, this message translates to:
  /// **'Ein Storno kann nicht storniert werden'**
  String get errReverseReversal;

  /// No description provided for @errDepositPositive.
  ///
  /// In de, this message translates to:
  /// **'Einzahlungen müssen größer als 0 sein'**
  String get errDepositPositive;

  /// No description provided for @errAmountZero.
  ///
  /// In de, this message translates to:
  /// **'Betrag darf nicht 0 sein'**
  String get errAmountZero;

  /// No description provided for @errNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen angeben'**
  String get errNameRequired;

  /// No description provided for @tallyTitle.
  ///
  /// In de, this message translates to:
  /// **'Strichliste & Schnellbuchung'**
  String get tallyTitle;

  /// No description provided for @tallySubtitle.
  ///
  /// In de, this message translates to:
  /// **'Kiosk-Modus • {location}'**
  String tallySubtitle(String location);

  /// No description provided for @tallySubtitleSingle.
  ///
  /// In de, this message translates to:
  /// **'Kiosk-Modus • {location} • {beverage} {price}'**
  String tallySubtitleSingle(String location, String beverage, String price);

  /// No description provided for @tallyEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine aktiven Mitglieder – unter „Mitglieder“ anlegen.'**
  String get tallyEmpty;

  /// No description provided for @tallyBooked.
  ///
  /// In de, this message translates to:
  /// **'{name}: {amount} ({beverage})'**
  String tallyBooked(String name, String amount, String beverage);

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @tallyNothingToReverse.
  ///
  /// In de, this message translates to:
  /// **'Keine Buchung zum Stornieren'**
  String get tallyNothingToReverse;

  /// No description provided for @tallyReversed.
  ///
  /// In de, this message translates to:
  /// **'Storniert: {name} {amount} ({beverage})'**
  String tallyReversed(String name, String amount, String beverage);

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute: {count}'**
  String today(int count);

  /// No description provided for @balanceTitle.
  ///
  /// In de, this message translates to:
  /// **'Guthaben verwalten & Einzahlungen'**
  String get balanceTitle;

  /// No description provided for @balanceSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Kontoaufladung & Kassenbuchung'**
  String get balanceSubtitle;

  /// No description provided for @filterAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get filterAll;

  /// No description provided for @filterNegative.
  ///
  /// In de, this message translates to:
  /// **'Im Minus  {count}'**
  String filterNegative(int count);

  /// No description provided for @searchName.
  ///
  /// In de, this message translates to:
  /// **'Name suchen…'**
  String get searchName;

  /// No description provided for @selectPerson.
  ///
  /// In de, this message translates to:
  /// **'Person auswählen'**
  String get selectPerson;

  /// No description provided for @currentBalance.
  ///
  /// In de, this message translates to:
  /// **'Aktueller Kontostand: '**
  String get currentBalance;

  /// No description provided for @quickDeposit.
  ///
  /// In de, this message translates to:
  /// **'Schnell-Einzahlung'**
  String get quickDeposit;

  /// No description provided for @modeDeposit.
  ///
  /// In de, this message translates to:
  /// **'Einzahlung'**
  String get modeDeposit;

  /// No description provided for @modeCorrection.
  ///
  /// In de, this message translates to:
  /// **'Korrektur'**
  String get modeCorrection;

  /// No description provided for @correctionCredit.
  ///
  /// In de, this message translates to:
  /// **'+ Gutschrift'**
  String get correctionCredit;

  /// No description provided for @correctionDebit.
  ///
  /// In de, this message translates to:
  /// **'− Abzug/Auszahlung'**
  String get correctionDebit;

  /// No description provided for @inputLabel.
  ///
  /// In de, this message translates to:
  /// **'Eingabe:'**
  String get inputLabel;

  /// No description provided for @bookAmount.
  ///
  /// In de, this message translates to:
  /// **'Betrag verbuchen'**
  String get bookAmount;

  /// No description provided for @recentTransactions.
  ///
  /// In de, this message translates to:
  /// **'Letzte Transaktionen ({name})'**
  String recentTransactions(String name);

  /// No description provided for @depositDone.
  ///
  /// In de, this message translates to:
  /// **'{name}: {amount} eingezahlt'**
  String depositDone(String name, String amount);

  /// No description provided for @correctionDone.
  ///
  /// In de, this message translates to:
  /// **'{name}: {amount} korrigiert'**
  String correctionDone(String name, String amount);

  /// No description provided for @membersTitle.
  ///
  /// In de, this message translates to:
  /// **'Mitgliederliste & Statistik'**
  String get membersTitle;

  /// No description provided for @membersSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Verwaltung des Teams & Kaffeeverbrauch'**
  String get membersSubtitle;

  /// No description provided for @searchMember.
  ///
  /// In de, this message translates to:
  /// **'Mitglied suchen…'**
  String get searchMember;

  /// No description provided for @sortLabel.
  ///
  /// In de, this message translates to:
  /// **'Sortieren'**
  String get sortLabel;

  /// No description provided for @sortAlpha.
  ///
  /// In de, this message translates to:
  /// **'Alphabetisch'**
  String get sortAlpha;

  /// No description provided for @sortBalance.
  ///
  /// In de, this message translates to:
  /// **'Guthaben'**
  String get sortBalance;

  /// No description provided for @sortMonth.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch (Monat)'**
  String get sortMonth;

  /// No description provided for @sortTotal.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch (Gesamt)'**
  String get sortTotal;

  /// No description provided for @addMember.
  ///
  /// In de, this message translates to:
  /// **'Mitglied anlegen'**
  String get addMember;

  /// No description provided for @colName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get colName;

  /// No description provided for @colActions.
  ///
  /// In de, this message translates to:
  /// **'Aktionen'**
  String get colActions;

  /// No description provided for @noMembers.
  ///
  /// In de, this message translates to:
  /// **'Keine Mitglieder'**
  String get noMembers;

  /// No description provided for @inactive.
  ///
  /// In de, this message translates to:
  /// **'inaktiv'**
  String get inactive;

  /// No description provided for @actionDeposit.
  ///
  /// In de, this message translates to:
  /// **'Einzahlung'**
  String get actionDeposit;

  /// No description provided for @actionRemove.
  ///
  /// In de, this message translates to:
  /// **'Archivieren / Löschen'**
  String get actionRemove;

  /// No description provided for @removeTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} entfernen?'**
  String removeTitle(String name);

  /// No description provided for @removeArchiveHint.
  ///
  /// In de, this message translates to:
  /// **'Mitglieder mit Buchungen werden archiviert – die Historie bleibt für die Kassenprüfung erhalten.'**
  String get removeArchiveHint;

  /// No description provided for @memberArchived.
  ///
  /// In de, this message translates to:
  /// **'{name} archiviert'**
  String memberArchived(String name);

  /// No description provided for @memberDeleted.
  ///
  /// In de, this message translates to:
  /// **'{name} gelöscht'**
  String memberDeleted(String name);

  /// No description provided for @editMember.
  ///
  /// In de, this message translates to:
  /// **'Mitglied bearbeiten'**
  String get editMember;

  /// No description provided for @firstName.
  ///
  /// In de, this message translates to:
  /// **'Vorname'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In de, this message translates to:
  /// **'Nachname'**
  String get lastName;

  /// No description provided for @shortName.
  ///
  /// In de, this message translates to:
  /// **'Kürzel (optional)'**
  String get shortName;

  /// No description provided for @openingBalance.
  ///
  /// In de, this message translates to:
  /// **'Startguthaben ({currency})'**
  String openingBalance(String currency);

  /// No description provided for @openingBalanceInvalid.
  ///
  /// In de, this message translates to:
  /// **'Startguthaben ungültig'**
  String get openingBalanceInvalid;

  /// No description provided for @openingBalanceViaBalance.
  ///
  /// In de, this message translates to:
  /// **'Änderungen über „Guthaben“'**
  String get openingBalanceViaBalance;

  /// No description provided for @favoriteBeverage.
  ///
  /// In de, this message translates to:
  /// **'Lieblingsgetränk (optional)'**
  String get favoriteBeverage;

  /// No description provided for @favoriteNone.
  ///
  /// In de, this message translates to:
  /// **'– keins –'**
  String get favoriteNone;

  /// No description provided for @favoriteHint.
  ///
  /// In de, this message translates to:
  /// **'Erscheint als eigener Button auf der Kachel in der Strichliste'**
  String get favoriteHint;

  /// No description provided for @activeInactive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv / Inaktiv'**
  String get activeInactive;

  /// No description provided for @activeHint.
  ///
  /// In de, this message translates to:
  /// **'Für Urlaub oder ausgeschiedene Kollegen, ohne Historie zu löschen'**
  String get activeHint;

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Preise, Getränke & Kassen-Einstellungen'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Admin-Bereich • Kassenführung & Systemsteuerung'**
  String get settingsSubtitle;

  /// No description provided for @pinLock.
  ///
  /// In de, this message translates to:
  /// **'PIN-geschützt • Sperren'**
  String get pinLock;

  /// No description provided for @beveragesCard.
  ///
  /// In de, this message translates to:
  /// **'Getränke & Preise'**
  String get beveragesCard;

  /// No description provided for @beveragesCardHint.
  ///
  /// In de, this message translates to:
  /// **'Produkte verwalten & Preise anpassen (Schritte à 10 ct)'**
  String get beveragesCardHint;

  /// No description provided for @priceDown.
  ///
  /// In de, this message translates to:
  /// **'−10 ct'**
  String get priceDown;

  /// No description provided for @priceUp.
  ///
  /// In de, this message translates to:
  /// **'+10 ct'**
  String get priceUp;

  /// No description provided for @addBeverage.
  ///
  /// In de, this message translates to:
  /// **'Neues Getränk hinzufügen'**
  String get addBeverage;

  /// No description provided for @cashCard.
  ///
  /// In de, this message translates to:
  /// **'Kassenbestand & Einkäufe'**
  String get cashCard;

  /// No description provided for @cashCardHint.
  ///
  /// In de, this message translates to:
  /// **'Bargeldabgleich & Kassenbuch'**
  String get cashCardHint;

  /// No description provided for @cashCounted.
  ///
  /// In de, this message translates to:
  /// **'Bargeld gezählt'**
  String get cashCounted;

  /// No description provided for @cashExample.
  ///
  /// In de, this message translates to:
  /// **'z. B. 248,00'**
  String get cashExample;

  /// No description provided for @expectedCash.
  ///
  /// In de, this message translates to:
  /// **'Soll-Kasse (Bargeld):'**
  String get expectedCash;

  /// No description provided for @realCash.
  ///
  /// In de, this message translates to:
  /// **'Realer Bargeldbestand:'**
  String get realCash;

  /// No description provided for @notCounted.
  ///
  /// In de, this message translates to:
  /// **'nicht gezählt'**
  String get notCounted;

  /// No description provided for @differenceSurplus.
  ///
  /// In de, this message translates to:
  /// **'Differenz (Überschuss)'**
  String get differenceSurplus;

  /// No description provided for @differenceShortfall.
  ///
  /// In de, this message translates to:
  /// **'Differenz (Fehlbetrag)'**
  String get differenceShortfall;

  /// No description provided for @bookExpense.
  ///
  /// In de, this message translates to:
  /// **'Ausgabe verbuchen'**
  String get bookExpense;

  /// No description provided for @bookExpenseHint.
  ///
  /// In de, this message translates to:
  /// **'Einkäufe wie Bohnen, Milch, Entkalker'**
  String get bookExpenseHint;

  /// No description provided for @expensePurpose.
  ///
  /// In de, this message translates to:
  /// **'Zweck / Artikel'**
  String get expensePurpose;

  /// No description provided for @expensePurposeExample.
  ///
  /// In de, this message translates to:
  /// **'Kaffeebohnen'**
  String get expensePurposeExample;

  /// No description provided for @expenseAmount.
  ///
  /// In de, this message translates to:
  /// **'Betrag ({currency})'**
  String expenseAmount(String currency);

  /// No description provided for @expenseAmountExample.
  ///
  /// In de, this message translates to:
  /// **'18,50'**
  String get expenseAmountExample;

  /// No description provided for @expenseMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte Zweck und Betrag angeben'**
  String get expenseMissing;

  /// No description provided for @expenseBooked.
  ///
  /// In de, this message translates to:
  /// **'Ausgabe verbucht: {purpose} {amount}'**
  String expenseBooked(String purpose, String amount);

  /// No description provided for @recentExpenses.
  ///
  /// In de, this message translates to:
  /// **'Letzte Ausgaben:'**
  String get recentExpenses;

  /// No description provided for @systemCard.
  ///
  /// In de, this message translates to:
  /// **'System & Export'**
  String get systemCard;

  /// No description provided for @systemCardHint.
  ///
  /// In de, this message translates to:
  /// **'Schwellenwerte, Berichte & Display'**
  String get systemCardHint;

  /// No description provided for @balanceWarning.
  ///
  /// In de, this message translates to:
  /// **'Guthaben-Warnung'**
  String get balanceWarning;

  /// No description provided for @balanceWarningHint.
  ///
  /// In de, this message translates to:
  /// **'Warnung bei Kontostand:'**
  String get balanceWarningHint;

  /// No description provided for @balanceWarningValue.
  ///
  /// In de, this message translates to:
  /// **'< {amount}'**
  String balanceWarningValue(String amount);

  /// No description provided for @balanceWarningTile.
  ///
  /// In de, this message translates to:
  /// **'Kachel in Strichliste rot/warnend markieren'**
  String get balanceWarningTile;

  /// No description provided for @dataExport.
  ///
  /// In de, this message translates to:
  /// **'Daten-Export'**
  String get dataExport;

  /// No description provided for @dataExportHint.
  ///
  /// In de, this message translates to:
  /// **'Monatsabrechnung als CSV (USB-Stick, sonst lokaler Ordner)'**
  String get dataExportHint;

  /// No description provided for @csvExport.
  ///
  /// In de, this message translates to:
  /// **'CSV-Export {month}'**
  String csvExport(String month);

  /// No description provided for @csvExportPrevious.
  ///
  /// In de, this message translates to:
  /// **'Vormonat {month} exportieren'**
  String csvExportPrevious(String month);

  /// No description provided for @savedTo.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert: {path}'**
  String savedTo(String path);

  /// No description provided for @exportFailed.
  ///
  /// In de, this message translates to:
  /// **'Export fehlgeschlagen: {error}'**
  String exportFailed(String error);

  /// No description provided for @backupNow.
  ///
  /// In de, this message translates to:
  /// **'Datenbank-Backup jetzt'**
  String get backupNow;

  /// No description provided for @backupDone.
  ///
  /// In de, this message translates to:
  /// **'Backup: {path}'**
  String backupDone(String path);

  /// No description provided for @backupFailed.
  ///
  /// In de, this message translates to:
  /// **'Backup fehlgeschlagen'**
  String get backupFailed;

  /// No description provided for @displayOptions.
  ///
  /// In de, this message translates to:
  /// **'Display-Optionen'**
  String get displayOptions;

  /// No description provided for @displaySize.
  ///
  /// In de, this message translates to:
  /// **'Anzeigegröße (passt sich automatisch an die Bildschirmgröße an):'**
  String get displaySize;

  /// No description provided for @smaller.
  ///
  /// In de, this message translates to:
  /// **'Kleiner'**
  String get smaller;

  /// No description provided for @larger.
  ///
  /// In de, this message translates to:
  /// **'Größer'**
  String get larger;

  /// No description provided for @automatic.
  ///
  /// In de, this message translates to:
  /// **'Automatisch'**
  String get automatic;

  /// No description provided for @automaticTimes.
  ///
  /// In de, this message translates to:
  /// **'Automatisch × {percent} %'**
  String automaticTimes(int percent);

  /// No description provided for @keepScreenOn.
  ///
  /// In de, this message translates to:
  /// **'Bildschirm dauerhaft an lassen (Kiosk-Modus)'**
  String get keepScreenOn;

  /// No description provided for @autoReturn.
  ///
  /// In de, this message translates to:
  /// **'Auto-Rückkehr zur Strichliste nach Inaktivität:'**
  String get autoReturn;

  /// No description provided for @timeoutOff.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get timeoutOff;

  /// No description provided for @timeoutSeconds.
  ///
  /// In de, this message translates to:
  /// **'{count} Sekunden'**
  String timeoutSeconds(int count);

  /// No description provided for @timeoutMinutes.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Minute} other{{count} Minuten}}'**
  String timeoutMinutes(int count);

  /// No description provided for @accessKiosk.
  ///
  /// In de, this message translates to:
  /// **'Zugang & Kiosk'**
  String get accessKiosk;

  /// No description provided for @pinChange.
  ///
  /// In de, this message translates to:
  /// **'Admin-PIN ändern'**
  String get pinChange;

  /// No description provided for @pinDefine.
  ///
  /// In de, this message translates to:
  /// **'Admin-PIN festlegen'**
  String get pinDefine;

  /// No description provided for @pinProtects.
  ///
  /// In de, this message translates to:
  /// **'Schützt Mitglieder, Statistik & Einstellungen'**
  String get pinProtects;

  /// No description provided for @locationName.
  ///
  /// In de, this message translates to:
  /// **'Standortname'**
  String get locationName;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get languageSystem;

  /// No description provided for @newBeverage.
  ///
  /// In de, this message translates to:
  /// **'Neues Getränk'**
  String get newBeverage;

  /// No description provided for @editBeverage.
  ///
  /// In de, this message translates to:
  /// **'Getränk bearbeiten'**
  String get editBeverage;

  /// No description provided for @beverageName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get beverageName;

  /// No description provided for @beveragePrice.
  ///
  /// In de, this message translates to:
  /// **'Preis'**
  String get beveragePrice;

  /// No description provided for @beveragePriceExample.
  ///
  /// In de, this message translates to:
  /// **'0,50'**
  String get beveragePriceExample;

  /// No description provided for @beveragePriceInvalid.
  ///
  /// In de, this message translates to:
  /// **'Preis ungültig'**
  String get beveragePriceInvalid;

  /// No description provided for @beverageIcon.
  ///
  /// In de, this message translates to:
  /// **'Icon'**
  String get beverageIcon;

  /// No description provided for @defaultBeverage.
  ///
  /// In de, this message translates to:
  /// **'Standardgetränk (in der Strichliste vorausgewählt)'**
  String get defaultBeverage;

  /// No description provided for @iconCoffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get iconCoffee;

  /// No description provided for @iconEspresso.
  ///
  /// In de, this message translates to:
  /// **'Espresso'**
  String get iconEspresso;

  /// No description provided for @iconCappuccino.
  ///
  /// In de, this message translates to:
  /// **'Cappuccino'**
  String get iconCappuccino;

  /// No description provided for @iconBean.
  ///
  /// In de, this message translates to:
  /// **'Bohne'**
  String get iconBean;

  /// No description provided for @iconLatte.
  ///
  /// In de, this message translates to:
  /// **'Latte / Glas'**
  String get iconLatte;

  /// No description provided for @iconTea.
  ///
  /// In de, this message translates to:
  /// **'Tee'**
  String get iconTea;

  /// No description provided for @iconHerbal.
  ///
  /// In de, this message translates to:
  /// **'Kräutertee'**
  String get iconHerbal;

  /// No description provided for @iconChocolate.
  ///
  /// In de, this message translates to:
  /// **'Kakao'**
  String get iconChocolate;

  /// No description provided for @iconMilk.
  ///
  /// In de, this message translates to:
  /// **'Milch'**
  String get iconMilk;

  /// No description provided for @iconIced.
  ///
  /// In de, this message translates to:
  /// **'Eiskaffee'**
  String get iconIced;

  /// No description provided for @iconHot.
  ///
  /// In de, this message translates to:
  /// **'Heiß'**
  String get iconHot;

  /// No description provided for @iconWater.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get iconWater;

  /// No description provided for @iconJuice.
  ///
  /// In de, this message translates to:
  /// **'Saft'**
  String get iconJuice;

  /// No description provided for @iconSoda.
  ///
  /// In de, this message translates to:
  /// **'Flasche'**
  String get iconSoda;

  /// No description provided for @iconBeer.
  ///
  /// In de, this message translates to:
  /// **'Bier'**
  String get iconBeer;

  /// No description provided for @iconWine.
  ///
  /// In de, this message translates to:
  /// **'Wein'**
  String get iconWine;

  /// No description provided for @iconSparkling.
  ///
  /// In de, this message translates to:
  /// **'Sekt'**
  String get iconSparkling;

  /// No description provided for @iconOther.
  ///
  /// In de, this message translates to:
  /// **'Cocktail'**
  String get iconOther;

  /// No description provided for @iconCookie.
  ///
  /// In de, this message translates to:
  /// **'Keks'**
  String get iconCookie;

  /// No description provided for @iconCake.
  ///
  /// In de, this message translates to:
  /// **'Kuchen'**
  String get iconCake;

  /// No description provided for @iconBread.
  ///
  /// In de, this message translates to:
  /// **'Brot'**
  String get iconBread;

  /// No description provided for @iconIcecream.
  ///
  /// In de, this message translates to:
  /// **'Eis'**
  String get iconIcecream;

  /// No description provided for @iconPopcorn.
  ///
  /// In de, this message translates to:
  /// **'Snack'**
  String get iconPopcorn;

  /// No description provided for @iconStar.
  ///
  /// In de, this message translates to:
  /// **'Spezial'**
  String get iconStar;

  /// No description provided for @csvTitle.
  ///
  /// In de, this message translates to:
  /// **'Kaffeepott Monatsabrechnung'**
  String get csvTitle;

  /// No description provided for @csvMember.
  ///
  /// In de, this message translates to:
  /// **'Mitglied'**
  String get csvMember;

  /// No description provided for @csvInitials.
  ///
  /// In de, this message translates to:
  /// **'Kürzel'**
  String get csvInitials;

  /// No description provided for @csvActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get csvActive;

  /// No description provided for @csvDrinksMonth.
  ///
  /// In de, this message translates to:
  /// **'Getränke im Monat'**
  String get csvDrinksMonth;

  /// No description provided for @csvDepositsMonth.
  ///
  /// In de, this message translates to:
  /// **'Einzahlungen im Monat'**
  String get csvDepositsMonth;

  /// No description provided for @csvSpentMonth.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch im Monat'**
  String get csvSpentMonth;

  /// No description provided for @csvBalance.
  ///
  /// In de, this message translates to:
  /// **'Kontostand'**
  String get csvBalance;

  /// No description provided for @csvBookings.
  ///
  /// In de, this message translates to:
  /// **'Buchungen'**
  String get csvBookings;

  /// No description provided for @csvTime.
  ///
  /// In de, this message translates to:
  /// **'Zeitpunkt'**
  String get csvTime;

  /// No description provided for @csvType.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get csvType;

  /// No description provided for @csvDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get csvDescription;

  /// No description provided for @csvAmount.
  ///
  /// In de, this message translates to:
  /// **'Betrag'**
  String get csvAmount;

  /// No description provided for @csvReversed.
  ///
  /// In de, this message translates to:
  /// **'Storniert'**
  String get csvReversed;

  /// No description provided for @csvExpenses.
  ///
  /// In de, this message translates to:
  /// **'Ausgaben'**
  String get csvExpenses;

  /// No description provided for @csvPurpose.
  ///
  /// In de, this message translates to:
  /// **'Zweck'**
  String get csvPurpose;

  /// No description provided for @csvYes.
  ///
  /// In de, this message translates to:
  /// **'ja'**
  String get csvYes;

  /// No description provided for @csvNo.
  ///
  /// In de, this message translates to:
  /// **'nein'**
  String get csvNo;

  /// No description provided for @cashDeposits.
  ///
  /// In de, this message translates to:
  /// **'Einzahlungen & Startguthaben'**
  String get cashDeposits;

  /// No description provided for @cashCorrections.
  ///
  /// In de, this message translates to:
  /// **'Korrekturen / Auszahlungen'**
  String get cashCorrections;

  /// No description provided for @cashExpenses.
  ///
  /// In de, this message translates to:
  /// **'Ausgaben (bar bezahlt)'**
  String get cashExpenses;

  /// No description provided for @memberBalances.
  ///
  /// In de, this message translates to:
  /// **'Guthaben der Mitglieder'**
  String get memberBalances;

  /// No description provided for @cashSurplus.
  ///
  /// In de, this message translates to:
  /// **'Kassenüberschuss (Getränke − Einkäufe)'**
  String get cashSurplus;

  /// No description provided for @archive.
  ///
  /// In de, this message translates to:
  /// **'Archiv'**
  String get archive;

  /// No description provided for @archiveCount.
  ///
  /// In de, this message translates to:
  /// **'Archiv  {count}'**
  String archiveCount(int count);

  /// No description provided for @archivedEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine archivierten Mitglieder'**
  String get archivedEmpty;

  /// No description provided for @archived.
  ///
  /// In de, this message translates to:
  /// **'archiviert'**
  String get archived;

  /// No description provided for @restore.
  ///
  /// In de, this message translates to:
  /// **'Zurückholen'**
  String get restore;

  /// No description provided for @memberRestored.
  ///
  /// In de, this message translates to:
  /// **'{name} zurückgeholt'**
  String memberRestored(String name);

  /// No description provided for @removeSettlePositive.
  ///
  /// In de, this message translates to:
  /// **'{name} hat noch {amount} Guthaben. „Auszahlen und entfernen“ bucht die Barauszahlung aus der Kasse.'**
  String removeSettlePositive(String name, String amount);

  /// No description provided for @removeSettleNegative.
  ///
  /// In de, this message translates to:
  /// **'{name} hat {amount} Schulden. „Kassieren und entfernen“ bucht die Barzahlung in die Kasse.'**
  String removeSettleNegative(String name, String amount);

  /// No description provided for @settlePayout.
  ///
  /// In de, this message translates to:
  /// **'Auszahlen und entfernen'**
  String get settlePayout;

  /// No description provided for @settleCollect.
  ///
  /// In de, this message translates to:
  /// **'Kassieren und entfernen'**
  String get settleCollect;

  /// No description provided for @archiveWithoutSettle.
  ///
  /// In de, this message translates to:
  /// **'Ohne Ausgleich archivieren'**
  String get archiveWithoutSettle;

  /// No description provided for @archiveWithoutSettleHint.
  ///
  /// In de, this message translates to:
  /// **'Ohne Ausgleich bleibt der Betrag im Archiv stehen und zählt weiter zu den Guthaben.'**
  String get archiveWithoutSettleHint;

  /// No description provided for @removeDeleteHint.
  ///
  /// In de, this message translates to:
  /// **'Ohne Buchungen wird das Mitglied endgültig gelöscht.'**
  String get removeDeleteHint;

  /// No description provided for @removeBeverageTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} entfernen?'**
  String removeBeverageTitle(String name);

  /// No description provided for @removeBeverageHint.
  ///
  /// In de, this message translates to:
  /// **'Das Getränk verschwindet aus der Strichliste. Bisherige Buchungen bleiben erhalten.'**
  String get removeBeverageHint;

  /// No description provided for @tallyNoBeverages.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Getränke – unter „Einstellungen“ anlegen.'**
  String get tallyNoBeverages;

  /// No description provided for @csvTypePurchase.
  ///
  /// In de, this message translates to:
  /// **'Getränk'**
  String get csvTypePurchase;

  /// No description provided for @csvTypeDeposit.
  ///
  /// In de, this message translates to:
  /// **'Einzahlung'**
  String get csvTypeDeposit;

  /// No description provided for @csvTypeCorrection.
  ///
  /// In de, this message translates to:
  /// **'Korrektur'**
  String get csvTypeCorrection;

  /// No description provided for @csvTypeReversal.
  ///
  /// In de, this message translates to:
  /// **'Storno'**
  String get csvTypeReversal;

  /// No description provided for @csvTypeOpening.
  ///
  /// In de, this message translates to:
  /// **'Startguthaben'**
  String get csvTypeOpening;

  /// No description provided for @csvArchived.
  ///
  /// In de, this message translates to:
  /// **'archiviert'**
  String get csvArchived;

  /// No description provided for @navStatistics.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get navStatistics;

  /// No description provided for @reverseAction.
  ///
  /// In de, this message translates to:
  /// **'Stornieren'**
  String get reverseAction;

  /// No description provided for @reverseTitle.
  ///
  /// In de, this message translates to:
  /// **'Buchung stornieren?'**
  String get reverseTitle;

  /// No description provided for @reverseHint.
  ///
  /// In de, this message translates to:
  /// **'{entry}, {amount}. Eine Gegenbuchung gleicht den Betrag aus, die Historie bleibt erhalten.'**
  String reverseHint(String entry, String amount);

  /// No description provided for @reverseDone.
  ///
  /// In de, this message translates to:
  /// **'Storniert: {entry}, {amount}'**
  String reverseDone(String entry, String amount);

  /// No description provided for @alreadyReversed.
  ///
  /// In de, this message translates to:
  /// **'Bereits storniert'**
  String get alreadyReversed;

  /// No description provided for @noteOptional.
  ///
  /// In de, this message translates to:
  /// **'Notiz (optional)'**
  String get noteOptional;

  /// No description provided for @noteExample.
  ///
  /// In de, this message translates to:
  /// **'z. B. Grund der Korrektur'**
  String get noteExample;

  /// No description provided for @expenseBuyer.
  ///
  /// In de, this message translates to:
  /// **'Eingekauft von (optional)'**
  String get expenseBuyer;

  /// No description provided for @buyerNone.
  ///
  /// In de, this message translates to:
  /// **'– keine Angabe –'**
  String get buyerNone;

  /// No description provided for @expenseCashHint.
  ///
  /// In de, this message translates to:
  /// **'Der Betrag wird bar aus der Kasse entnommen, Guthaben ändern sich nicht.'**
  String get expenseCashHint;

  /// No description provided for @reorderHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Sortieren am Symbol ziehen'**
  String get reorderHint;

  /// No description provided for @letterAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get letterAll;

  /// No description provided for @cashCount.
  ///
  /// In de, this message translates to:
  /// **'Kassensturz'**
  String get cashCount;

  /// No description provided for @cashCountNow.
  ///
  /// In de, this message translates to:
  /// **'Kasse zählen'**
  String get cashCountNow;

  /// No description provided for @cashCountHistory.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get cashCountHistory;

  /// No description provided for @cashCountEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Kassensturz'**
  String get cashCountEmpty;

  /// No description provided for @cashCountInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen gültigen Betrag eingeben'**
  String get cashCountInvalid;

  /// No description provided for @cashSettle.
  ///
  /// In de, this message translates to:
  /// **'Differenz ausgleichen'**
  String get cashSettle;

  /// No description provided for @cashSettleHint.
  ///
  /// In de, this message translates to:
  /// **'Bucht die Differenz aus. Danach entspricht die Soll-Kasse dem gezählten Betrag.'**
  String get cashSettleHint;

  /// No description provided for @cashSettled.
  ///
  /// In de, this message translates to:
  /// **'ausgeglichen'**
  String get cashSettled;

  /// No description provided for @cashAdjustments.
  ///
  /// In de, this message translates to:
  /// **'Ausgleich aus Kassenstürzen'**
  String get cashAdjustments;

  /// No description provided for @counted.
  ///
  /// In de, this message translates to:
  /// **'Gezählt'**
  String get counted;

  /// No description provided for @expected.
  ///
  /// In de, this message translates to:
  /// **'Soll'**
  String get expected;

  /// No description provided for @difference.
  ///
  /// In de, this message translates to:
  /// **'Differenz'**
  String get difference;

  /// No description provided for @date.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get date;

  /// No description provided for @lastBackup.
  ///
  /// In de, this message translates to:
  /// **'Letztes Backup: {time}'**
  String lastBackup(String time);

  /// No description provided for @backupNever.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Backup vorhanden'**
  String get backupNever;

  /// No description provided for @backupWarning.
  ///
  /// In de, this message translates to:
  /// **'Das letzte Backup ist fehlgeschlagen. USB-Stick und Speicherplatz prüfen.'**
  String get backupWarning;

  /// No description provided for @restoreBackup.
  ///
  /// In de, this message translates to:
  /// **'Backup wiederherstellen'**
  String get restoreBackup;

  /// No description provided for @restoreEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Backups gefunden. Gesucht wird in: {path}'**
  String restoreEmpty(String path);

  /// No description provided for @restoreSafetyCopy.
  ///
  /// In de, this message translates to:
  /// **'Stand vor einer Wiederherstellung'**
  String get restoreSafetyCopy;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Diesen Stand wiederherstellen?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmHint.
  ///
  /// In de, this message translates to:
  /// **'Alle aktuellen Daten werden durch den Stand vom {time} ersetzt. Vorher wird der jetzige Stand gesichert. Die aktuelle Admin-PIN bleibt bestehen.'**
  String restoreConfirmHint(String time);

  /// No description provided for @restoreDone.
  ///
  /// In de, this message translates to:
  /// **'Backup wiederhergestellt'**
  String get restoreDone;

  /// No description provided for @restoreInvalid.
  ///
  /// In de, this message translates to:
  /// **'Die Datei ist kein gültiges Kaffeepott-Backup'**
  String get restoreInvalid;

  /// No description provided for @restoreNewer.
  ///
  /// In de, this message translates to:
  /// **'Das Backup stammt aus einer neueren App-Version'**
  String get restoreNewer;

  /// No description provided for @restoreNoSafety.
  ///
  /// In de, this message translates to:
  /// **'Abgebrochen: Der aktuelle Stand konnte nicht gesichert werden'**
  String get restoreNoSafety;

  /// No description provided for @restoreFailed.
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellung fehlgeschlagen, die Daten sind unverändert'**
  String get restoreFailed;

  /// No description provided for @pinProtectBalance.
  ///
  /// In de, this message translates to:
  /// **'Guthaben mit PIN schützen'**
  String get pinProtectBalance;

  /// No description provided for @pinProtectBalanceHint.
  ///
  /// In de, this message translates to:
  /// **'Einzahlungen und Korrekturen nur mit Admin-PIN'**
  String get pinProtectBalanceHint;

  /// No description provided for @showRanking.
  ///
  /// In de, this message translates to:
  /// **'Rangliste in der Statistik'**
  String get showRanking;

  /// No description provided for @showRankingHint.
  ///
  /// In de, this message translates to:
  /// **'Zeigt den Verbrauch einzelner Personen'**
  String get showRankingHint;

  /// No description provided for @statsTitle.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get statsTitle;

  /// No description provided for @statsSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch, Erlös und Einkäufe'**
  String get statsSubtitle;

  /// No description provided for @statsDrinks.
  ///
  /// In de, this message translates to:
  /// **'Getränke'**
  String get statsDrinks;

  /// No description provided for @statsRevenue.
  ///
  /// In de, this message translates to:
  /// **'Getränkeerlös'**
  String get statsRevenue;

  /// No description provided for @statsExpenses.
  ///
  /// In de, this message translates to:
  /// **'Einkäufe'**
  String get statsExpenses;

  /// No description provided for @statsResult.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis'**
  String get statsResult;

  /// No description provided for @statsByDrink.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch pro Getränk'**
  String get statsByDrink;

  /// No description provided for @statsMonths.
  ///
  /// In de, this message translates to:
  /// **'Erlös und Einkäufe, letzte 6 Monate'**
  String get statsMonths;

  /// No description provided for @statsRanking.
  ///
  /// In de, this message translates to:
  /// **'Rangliste'**
  String get statsRanking;

  /// No description provided for @statsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Buchungen in diesem Monat'**
  String get statsEmpty;

  /// No description provided for @previousMonth.
  ///
  /// In de, this message translates to:
  /// **'Vorheriger Monat'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In de, this message translates to:
  /// **'Nächster Monat'**
  String get nextMonth;

  /// No description provided for @csvBuyer.
  ///
  /// In de, this message translates to:
  /// **'Eingekauft von'**
  String get csvBuyer;

  /// No description provided for @csvAdjustment.
  ///
  /// In de, this message translates to:
  /// **'Ausgleich'**
  String get csvAdjustment;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
