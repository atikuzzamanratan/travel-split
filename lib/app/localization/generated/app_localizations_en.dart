// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TravelSplit';

  @override
  String get tagline => 'Split trip costs. Settle up easily.';

  @override
  String get navTrips => 'Trips';

  @override
  String get navSettings => 'Settings';

  @override
  String get tripsTitle => 'Trips';

  @override
  String get tripsEmptyTitle => 'No trips yet';

  @override
  String get tripsEmptyBody =>
      'Make a trip and track shared expenses — works offline.';

  @override
  String get tripsCreateCta => 'New trip';

  @override
  String get tripsArchivedTitle => 'Archived';

  @override
  String get tripsArchivedEmpty => 'Nothing archived yet.';

  @override
  String get tripCreateTitle => 'New trip';

  @override
  String get tripEditTitle => 'Edit trip';

  @override
  String get tripDetailTitle => 'Trip';

  @override
  String get tripNameLabel => 'Trip name';

  @override
  String get tripNameRequired => 'Please enter a name.';

  @override
  String get tripDestinationLabel => 'Place (optional)';

  @override
  String get tripCurrencyLabel => 'Currency';

  @override
  String get tripStartDateLabel => 'Start date';

  @override
  String get tripEndDateLabel => 'End date';

  @override
  String get tripNotesLabel => 'Notes (optional)';

  @override
  String get tripSaved => 'Trip saved.';

  @override
  String get tripNotFound => 'This trip was not found.';

  @override
  String get tripArchiveAction => 'Archive';

  @override
  String get tripRestoreAction => 'Restore';

  @override
  String get tripDeleteAction => 'Delete';

  @override
  String get tripDeleteTitle => 'Delete this trip?';

  @override
  String get tripDeleteBody =>
      'This removes the trip and all its people, expenses, and settlements from this phone.';

  @override
  String get tripArchivedMessage => 'Trip archived.';

  @override
  String get tripRestoredMessage => 'Trip restored.';

  @override
  String get tripDeletedMessage => 'Trip deleted.';

  @override
  String get tripStatusArchived => 'Archived';

  @override
  String get tripOverviewHint => 'Add people, then add expenses to split.';

  @override
  String get tripTabOverview => 'Overview';

  @override
  String get tripTabPeople => 'People';

  @override
  String get tripTabExpenses => 'Expenses';

  @override
  String get tripTabSettle => 'Settle';

  @override
  String get overviewTotalExpenses => 'Total expenses';

  @override
  String overviewCounts(String expenseCount, String peopleCount) {
    return '$expenseCount expenses · $peopleCount people';
  }

  @override
  String get overviewBalanceExplain =>
      'Net = paid − share + sent − received. Positive means they should get money back.';

  @override
  String get overviewBalancesTitle => 'Balances';

  @override
  String get balanceSettled => 'Settled up';

  @override
  String balanceShouldReceive(String amount) {
    return 'Should receive $amount';
  }

  @override
  String balanceOwes(String amount) {
    return 'Owes $amount';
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
      'Suggestions help you track who pays whom. Real money moves outside the app.';

  @override
  String get settleSuggestionsTitle => 'Suggested payments';

  @override
  String get settleSuggestionsEmpty => 'Everyone is settled. Nice!';

  @override
  String get settleHistoryTitle => 'Recorded settlements';

  @override
  String get settleHistoryEmpty => 'No settlements recorded yet.';

  @override
  String settleTransferLine(String from, String to, String amount) {
    return '$from → $to · $amount';
  }

  @override
  String get settleRecordedLabel => 'Recorded in app (offline)';

  @override
  String get settleSuggestionLabel => 'Suggestion';

  @override
  String get settleMarkRecorded => 'Mark recorded';

  @override
  String get settleAddCta => 'Record settlement';

  @override
  String get settleCreateTitle => 'Record settlement';

  @override
  String get settleEditTitle => 'Edit settlement';

  @override
  String get settleFromLabel => 'From (who pays)';

  @override
  String get settleToLabel => 'To (who receives)';

  @override
  String get settleMethodLabel => 'How paid (optional)';

  @override
  String get settleSaved => 'Settlement saved.';

  @override
  String get settleNotFound => 'Settlement not found.';

  @override
  String get settleNeedTwoPeople =>
      'Add at least two people before recording a settlement.';

  @override
  String get settleDeleteTitle => 'Delete this settlement?';

  @override
  String get settleDeleteBody => 'Balances will update after you delete it.';

  @override
  String get settleDeletedMessage => 'Settlement deleted.';

  @override
  String get participantsTitle => 'People';

  @override
  String get participantsSubtitle => 'Who is sharing costs on this trip.';

  @override
  String get participantsEmpty =>
      'No one added yet. Add names even if they don’t use the app.';

  @override
  String get participantAddCta => 'Add person';

  @override
  String get participantAddTitle => 'Add person';

  @override
  String get participantEditTitle => 'Edit person';

  @override
  String get participantNameLabel => 'Name';

  @override
  String get participantNameRequired => 'Please enter a name.';

  @override
  String get participantNoteLabel => 'Note (optional)';

  @override
  String get participantSaved => 'Saved.';

  @override
  String get participantDeletedMessage => 'Removed.';

  @override
  String get participantDeleteTitle => 'Remove this person?';

  @override
  String get participantDeleteBody =>
      'You can remove them only if they have no expenses or settlements yet.';

  @override
  String get participantDuplicateTitle => 'Same name already used';

  @override
  String get participantDuplicateBody =>
      'Someone else on this trip has this name. Add anyway?';

  @override
  String get participantsNeededTitle => 'Add people first';

  @override
  String get participantsNeededBody =>
      'Add at least one person before saving an expense.';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesEmpty => 'No expenses yet. Tap Add expense to start.';

  @override
  String get expenseAddCta => 'Add expense';

  @override
  String get expenseCreateTitle => 'New expense';

  @override
  String get expenseEditTitle => 'Edit expense';

  @override
  String get expenseTitleLabel => 'What for?';

  @override
  String get expenseTitleRequired => 'Please enter a short title.';

  @override
  String get expenseAmountLabel => 'Amount';

  @override
  String get expenseAmountRequired => 'Enter an amount greater than 0.';

  @override
  String get expenseAmountInvalid => 'Use a valid amount (example: 120.50).';

  @override
  String get expenseDateLabel => 'Date';

  @override
  String get expenseCategoryLabel => 'Category';

  @override
  String get expensePayerLabel => 'Who paid?';

  @override
  String get expenseNoteLabel => 'Note (optional)';

  @override
  String get expenseSplitMethodLabel => 'How to split?';

  @override
  String get expenseSplitAmongLabel => 'Split among';

  @override
  String get expenseSelectPeople => 'Select at least one person.';

  @override
  String get expenseAllocationPreview => 'Each person pays';

  @override
  String expenseAllocationTotal(String amount) {
    return 'Total allocated: $amount';
  }

  @override
  String expenseAllocationRemaining(String amount) {
    return 'Left to assign: $amount';
  }

  @override
  String get expenseAllocationBalanced => 'Looks good — totals match.';

  @override
  String get expenseSaved => 'Expense saved.';

  @override
  String get expenseDeletedMessage => 'Expense deleted.';

  @override
  String get expenseDeleteTitle => 'Delete this expense?';

  @override
  String get expenseDeleteBody => 'Balances will update after you delete it.';

  @override
  String get expenseNotFound => 'Expense not found.';

  @override
  String get splitEqual => 'Equal';

  @override
  String get splitExact => 'Exact amounts';

  @override
  String get splitPercentage => 'Percentage';

  @override
  String get splitWeighted => 'Shares / weights';

  @override
  String get splitExactHint => 'Type each person’s amount.';

  @override
  String get splitPercentageHint => 'Percentages must add up to 100%.';

  @override
  String get splitWeightedHint => 'Example: 2 shares vs 1 share.';

  @override
  String get splitWeightLabel => 'Shares';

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
  String get settingsAppearance => 'Look';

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
  String get settingsLanguageSystem => 'Same as phone';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageBangla => 'Bangla';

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
  String get settingsDefaultCurrencyHint => 'Used when you make a new trip.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'TravelSplit keeps trip expenses on this phone. No account. No cloud sync in this version. Share or export only when you choose.';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyBody =>
      'Trip names, people, expenses, and settlements stay in this app’s private storage on your phone.\n\nWe do not create accounts or upload your trip data to a TravelSplit server in this version.\n\nIf you share a summary or export CSV, you choose the app and who receives it. Private notes are left out of share/export by default.\n\nThis build may load Google AdMob banner ads (currently Google sample test ads) on the Trips screen. AdMob can use network access and device advertising identifiers as described by Google. Billing and analytics are not included yet. Core trip features still work if ads fail to load.';

  @override
  String get exportSheetTitle => 'Share / export';

  @override
  String get exportSheetBody =>
      'Share a readable summary, or export CSV files. Notes are not included by default.';

  @override
  String get exportShareTextAction => 'Share text summary';

  @override
  String get exportShareTextSubtitle =>
      'Balances and suggested payments for messaging apps.';

  @override
  String get exportShareCsvAction => 'Export CSV';

  @override
  String get exportShareCsvSubtitle =>
      'Expenses, allocations, balances, and settlements.';

  @override
  String exportShareSubject(String tripName) {
    return 'TravelSplit — $tripName';
  }

  @override
  String get exportTextSummaryHeading => 'Trip summary';

  @override
  String get exportDisclaimer =>
      'Shared from TravelSplit. This tracks who owes whom — money moves outside the app.';

  @override
  String exportTimestamp(String timestamp) {
    return 'Exported (UTC): $timestamp';
  }

  @override
  String get exportSharedMessage => 'Share sheet opened.';

  @override
  String get exportCsvSharedMessage => 'CSV export ready to share.';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonOptional => 'Optional';
}
