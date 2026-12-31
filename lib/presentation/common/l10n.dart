import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/ledger_entry.dart';
import '../../domain/usecases/booking.dart';
import '../../domain/usecases/cash_report.dart';
import '../../platform/file_services.dart';
import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// Unterstützte Sprachen. Neue Sprache: ARB-Datei in lib/l10n anlegen und
/// hier eintragen.
const supportedLanguages = <String, String>{'de': 'Deutsch', 'en': 'English'};

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Wählt die App-Sprache: Einstellung, sonst Systemsprache (Deutsch, wenn
/// das System Deutsch spricht, sonst Englisch).
Locale resolveLocale(String setting, Locale? system) {
  if (supportedLanguages.containsKey(setting)) return Locale(setting);
  return Locale(system?.languageCode == 'de' ? 'de' : 'en');
}

String entryLabel(AppLocalizations l, LedgerEntry e) {
  final note = e.note;
  final hasNote = note != null && note.isNotEmpty;
  return switch (e.type) {
    EntryType.purchase => e.beverageName ?? l.entryBeverage,
    EntryType.deposit => hasNote ? l.entryDepositNote(note) : l.entryDeposit,
    EntryType.correction => hasNote ? l.entryCorrectionNote(note) : l.entryCorrection,
    EntryType.reversal => switch ((e.beverageName, e.reversesType)) {
      (final String name, _) => l.entryReversalOf(name),
      (null, final EntryType type) => l.entryReversalOf(entryTypeLabel(l, type)),
      _ => l.entryReversal,
    },
    EntryType.opening => l.entryOpening,
  };
}

String entryTypeLabel(AppLocalizations l, EntryType t) => switch (t) {
  EntryType.purchase => l.csvTypePurchase,
  EntryType.deposit => l.csvTypeDeposit,
  EntryType.correction => l.csvTypeCorrection,
  EntryType.reversal => l.csvTypeReversal,
  EntryType.opening => l.csvTypeOpening,
};

String bookingErrorText(AppLocalizations l, BookingException e) => switch (e.error) {
  BookingError.memberNotFound => l.errMemberNotFound,
  BookingError.memberInactive => l.errMemberInactive(e.subject ?? ''),
  BookingError.beverageUnavailable => l.errBeverageUnavailable,
  BookingError.entryNotFound => l.errEntryNotFound,
  BookingError.reverseReversal => l.errReverseReversal,
  BookingError.depositMustBePositive => l.errDepositPositive,
  BookingError.amountZero => l.errAmountZero,
  BookingError.nameRequired => l.errNameRequired,
};

String restoreErrorText(AppLocalizations l, RestoreError e) => switch (e) {
  RestoreError.invalidFile => l.restoreInvalid,
  RestoreError.newerVersion => l.restoreNewer,
  RestoreError.safetyCopyFailed => l.restoreNoSafety,
  RestoreError.failed => l.restoreFailed,
};

String kioskNameOf(AppLocalizations l, AppSettings s) => s.kioskName.isEmpty ? l.defaultKioskName : s.kioskName;

CsvLabels csvLabels(AppLocalizations l) => CsvLabels(
  title: l.csvTitle,
  member: l.csvMember,
  initials: l.csvInitials,
  active: l.csvActive,
  drinksMonth: l.csvDrinksMonth,
  depositsMonth: l.csvDepositsMonth,
  spentMonth: l.csvSpentMonth,
  balance: l.csvBalance,
  bookings: l.csvBookings,
  time: l.csvTime,
  type: l.csvType,
  description: l.csvDescription,
  amount: l.csvAmount,
  reversed: l.csvReversed,
  expenses: l.csvExpenses,
  purpose: l.csvPurpose,
  yes: l.csvYes,
  no: l.csvNo,
  archived: l.csvArchived,
  buyer: l.csvBuyer,
  cashCounts: l.cashCount,
  counted: l.counted,
  expected: l.expected,
  difference: l.difference,
  adjustment: l.csvAdjustment,
);

String iconLabel(AppLocalizations l, String key) => switch (key) {
  'coffee' => l.iconCoffee,
  'espresso' => l.iconEspresso,
  'cappuccino' => l.iconCappuccino,
  'bean' => l.iconBean,
  'latte' => l.iconLatte,
  'tea' => l.iconTea,
  'herbal' => l.iconHerbal,
  'chocolate' => l.iconChocolate,
  'milk' => l.iconMilk,
  'iced' => l.iconIced,
  'hot' => l.iconHot,
  'water' => l.iconWater,
  'juice' => l.iconJuice,
  'soda' => l.iconSoda,
  'beer' => l.iconBeer,
  'wine' => l.iconWine,
  'sparkling' => l.iconSparkling,
  'cookie' => l.iconCookie,
  'cake' => l.iconCake,
  'bread' => l.iconBread,
  'icecream' => l.iconIcecream,
  'popcorn' => l.iconPopcorn,
  'star' => l.iconStar,
  _ => l.iconOther,
};
