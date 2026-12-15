// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'TravelSplit';

  @override
  String get tagline => 'Trip-এর খরচ ভাগ করুন। সহজে settle করুন।';

  @override
  String get navTrips => 'Trips';

  @override
  String get navSettings => 'Settings';

  @override
  String get tripsTitle => 'Trips';

  @override
  String get tripsEmptyTitle => 'এখনো কোনো trip নেই';

  @override
  String get tripsEmptyBody =>
      'একটা trip বানান আর shared expenses রাখুন — internet ছাড়াই চলবে।';

  @override
  String get tripsCreateCta => 'নতুন trip';

  @override
  String get tripsArchivedTitle => 'Archived';

  @override
  String get tripsArchivedEmpty => 'এখনো কিছু archive করা হয়নি।';

  @override
  String get tripCreateTitle => 'নতুন trip';

  @override
  String get tripEditTitle => 'Trip edit';

  @override
  String get tripDetailTitle => 'Trip';

  @override
  String get tripNameLabel => 'Trip-এর নাম';

  @override
  String get tripNameRequired => 'একটা নাম লিখুন।';

  @override
  String get tripDestinationLabel => 'জায়গা (optional)';

  @override
  String get tripCurrencyLabel => 'Currency';

  @override
  String get tripStartDateLabel => 'Start date';

  @override
  String get tripEndDateLabel => 'End date';

  @override
  String get tripNotesLabel => 'Note (optional)';

  @override
  String get tripSaved => 'Trip save হয়েছে।';

  @override
  String get tripNotFound => 'এই trip পাওয়া যায়নি।';

  @override
  String get tripArchiveAction => 'Archive';

  @override
  String get tripRestoreAction => 'Restore';

  @override
  String get tripDeleteAction => 'Delete';

  @override
  String get tripDeleteTitle => 'Trip delete করবেন?';

  @override
  String get tripDeleteBody =>
      'এই phone থেকে trip, people, expenses আর settlements সব মুছে যাবে।';

  @override
  String get tripArchivedMessage => 'Trip archive হয়েছে।';

  @override
  String get tripRestoredMessage => 'Trip restore হয়েছে।';

  @override
  String get tripDeletedMessage => 'Trip delete হয়েছে।';

  @override
  String get tripStatusArchived => 'Archived';

  @override
  String get tripOverviewHint => 'আগে people যোগ করুন, তারপর expense add করুন।';

  @override
  String get tripTabOverview => 'Overview';

  @override
  String get tripTabPeople => 'People';

  @override
  String get tripTabExpenses => 'Expenses';

  @override
  String get tripTabSettle => 'Settle';

  @override
  String get overviewTotalExpenses => 'মোট expenses';

  @override
  String overviewCounts(String expenseCount, String peopleCount) {
    return '$expenseCount expenses · $peopleCount people';
  }

  @override
  String get overviewBalanceExplain =>
      'Net = paid − share + sent − received. Plus মানে টাকা পাবে।';

  @override
  String get overviewBalancesTitle => 'Balances';

  @override
  String get balanceSettled => 'Settle হয়ে গেছে';

  @override
  String balanceShouldReceive(String amount) {
    return '$amount পাবে';
  }

  @override
  String balanceOwes(String amount) {
    return '$amount দেবে';
  }

  @override
  String balanceBreakdown(
    String paid,
    String share,
    String sent,
    String received,
  ) {
    return 'Paid $paid · Share $share · Sent $sent · Received $received';
  }

  @override
  String get settleHint =>
      'Suggestion শুধু track-এর জন্য। আসল টাকা app-এর বাইরে দেবেন।';

  @override
  String get settleSuggestionsTitle => 'Suggested payments';

  @override
  String get settleSuggestionsEmpty => 'সবাই settle। দারুণ!';

  @override
  String get settleHistoryTitle => 'Recorded settlements';

  @override
  String get settleHistoryEmpty => 'এখনো কোনো settlement record নেই।';

  @override
  String settleTransferLine(String from, String to, String amount) {
    return '$from → $to · $amount';
  }

  @override
  String get settleRecordedLabel => 'App-এ recorded (offline)';

  @override
  String get settleSuggestionLabel => 'Suggestion';

  @override
  String get settleMarkRecorded => 'Recorded mark';

  @override
  String get settleAddCta => 'Settlement record';

  @override
  String get settleCreateTitle => 'Settlement record';

  @override
  String get settleEditTitle => 'Settlement edit';

  @override
  String get settleFromLabel => 'From (কে দিবে)';

  @override
  String get settleToLabel => 'To (কে পাবে)';

  @override
  String get settleMethodLabel => 'কিভাবে দিয়েছে (optional)';

  @override
  String get settleSaved => 'Settlement save হয়েছে।';

  @override
  String get settleNotFound => 'Settlement পাওয়া যায়নি।';

  @override
  String get settleNeedTwoPeople =>
      'Settlement record করতে অন্তত দুইজন people লাগবে।';

  @override
  String get settleDeleteTitle => 'Settlement delete করবেন?';

  @override
  String get settleDeleteBody => 'Delete করলে balance আপডেট হবে।';

  @override
  String get settleDeletedMessage => 'Settlement delete হয়েছে।';

  @override
  String get participantsTitle => 'People';

  @override
  String get participantsSubtitle => 'যারা এই trip-এ খরচ ভাগ করবে।';

  @override
  String get participantsEmpty =>
      'কেউ add করা হয়নি। App না থাকলেও নাম লিখে রাখতে পারেন।';

  @override
  String get participantAddCta => 'Person add';

  @override
  String get participantAddTitle => 'Person add করুন';

  @override
  String get participantEditTitle => 'Person edit';

  @override
  String get participantNameLabel => 'নাম';

  @override
  String get participantNameRequired => 'একটা নাম লিখুন।';

  @override
  String get participantNoteLabel => 'Note (optional)';

  @override
  String get participantSaved => 'Save হয়েছে।';

  @override
  String get participantDeletedMessage => 'Remove করা হয়েছে।';

  @override
  String get participantDeleteTitle => 'এই person remove করবেন?';

  @override
  String get participantDeleteBody =>
      'Expense বা settlement থাকলে remove করা যাবে না।';

  @override
  String get participantDuplicateTitle => 'এই নাম আগেই আছে';

  @override
  String get participantDuplicateBody =>
      'এই trip-এ অন্য কারো একই নাম আছে। তবু add করবেন?';

  @override
  String get participantsNeededTitle => 'আগে people লাগবে';

  @override
  String get participantsNeededBody =>
      'Expense save করার আগে অন্তত একজন add করুন।';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesEmpty => 'এখনো কোনো expense নেই। Add expense চাপুন।';

  @override
  String get expenseAddCta => 'Add expense';

  @override
  String get expenseCreateTitle => 'নতুন expense';

  @override
  String get expenseEditTitle => 'Expense edit';

  @override
  String get expenseTitleLabel => 'কিসের জন্য?';

  @override
  String get expenseTitleRequired => 'একটা ছোট title লিখুন।';

  @override
  String get expenseAmountLabel => 'Amount';

  @override
  String get expenseAmountRequired => '০-এর বেশি amount লিখুন।';

  @override
  String get expenseAmountInvalid => 'সঠিক amount লিখুন (যেমন: ১২০.৫০)।';

  @override
  String get expenseDateLabel => 'Date';

  @override
  String get expenseCategoryLabel => 'Category';

  @override
  String get expensePayerLabel => 'কে দিয়েছে?';

  @override
  String get expenseNoteLabel => 'Note (optional)';

  @override
  String get expenseSplitMethodLabel => 'কিভাবে split?';

  @override
  String get expenseSplitAmongLabel => 'যাদের মধ্যে split';

  @override
  String get expenseSelectPeople => 'অন্তত একজন select করুন।';

  @override
  String get expenseAllocationPreview => 'প্রত্যেকের share';

  @override
  String expenseAllocationTotal(String amount) {
    return 'মোট: $amount';
  }

  @override
  String expenseAllocationRemaining(String amount) {
    return 'বাকি assign করতে: $amount';
  }

  @override
  String get expenseAllocationBalanced => 'ঠিক আছে — total মিলেছে।';

  @override
  String get expenseSaved => 'Expense save হয়েছে।';

  @override
  String get expenseDeletedMessage => 'Expense delete হয়েছে।';

  @override
  String get expenseDeleteTitle => 'Expense delete করবেন?';

  @override
  String get expenseDeleteBody => 'Delete করলে balance আপডেট হবে।';

  @override
  String get expenseNotFound => 'Expense পাওয়া যায়নি।';

  @override
  String get splitEqual => 'Equal';

  @override
  String get splitExact => 'Exact amount';

  @override
  String get splitPercentage => 'Percentage';

  @override
  String get splitWeighted => 'Share / weight';

  @override
  String get splitExactHint => 'প্রত্যেকের amount লিখুন।';

  @override
  String get splitPercentageHint => 'সব percentage মিলিয়ে ১০০% হতে হবে।';

  @override
  String get splitWeightedHint => 'যেমন: ২ share আর ১ share।';

  @override
  String get splitWeightLabel => 'Share';

  @override
  String get splitPercentLabel => '%';

  @override
  String get category_accommodation => 'Stay';

  @override
  String get category_food_drinks => 'Food & drinks';

  @override
  String get category_transport => 'Transport';

  @override
  String get category_fuel => 'Fuel';

  @override
  String get category_tickets_activities => 'Tickets & fun';

  @override
  String get category_shopping => 'Shopping';

  @override
  String get category_groceries => 'Groceries';

  @override
  String get category_other => 'Other';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'দেখতে কেমন';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Phone-এর মতো';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageBangla => 'বাংলা';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsDefaultCurrency => 'Default currency';

  @override
  String get settingsDefaultCurrencyHint =>
      'নতুন trip বানানোর সময় এটা use হবে।';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'TravelSplit trip expenses এই phone-এ রাখে। Account লাগে না। এই version-এ cloud sync নেই। Share বা export আপনি চাইলেই হবে।';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyBody =>
      'Trip-এর নাম, people, expenses আর settlements এই app-এর private storage-এ থাকে।\n\nএই version-এ account বা TravelSplit server-এ trip data upload হয় না।\n\nSummary share বা CSV export করলে আপনিই app আর recipient বেছে নেন। Private note default-এ share/export-এ যায় না।\n\nএই build Trips screen-এ Google AdMob banner দেখাতে পারে (এখন Google sample test ads)। AdMob network আর advertising ID ব্যবহার করতে পারে — Google-এর policy অনুযায়ী। Billing আর analytics এখনো নেই। Ad load fail হলেও core trip features চলবে।';

  @override
  String get exportSheetTitle => 'Share / export';

  @override
  String get exportSheetBody =>
      'Readable summary share করুন, অথবা CSV export করুন। Note default-এ যায় না।';

  @override
  String get exportShareTextAction => 'Text summary share';

  @override
  String get exportShareTextSubtitle =>
      'Balance আর suggested payment — message app-এর জন্য।';

  @override
  String get exportShareCsvAction => 'CSV export';

  @override
  String get exportShareCsvSubtitle =>
      'Expenses, allocations, balances আর settlements.';

  @override
  String exportShareSubject(String tripName) {
    return 'TravelSplit — $tripName';
  }

  @override
  String get exportTextSummaryHeading => 'Trip summary';

  @override
  String get exportDisclaimer =>
      'TravelSplit থেকে share করা। কে কাকে কত দেবে track করে — টাকা app-এর বাইরে দেবেন।';

  @override
  String exportTimestamp(String timestamp) {
    return 'Export (UTC): $timestamp';
  }

  @override
  String get exportSharedMessage => 'Share sheet খুলেছে।';

  @override
  String get exportCsvSharedMessage => 'CSV share করার জন্য ready।';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'আবার চেষ্টা';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonOptional => 'Optional';
}
