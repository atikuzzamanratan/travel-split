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
  String get tripEndDateHint => 'You can extend or shorten this later.';

  @override
  String get tripCoverLabel => 'Trip photo';

  @override
  String get tripCoverHint => 'Optional cover picture for this trip.';

  @override
  String get tripCoverAdd => 'Add photo';

  @override
  String get tripCoverRemove => 'Remove photo';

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
  String get tripDeleteAction => 'Delete permanently';

  @override
  String get tripDeleteTitle => 'Delete this trip permanently?';

  @override
  String get tripDeleteBody =>
      'This permanently removes the trip and all people, expenses, deposits, and settlements from this phone. This cannot be undone.';

  @override
  String get tripDeleteConfirm => 'Delete permanently';

  @override
  String get tripArchivedMessage => 'Trip archived.';

  @override
  String get tripRestoredMessage => 'Trip restored.';

  @override
  String get tripDeletedMessage => 'Trip permanently deleted.';

  @override
  String get tripStatusArchived => 'Archived';

  @override
  String get tripStatusActive => 'Active';

  @override
  String get tripStatusChange => 'Change status';

  @override
  String get tripCardPlaceLabel => 'Place';

  @override
  String get tripCardDatesLabel => 'Dates';

  @override
  String tripCardTotalDays(String count) {
    return 'Total Days: $count';
  }

  @override
  String tripCardDaysCount(String count) {
    return '$count days';
  }

  @override
  String get tripCardCurrencyLabel => 'Currency';

  @override
  String get tripCardMembersLabel => 'Members';

  @override
  String get tripSettingsTitle => 'Trip settings';

  @override
  String get tripSettingsEditDetails => 'Edit trip details';

  @override
  String get tripSettingsCurrenciesSection => 'Currencies';

  @override
  String get tripSettingsCurrenciesHint =>
      'Each trip can use its own currencies. Add codes used on this trip only.';

  @override
  String get fundHolderSectionTitle => 'Fund holder';

  @override
  String get fundHolderSectionHint =>
      'The person accountable for spending from the common fund. Only one holder at a time.';

  @override
  String get fundHolderCurrentLabel => 'Current holder';

  @override
  String get fundHolderUnassigned => 'Not assigned yet';

  @override
  String get fundHolderAssignCta => 'Assign holder';

  @override
  String get fundHolderTransferCta => 'Transfer holder';

  @override
  String get fundHolderPickTitle => 'Choose fund holder';

  @override
  String get fundHolderAssigned => 'Fund holder updated.';

  @override
  String get fundHolderHistoryTitle => 'Holder history';

  @override
  String get fundHolderHistoryEmpty => 'No holder history yet.';

  @override
  String get fundHolderHistoryAssigned => 'Assigned';

  @override
  String fundHolderHistoryTransferred(String name) {
    return 'Transferred from $name';
  }

  @override
  String get fundHolderSameMember => 'That member is already the fund holder.';

  @override
  String get tripFundingModelLabel => 'Funding model';

  @override
  String get tripFundingModelHint =>
      'Choose how this trip pays for shared costs. You cannot change this later.';

  @override
  String get tripFundingModelLockedHint =>
      'Funding model is locked for this trip.';

  @override
  String get fundingModelPayAsYouGo => 'Pay as you go';

  @override
  String get fundingModelCommonFund => 'Common fund';

  @override
  String get tripCardFundingLabel => 'Funding';

  @override
  String get fundDepositAddCta => 'Add deposit';

  @override
  String get fundDepositCreateTitle => 'Add to fund';

  @override
  String get fundDepositEditTitle => 'Edit deposit';

  @override
  String get fundDepositMemberLabel => 'Who deposited?';

  @override
  String get fundDepositSaved => 'Deposit saved.';

  @override
  String get fundDepositDeleted => 'Deposit deleted.';

  @override
  String get fundDepositDeleteTitle => 'Delete this deposit?';

  @override
  String get fundDepositDeleteBody => 'The common fund balance will update.';

  @override
  String get fundDepositListTitle => 'Fund deposits';

  @override
  String get fundDepositEmpty =>
      'No deposits yet. Add money to the shared pot.';

  @override
  String fundPotRemaining(String amount) {
    return 'Remaining fund: $amount';
  }

  @override
  String get fundTotalDepositLabel => 'Total Deposit';

  @override
  String get fundTotalExpenseLabel => 'Total Expense';

  @override
  String get fundRemainingFundLabel => 'Remaining Fund';

  @override
  String get fundPotLowWarning =>
      'This expense is larger than the pot remaining.';

  @override
  String get expensePaidFromFund => 'Paid from common fund';

  @override
  String get overviewBalanceExplainCommonFund =>
      'Settlement with others = deposited − still in fund − expense share + sent − received. Money still in the shared fund is not owed between people.';

  @override
  String balanceBreakdownCommonFund(
    String paid,
    String credit,
    String share,
    String sent,
    String received,
  ) {
    return 'Deposited $paid · Still in fund $credit · Expense share $share · Sent $sent · Received $received';
  }

  @override
  String get balanceUnusedFundLabel => 'Still in fund';

  @override
  String get balanceExpenseShareLabel => 'Expense share';

  @override
  String get balanceSettlementLabel => 'Settlement with others';

  @override
  String get commonFundBalanceExplain =>
      'Still in fund is your share of money left in the pot. Settlement is only what you owe or should receive from other members.';

  @override
  String get commonFundBalanceFormula =>
      'Deposited − still in fund − expense share + sent − received';

  @override
  String get tripsHomeSubtitle => 'Your trips and shared costs, offline.';

  @override
  String get unsavedChangesTitle => 'Discard changes?';

  @override
  String get unsavedChangesBody =>
      'You have unsaved input. If you leave now, those changes will be lost.';

  @override
  String get unsavedChangesDiscard => 'Discard';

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
  String get balancePaidLabel => 'Paid';

  @override
  String get balanceDepositedLabel => 'Deposited';

  @override
  String get balanceShareLabel => 'Share';

  @override
  String get balanceSentLabel => 'Sent';

  @override
  String get balanceReceivedLabel => 'Received';

  @override
  String get settleHint =>
      'Suggestions help you track who pays whom. Real money moves outside the app.';

  @override
  String get settleSuggestionsTitle => 'Suggested payments';

  @override
  String get settleSuggestionsEmpty => 'Everyone is settled. Nice!';

  @override
  String get settleHistoryTitle => 'Payment history';

  @override
  String get settleHistoryEmpty => 'No payments logged yet.';

  @override
  String settleTransferLine(String from, String to, String amount) {
    return '$from → $to · $amount';
  }

  @override
  String settleTransferPair(String from, String to) {
    return '$from → $to';
  }

  @override
  String get settleRecordedLabel => 'Logged in app (offline)';

  @override
  String get settleSuggestionLabel => 'Suggested';

  @override
  String get settleMarkRecorded => 'Log payment';

  @override
  String get settleAddCta => 'Log payment';

  @override
  String get settleCreateTitle => 'Log payment';

  @override
  String get settleEditTitle => 'Edit payment';

  @override
  String get settleFromLabel => 'From (who pays)';

  @override
  String get settleToLabel => 'To (who receives)';

  @override
  String get settleMethodLabel => 'How paid (optional)';

  @override
  String get settleSaved => 'Payment saved.';

  @override
  String get settleNotFound => 'Payment not found.';

  @override
  String get settleNeedTwoPeople =>
      'Add at least two people before logging a payment.';

  @override
  String get settleDeleteTitle => 'Delete this payment?';

  @override
  String get settleDeleteBody => 'Balances will update after you delete it.';

  @override
  String get settleDeletedMessage => 'Payment deleted.';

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
      'You can fully remove them only if they have no expenses or settlements. Or mark them as left instead.';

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
  String get participantLeaveAction => 'Mark as left';

  @override
  String get participantLeaveTitle => 'Member left the trip?';

  @override
  String get participantLeaveBody =>
      'They only share expenses up to the leave date. The trip continues with everyone else.';

  @override
  String get participantLeaveDateLabel => 'Left on';

  @override
  String get participantLeftBadge => 'Left';

  @override
  String participantLeftUntil(String date) {
    return 'Shared until $date';
  }

  @override
  String get participantRejoinAction => 'Rejoin';

  @override
  String get participantRejoinedMessage => 'Member is active again.';

  @override
  String get participantLeftMessage => 'Member marked as left.';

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
  String expenseListPaidBy(String name) {
    return 'Paid by $name';
  }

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
  String get expensePhotosLabel => 'Photos (max 2)';

  @override
  String get expensePhotosHint => 'Add receipt or expense photos.';

  @override
  String get expensePhotoAdd => 'Add photo';

  @override
  String get expensePhotoRemove => 'Remove';

  @override
  String get expensePhotoLimit => 'You can add up to 2 photos.';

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
  String get settingsCurrencyMarkPosition => 'Currency mark position';

  @override
  String get settingsCurrencyMarkPositionHint =>
      'Show the symbol or code before or after amounts.';

  @override
  String get settingsCurrencyMarkPrefix => 'Before amount';

  @override
  String get settingsCurrencyMarkSuffix => 'After amount';

  @override
  String get settingsAddCustomCurrency => 'Add custom currency';

  @override
  String get settingsCustomCurrencyTitle => 'Custom currency';

  @override
  String get settingsCurrencyCodeLabel => 'Currency code';

  @override
  String get settingsCurrencyCodeHint => 'Example: CAD, THB, NPR';

  @override
  String get settingsCurrencyCodeRequired => 'Enter a currency code.';

  @override
  String get settingsCurrencySymbolLabel => 'Symbol (optional)';

  @override
  String get settingsCurrencySymbolHint =>
      'Leave blank to show the code instead.';

  @override
  String get settingsCurrencyDecimalsLabel => 'Decimal places';

  @override
  String get settingsCustomCurrencySaved => 'Custom currency saved.';

  @override
  String get settingsCustomCurrenciesTitle => 'Your currencies';

  @override
  String get tripCurrenciesTitle => 'Trip currencies';

  @override
  String get tripCurrenciesHint =>
      'International trips can track each currency separately. No conversion.';

  @override
  String get tripCurrenciesAdd => 'Add currency';

  @override
  String get tripCurrenciesEmpty => 'Only the default currency is available.';

  @override
  String get tripCurrencyInUse =>
      'This currency has expenses or payments, so it can’t be removed.';

  @override
  String get tripCurrencyAdded => 'Currency added to this trip.';

  @override
  String get tripCurrencyRemoved => 'Currency removed.';

  @override
  String get tripDefaultCurrencyLabel => 'Default for new entries';

  @override
  String get expenseKindLabel => 'Type';

  @override
  String get expenseKindStandard => 'Expense';

  @override
  String get expenseKindAdvance => 'Advance / deposit';

  @override
  String get expenseKindAdvanceBadge => 'Advance';

  @override
  String get settleCurrencyFilter => 'Currency';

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

  @override
  String get commonShare => 'Share';

  @override
  String get listSortLabel => 'Sort';

  @override
  String get listFilterLabel => 'Filter';

  @override
  String get listFilterAll => 'All';

  @override
  String listResultCount(String shown, String total) {
    return 'Showing $shown of $total';
  }

  @override
  String get listSortDateNewest => 'Date (newest)';

  @override
  String get listSortDateOldest => 'Date (oldest)';

  @override
  String get listSortAmountHigh => 'Amount (high → low)';

  @override
  String get listSortAmountLow => 'Amount (low → high)';

  @override
  String get listSortNameAsc => 'Name (A → Z)';

  @override
  String get listSortNameDesc => 'Name (Z → A)';

  @override
  String get listFilterActive => 'Active';

  @override
  String get listFilterLeft => 'Left';

  @override
  String get listFilterNoMatch => 'No items match this filter.';

  @override
  String get participantDetailTitle => 'Member details';

  @override
  String get participantDetailProfile => 'Profile';

  @override
  String get participantDetailPaidExpenses => 'Paid by this member';

  @override
  String get participantDetailSharedExpenses => 'Expenses shared';

  @override
  String get participantDetailSettlements => 'Payments involving this member';

  @override
  String get participantDetailNone => 'None yet.';

  @override
  String get participantNotFound => 'This person was not found on the trip.';
}
