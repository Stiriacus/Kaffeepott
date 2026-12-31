// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kaffeepott';

  @override
  String get navTally => 'Tally';

  @override
  String get navBalance => 'Balance';

  @override
  String get navMembers => 'Members';

  @override
  String get navSettings => 'Settings';

  @override
  String get modeKiosk => 'Kiosk mode';

  @override
  String get modeAdmin => 'Admin mode';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get remove => 'Remove';

  @override
  String get edit => 'Edit';

  @override
  String get apply => 'Apply';

  @override
  String errorGeneric(String error) {
    return 'Error: $error';
  }

  @override
  String get defaultKioskName => 'Coffee machine';

  @override
  String get pinEnter => 'Enter admin PIN';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get pinNew => 'New admin PIN';

  @override
  String get pinRepeat => 'Repeat PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get pinSet => 'Admin PIN set';

  @override
  String dateToday(String time) {
    return 'Today, $time';
  }

  @override
  String dateYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String timeSuffix(String time) {
    return '$time';
  }

  @override
  String get entryBeverage => 'Drink';

  @override
  String get entryDeposit => 'Deposit';

  @override
  String entryDepositNote(String note) {
    return 'Deposit ($note)';
  }

  @override
  String get entryCorrection => 'Correction';

  @override
  String entryCorrectionNote(String note) {
    return 'Correction ($note)';
  }

  @override
  String get entryReversal => 'Reversal';

  @override
  String entryReversalOf(String beverage) {
    return 'Reversal $beverage';
  }

  @override
  String get entryOpening => 'Opening balance';

  @override
  String get errMemberNotFound => 'Member not found';

  @override
  String errMemberInactive(String name) {
    return '$name is inactive';
  }

  @override
  String get errBeverageUnavailable => 'Drink not available';

  @override
  String get errEntryNotFound => 'Booking not found';

  @override
  String get errReverseReversal => 'A reversal cannot be reversed';

  @override
  String get errDepositPositive => 'Deposits must be greater than 0';

  @override
  String get errAmountZero => 'Amount must not be 0';

  @override
  String get errNameRequired => 'Please enter a name';

  @override
  String get tallyTitle => 'Tally & quick booking';

  @override
  String tallySubtitle(String location) {
    return 'Kiosk mode • $location';
  }

  @override
  String tallySubtitleSingle(String location, String beverage, String price) {
    return 'Kiosk mode • $location • $beverage $price';
  }

  @override
  String get tallyEmpty => 'No active members yet – add them under “Members”.';

  @override
  String tallyBooked(String name, String amount, String beverage) {
    return '$name: $amount ($beverage)';
  }

  @override
  String get undo => 'Undo';

  @override
  String get tallyNothingToReverse => 'Nothing to reverse';

  @override
  String tallyReversed(String name, String amount, String beverage) {
    return 'Reversed: $name $amount ($beverage)';
  }

  @override
  String today(int count) {
    return 'Today: $count';
  }

  @override
  String get balanceTitle => 'Balances & deposits';

  @override
  String get balanceSubtitle => 'Top-ups & cash bookings';

  @override
  String get filterAll => 'All';

  @override
  String filterNegative(int count) {
    return 'In debt  $count';
  }

  @override
  String get searchName => 'Search name…';

  @override
  String get selectPerson => 'Select a person';

  @override
  String get currentBalance => 'Current balance: ';

  @override
  String get quickDeposit => 'Quick deposit';

  @override
  String get modeDeposit => 'Deposit';

  @override
  String get modeCorrection => 'Correction';

  @override
  String get correctionCredit => '+ Credit';

  @override
  String get correctionDebit => '− Debit/Payout';

  @override
  String get inputLabel => 'Amount:';

  @override
  String get bookAmount => 'Book amount';

  @override
  String recentTransactions(String name) {
    return 'Recent transactions ($name)';
  }

  @override
  String depositDone(String name, String amount) {
    return '$name: $amount deposited';
  }

  @override
  String correctionDone(String name, String amount) {
    return '$name: $amount corrected';
  }

  @override
  String get membersTitle => 'Members & statistics';

  @override
  String get membersSubtitle => 'Team management & coffee consumption';

  @override
  String get searchMember => 'Search member…';

  @override
  String get sortLabel => 'Sort';

  @override
  String get sortAlpha => 'Alphabetical';

  @override
  String get sortBalance => 'Balance';

  @override
  String get sortMonth => 'Consumption (month)';

  @override
  String get sortTotal => 'Consumption (total)';

  @override
  String get addMember => 'Add member';

  @override
  String get colName => 'Name';

  @override
  String get colActions => 'Actions';

  @override
  String get noMembers => 'No members';

  @override
  String get inactive => 'inactive';

  @override
  String get actionDeposit => 'Deposit';

  @override
  String get actionRemove => 'Archive / delete';

  @override
  String removeTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeArchiveHint =>
      'Members with bookings are archived – their history is kept for auditing.';

  @override
  String memberArchived(String name) {
    return '$name archived';
  }

  @override
  String memberDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get editMember => 'Edit member';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get shortName => 'Initials (optional)';

  @override
  String openingBalance(String currency) {
    return 'Opening balance ($currency)';
  }

  @override
  String get openingBalanceInvalid => 'Invalid opening balance';

  @override
  String get openingBalanceViaBalance => 'Change via “Balance”';

  @override
  String get favoriteBeverage => 'Favourite drink (optional)';

  @override
  String get favoriteNone => '– none –';

  @override
  String get favoriteHint =>
      'Shown as its own button on the member\'s tally tile';

  @override
  String get activeInactive => 'Active / inactive';

  @override
  String get activeHint =>
      'For holidays or former colleagues, without deleting history';

  @override
  String get settingsTitle => 'Prices, drinks & cash settings';

  @override
  String get settingsSubtitle => 'Admin area • Cash management & system';

  @override
  String get pinLock => 'PIN protected • Lock';

  @override
  String get beveragesCard => 'Drinks & prices';

  @override
  String get beveragesCardHint =>
      'Manage products & adjust prices (steps of 10 ct)';

  @override
  String get priceDown => '−10 ct';

  @override
  String get priceUp => '+10 ct';

  @override
  String get addBeverage => 'Add drink';

  @override
  String get cashCard => 'Cash & purchases';

  @override
  String get cashCardHint => 'Cash reconciliation & cash book';

  @override
  String get cashCounted => 'Cash counted';

  @override
  String get cashExample => 'e.g. 248.00';

  @override
  String get expectedCash => 'Expected cash on hand:';

  @override
  String get realCash => 'Actual cash on hand:';

  @override
  String get notCounted => 'not counted';

  @override
  String get differenceSurplus => 'Difference (surplus)';

  @override
  String get differenceShortfall => 'Difference (shortfall)';

  @override
  String get bookExpense => 'Book expense';

  @override
  String get bookExpenseHint => 'Purchases like beans, milk, descaler';

  @override
  String get expensePurpose => 'Purpose / item';

  @override
  String get expensePurposeExample => 'Coffee beans';

  @override
  String expenseAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get expenseAmountExample => '18.50';

  @override
  String get expenseMissing => 'Please enter purpose and amount';

  @override
  String expenseBooked(String purpose, String amount) {
    return 'Expense booked: $purpose $amount';
  }

  @override
  String get recentExpenses => 'Recent expenses:';

  @override
  String get systemCard => 'System & export';

  @override
  String get systemCardHint => 'Thresholds, reports & display';

  @override
  String get balanceWarning => 'Balance warning';

  @override
  String get balanceWarningHint => 'Warn when balance is:';

  @override
  String balanceWarningValue(String amount) {
    return '< $amount';
  }

  @override
  String get balanceWarningTile => 'Highlight the tally tile in red';

  @override
  String get dataExport => 'Data export';

  @override
  String get dataExportHint =>
      'Monthly statement as CSV (USB stick, otherwise local folder)';

  @override
  String csvExport(String month) {
    return 'CSV export $month';
  }

  @override
  String csvExportPrevious(String month) {
    return 'Export previous month $month';
  }

  @override
  String savedTo(String path) {
    return 'Saved: $path';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get backupNow => 'Back up database now';

  @override
  String backupDone(String path) {
    return 'Backup: $path';
  }

  @override
  String get backupFailed => 'Backup failed';

  @override
  String get displayOptions => 'Display options';

  @override
  String get displaySize =>
      'Display size (adapts automatically to the screen size):';

  @override
  String get smaller => 'Smaller';

  @override
  String get larger => 'Larger';

  @override
  String get automatic => 'Automatic';

  @override
  String automaticTimes(int percent) {
    return 'Automatic × $percent %';
  }

  @override
  String get keepScreenOn => 'Keep screen on (kiosk mode)';

  @override
  String get autoReturn => 'Return to the tally after inactivity:';

  @override
  String get timeoutOff => 'Off';

  @override
  String timeoutSeconds(int count) {
    return '$count seconds';
  }

  @override
  String timeoutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get accessKiosk => 'Access & kiosk';

  @override
  String get pinChange => 'Change admin PIN';

  @override
  String get pinDefine => 'Set admin PIN';

  @override
  String get pinProtects => 'Protects members, statistics & settings';

  @override
  String get locationName => 'Location name';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get newBeverage => 'New drink';

  @override
  String get editBeverage => 'Edit drink';

  @override
  String get beverageName => 'Name';

  @override
  String get beveragePrice => 'Price';

  @override
  String get beveragePriceExample => '0.50';

  @override
  String get beveragePriceInvalid => 'Invalid price';

  @override
  String get beverageIcon => 'Icon';

  @override
  String get defaultBeverage => 'Default drink (preselected in the tally)';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconEspresso => 'Espresso';

  @override
  String get iconCappuccino => 'Cappuccino';

  @override
  String get iconBean => 'Bean';

  @override
  String get iconLatte => 'Latte / glass';

  @override
  String get iconTea => 'Tea';

  @override
  String get iconHerbal => 'Herbal tea';

  @override
  String get iconChocolate => 'Cocoa';

  @override
  String get iconMilk => 'Milk';

  @override
  String get iconIced => 'Iced coffee';

  @override
  String get iconHot => 'Hot';

  @override
  String get iconWater => 'Water';

  @override
  String get iconJuice => 'Juice';

  @override
  String get iconSoda => 'Bottle';

  @override
  String get iconBeer => 'Beer';

  @override
  String get iconWine => 'Wine';

  @override
  String get iconSparkling => 'Sparkling';

  @override
  String get iconOther => 'Cocktail';

  @override
  String get iconCookie => 'Cookie';

  @override
  String get iconCake => 'Cake';

  @override
  String get iconBread => 'Bread';

  @override
  String get iconIcecream => 'Ice cream';

  @override
  String get iconPopcorn => 'Snack';

  @override
  String get iconStar => 'Special';

  @override
  String get csvTitle => 'Kaffeepott monthly statement';

  @override
  String get csvMember => 'Member';

  @override
  String get csvInitials => 'Initials';

  @override
  String get csvActive => 'Active';

  @override
  String get csvDrinksMonth => 'Drinks this month';

  @override
  String get csvDepositsMonth => 'Deposits this month';

  @override
  String get csvSpentMonth => 'Spent this month';

  @override
  String get csvBalance => 'Balance';

  @override
  String get csvBookings => 'Bookings';

  @override
  String get csvTime => 'Time';

  @override
  String get csvType => 'Type';

  @override
  String get csvDescription => 'Description';

  @override
  String get csvAmount => 'Amount';

  @override
  String get csvReversed => 'Reversed';

  @override
  String get csvExpenses => 'Expenses';

  @override
  String get csvPurpose => 'Purpose';

  @override
  String get csvYes => 'yes';

  @override
  String get csvNo => 'no';

  @override
  String get cashDeposits => 'Deposits & opening balances';

  @override
  String get cashCorrections => 'Corrections / payouts';

  @override
  String get cashExpenses => 'Expenses (paid in cash)';

  @override
  String get memberBalances => 'Member balances';

  @override
  String get cashSurplus => 'Fund surplus (drinks − purchases)';

  @override
  String get archive => 'Archive';

  @override
  String archiveCount(int count) {
    return 'Archive  $count';
  }

  @override
  String get archivedEmpty => 'No archived members';

  @override
  String get archived => 'archived';

  @override
  String get restore => 'Restore';

  @override
  String memberRestored(String name) {
    return '$name restored';
  }

  @override
  String removeSettlePositive(String name, String amount) {
    return '$name still has a balance of $amount. “Pay out and remove” books the cash payout from the till.';
  }

  @override
  String removeSettleNegative(String name, String amount) {
    return '$name owes $amount. “Collect and remove” books the cash payment into the till.';
  }

  @override
  String get settlePayout => 'Pay out and remove';

  @override
  String get settleCollect => 'Collect and remove';

  @override
  String get archiveWithoutSettle => 'Archive without settling';

  @override
  String get archiveWithoutSettleHint =>
      'Without settling, the amount stays in the archive and still counts towards member balances.';

  @override
  String get removeDeleteHint =>
      'Without bookings, the member is deleted permanently.';

  @override
  String removeBeverageTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeBeverageHint =>
      'The drink disappears from the tally. Existing bookings are kept.';

  @override
  String get tallyNoBeverages => 'No drinks yet – add them under “Settings”.';

  @override
  String get csvTypePurchase => 'Drink';

  @override
  String get csvTypeDeposit => 'Deposit';

  @override
  String get csvTypeCorrection => 'Correction';

  @override
  String get csvTypeReversal => 'Reversal';

  @override
  String get csvTypeOpening => 'Opening balance';

  @override
  String get csvArchived => 'archived';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get reverseAction => 'Reverse';

  @override
  String get reverseTitle => 'Reverse this booking?';

  @override
  String reverseHint(String entry, String amount) {
    return '$entry, $amount. A counter-booking offsets the amount, the history is kept.';
  }

  @override
  String reverseDone(String entry, String amount) {
    return 'Reversed: $entry, $amount';
  }

  @override
  String get alreadyReversed => 'Already reversed';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteExample => 'e.g. reason for the correction';

  @override
  String get expenseBuyer => 'Bought by (optional)';

  @override
  String get buyerNone => '– not specified –';

  @override
  String get expenseCashHint =>
      'The amount is taken from the till in cash; member balances do not change.';

  @override
  String get reorderHint => 'Drag the icon to reorder';

  @override
  String get letterAll => 'All';

  @override
  String get cashCount => 'Cash count';

  @override
  String get cashCountNow => 'Count cash';

  @override
  String get cashCountHistory => 'History';

  @override
  String get cashCountEmpty => 'No cash count yet';

  @override
  String get cashCountInvalid => 'Please enter a valid amount';

  @override
  String get cashSettle => 'Settle the difference';

  @override
  String get cashSettleHint =>
      'Books the difference. The expected cash then matches the counted amount.';

  @override
  String get cashSettled => 'settled';

  @override
  String get cashAdjustments => 'Cash count adjustments';

  @override
  String get counted => 'Counted';

  @override
  String get expected => 'Expected';

  @override
  String get difference => 'Difference';

  @override
  String get date => 'Date';

  @override
  String lastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String get backupNever => 'No backup yet';

  @override
  String get backupWarning =>
      'The last backup failed. Check the USB stick and free space.';

  @override
  String get restoreBackup => 'Restore a backup';

  @override
  String restoreEmpty(String path) {
    return 'No backups found. Searched in: $path';
  }

  @override
  String get restoreSafetyCopy => 'State before a restore';

  @override
  String get restoreConfirmTitle => 'Restore this state?';

  @override
  String restoreConfirmHint(String time) {
    return 'All current data is replaced by the state from $time. The present state is backed up first. The current admin PIN is kept.';
  }

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreInvalid => 'The file is not a valid Kaffeepott backup';

  @override
  String get restoreNewer => 'The backup was made by a newer app version';

  @override
  String get restoreNoSafety =>
      'Cancelled: the current state could not be backed up';

  @override
  String get restoreFailed => 'Restore failed, your data is unchanged';

  @override
  String get pinProtectBalance => 'Protect balances with the PIN';

  @override
  String get pinProtectBalanceHint =>
      'Deposits and corrections require the admin PIN';

  @override
  String get showRanking => 'Ranking in the statistics';

  @override
  String get showRankingHint => 'Shows the consumption of individual people';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsSubtitle => 'Consumption, revenue and purchases';

  @override
  String get statsDrinks => 'Drinks';

  @override
  String get statsRevenue => 'Drink revenue';

  @override
  String get statsExpenses => 'Purchases';

  @override
  String get statsResult => 'Result';

  @override
  String get statsByDrink => 'Consumption per drink';

  @override
  String get statsMonths => 'Revenue and purchases, last 6 months';

  @override
  String get statsRanking => 'Ranking';

  @override
  String get statsEmpty => 'No bookings in this month';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get csvBuyer => 'Bought by';

  @override
  String get csvAdjustment => 'Adjustment';
}
