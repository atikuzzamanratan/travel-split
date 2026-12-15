import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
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
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TravelSplit'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Split trip costs. Settle up easily.'**
  String get tagline;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @tripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripsTitle;

  /// No description provided for @tripsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripsEmptyTitle;

  /// No description provided for @tripsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Make a trip and track shared expenses — works offline.'**
  String get tripsEmptyBody;

  /// No description provided for @tripsCreateCta.
  ///
  /// In en, this message translates to:
  /// **'New trip'**
  String get tripsCreateCta;

  /// No description provided for @tripsArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get tripsArchivedTitle;

  /// No description provided for @tripsArchivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing archived yet.'**
  String get tripsArchivedEmpty;

  /// No description provided for @tripCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New trip'**
  String get tripCreateTitle;

  /// No description provided for @tripEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get tripEditTitle;

  /// No description provided for @tripDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get tripDetailTitle;

  /// No description provided for @tripNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip name'**
  String get tripNameLabel;

  /// No description provided for @tripNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get tripNameRequired;

  /// No description provided for @tripDestinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get tripDestinationLabel;

  /// No description provided for @tripCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get tripCurrencyLabel;

  /// No description provided for @tripStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get tripStartDateLabel;

  /// No description provided for @tripEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get tripEndDateLabel;

  /// No description provided for @tripEndDateHint.
  ///
  /// In en, this message translates to:
  /// **'You can extend or shorten this later.'**
  String get tripEndDateHint;

  /// No description provided for @tripCoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip photo'**
  String get tripCoverLabel;

  /// No description provided for @tripCoverHint.
  ///
  /// In en, this message translates to:
  /// **'Optional cover picture for this trip.'**
  String get tripCoverHint;

  /// No description provided for @tripCoverAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get tripCoverAdd;

  /// No description provided for @tripCoverRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get tripCoverRemove;

  /// No description provided for @tripNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get tripNotesLabel;

  /// No description provided for @tripSaved.
  ///
  /// In en, this message translates to:
  /// **'Trip saved.'**
  String get tripSaved;

  /// No description provided for @tripNotFound.
  ///
  /// In en, this message translates to:
  /// **'This trip was not found.'**
  String get tripNotFound;

  /// No description provided for @tripArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get tripArchiveAction;

  /// No description provided for @tripRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get tripRestoreAction;

  /// No description provided for @tripDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get tripDeleteAction;

  /// No description provided for @tripDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this trip permanently?'**
  String get tripDeleteTitle;

  /// No description provided for @tripDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the trip and all people, expenses, deposits, and settlements from this phone. This cannot be undone.'**
  String get tripDeleteBody;

  /// No description provided for @tripDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get tripDeleteConfirm;

  /// No description provided for @tripArchivedMessage.
  ///
  /// In en, this message translates to:
  /// **'Trip archived.'**
  String get tripArchivedMessage;

  /// No description provided for @tripRestoredMessage.
  ///
  /// In en, this message translates to:
  /// **'Trip restored.'**
  String get tripRestoredMessage;

  /// No description provided for @tripDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Trip permanently deleted.'**
  String get tripDeletedMessage;

  /// No description provided for @tripStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get tripStatusArchived;

  /// No description provided for @tripStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tripStatusActive;

  /// No description provided for @tripStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get tripStatusChange;

  /// No description provided for @tripCardPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get tripCardPlaceLabel;

  /// No description provided for @tripCardDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get tripCardDatesLabel;

  /// No description provided for @tripCardTotalDays.
  ///
  /// In en, this message translates to:
  /// **'Total Days: {count}'**
  String tripCardTotalDays(String count);

  /// No description provided for @tripCardDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String tripCardDaysCount(String count);

  /// No description provided for @tripCardCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get tripCardCurrencyLabel;

  /// No description provided for @tripCardMembersLabel.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get tripCardMembersLabel;

  /// No description provided for @tripSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip settings'**
  String get tripSettingsTitle;

  /// No description provided for @tripSettingsEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit trip details'**
  String get tripSettingsEditDetails;

  /// No description provided for @tripSettingsCurrenciesSection.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get tripSettingsCurrenciesSection;

  /// No description provided for @tripSettingsCurrenciesHint.
  ///
  /// In en, this message translates to:
  /// **'Each trip can use its own currencies. Add codes used on this trip only.'**
  String get tripSettingsCurrenciesHint;

  /// No description provided for @fundHolderSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Fund holder'**
  String get fundHolderSectionTitle;

  /// No description provided for @fundHolderSectionHint.
  ///
  /// In en, this message translates to:
  /// **'The person accountable for spending from the common fund. Only one holder at a time.'**
  String get fundHolderSectionHint;

  /// No description provided for @fundHolderCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current holder'**
  String get fundHolderCurrentLabel;

  /// No description provided for @fundHolderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get fundHolderUnassigned;

  /// No description provided for @fundHolderAssignCta.
  ///
  /// In en, this message translates to:
  /// **'Assign holder'**
  String get fundHolderAssignCta;

  /// No description provided for @fundHolderTransferCta.
  ///
  /// In en, this message translates to:
  /// **'Transfer holder'**
  String get fundHolderTransferCta;

  /// No description provided for @fundHolderPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose fund holder'**
  String get fundHolderPickTitle;

  /// No description provided for @fundHolderAssigned.
  ///
  /// In en, this message translates to:
  /// **'Fund holder updated.'**
  String get fundHolderAssigned;

  /// No description provided for @fundHolderHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Holder history'**
  String get fundHolderHistoryTitle;

  /// No description provided for @fundHolderHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No holder history yet.'**
  String get fundHolderHistoryEmpty;

  /// No description provided for @fundHolderHistoryAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get fundHolderHistoryAssigned;

  /// No description provided for @fundHolderHistoryTransferred.
  ///
  /// In en, this message translates to:
  /// **'Transferred from {name}'**
  String fundHolderHistoryTransferred(String name);

  /// No description provided for @fundHolderSameMember.
  ///
  /// In en, this message translates to:
  /// **'That member is already the fund holder.'**
  String get fundHolderSameMember;

  /// No description provided for @tripFundingModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Funding model'**
  String get tripFundingModelLabel;

  /// No description provided for @tripFundingModelHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how this trip pays for shared costs. You cannot change this later.'**
  String get tripFundingModelHint;

  /// No description provided for @tripFundingModelLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Funding model is locked for this trip.'**
  String get tripFundingModelLockedHint;

  /// No description provided for @fundingModelPayAsYouGo.
  ///
  /// In en, this message translates to:
  /// **'Pay as you go'**
  String get fundingModelPayAsYouGo;

  /// No description provided for @fundingModelCommonFund.
  ///
  /// In en, this message translates to:
  /// **'Common fund'**
  String get fundingModelCommonFund;

  /// No description provided for @tripCardFundingLabel.
  ///
  /// In en, this message translates to:
  /// **'Funding'**
  String get tripCardFundingLabel;

  /// No description provided for @fundDepositAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add deposit'**
  String get fundDepositAddCta;

  /// No description provided for @fundDepositCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to fund'**
  String get fundDepositCreateTitle;

  /// No description provided for @fundDepositEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit deposit'**
  String get fundDepositEditTitle;

  /// No description provided for @fundDepositMemberLabel.
  ///
  /// In en, this message translates to:
  /// **'Who deposited?'**
  String get fundDepositMemberLabel;

  /// No description provided for @fundDepositSaved.
  ///
  /// In en, this message translates to:
  /// **'Deposit saved.'**
  String get fundDepositSaved;

  /// No description provided for @fundDepositDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deposit deleted.'**
  String get fundDepositDeleted;

  /// No description provided for @fundDepositDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this deposit?'**
  String get fundDepositDeleteTitle;

  /// No description provided for @fundDepositDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The common fund balance will update.'**
  String get fundDepositDeleteBody;

  /// No description provided for @fundDepositListTitle.
  ///
  /// In en, this message translates to:
  /// **'Fund deposits'**
  String get fundDepositListTitle;

  /// No description provided for @fundDepositEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deposits yet. Add money to the shared pot.'**
  String get fundDepositEmpty;

  /// No description provided for @fundPotRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining fund: {amount}'**
  String fundPotRemaining(String amount);

  /// No description provided for @fundTotalDepositLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Deposit'**
  String get fundTotalDepositLabel;

  /// No description provided for @fundTotalExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get fundTotalExpenseLabel;

  /// No description provided for @fundRemainingFundLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining Fund'**
  String get fundRemainingFundLabel;

  /// No description provided for @fundPotLowWarning.
  ///
  /// In en, this message translates to:
  /// **'This expense is larger than the pot remaining.'**
  String get fundPotLowWarning;

  /// No description provided for @expensePaidFromFund.
  ///
  /// In en, this message translates to:
  /// **'Paid from common fund'**
  String get expensePaidFromFund;

  /// No description provided for @overviewBalanceExplainCommonFund.
  ///
  /// In en, this message translates to:
  /// **'Settlement with others = deposited − still in fund − expense share + sent − received. Money still in the shared fund is not owed between people.'**
  String get overviewBalanceExplainCommonFund;

  /// No description provided for @balanceBreakdownCommonFund.
  ///
  /// In en, this message translates to:
  /// **'Deposited {paid} · Still in fund {credit} · Expense share {share} · Sent {sent} · Received {received}'**
  String balanceBreakdownCommonFund(
    String paid,
    String credit,
    String share,
    String sent,
    String received,
  );

  /// No description provided for @balanceUnusedFundLabel.
  ///
  /// In en, this message translates to:
  /// **'Still in fund'**
  String get balanceUnusedFundLabel;

  /// No description provided for @balanceExpenseShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense share'**
  String get balanceExpenseShareLabel;

  /// No description provided for @balanceSettlementLabel.
  ///
  /// In en, this message translates to:
  /// **'Settlement with others'**
  String get balanceSettlementLabel;

  /// No description provided for @commonFundBalanceExplain.
  ///
  /// In en, this message translates to:
  /// **'Still in fund is your share of money left in the pot. Settlement is only what you owe or should receive from other members.'**
  String get commonFundBalanceExplain;

  /// No description provided for @commonFundBalanceFormula.
  ///
  /// In en, this message translates to:
  /// **'Deposited − still in fund − expense share + sent − received'**
  String get commonFundBalanceFormula;

  /// No description provided for @tripsHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your trips and shared costs, offline.'**
  String get tripsHomeSubtitle;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved input. If you leave now, those changes will be lost.'**
  String get unsavedChangesBody;

  /// No description provided for @unsavedChangesDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get unsavedChangesDiscard;

  /// No description provided for @tripOverviewHint.
  ///
  /// In en, this message translates to:
  /// **'Add people, then add expenses to split.'**
  String get tripOverviewHint;

  /// No description provided for @tripTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tripTabOverview;

  /// No description provided for @tripTabPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get tripTabPeople;

  /// No description provided for @tripTabExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tripTabExpenses;

  /// No description provided for @tripTabSettle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get tripTabSettle;

  /// No description provided for @overviewTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get overviewTotalExpenses;

  /// No description provided for @overviewCounts.
  ///
  /// In en, this message translates to:
  /// **'{expenseCount} expenses · {peopleCount} people'**
  String overviewCounts(String expenseCount, String peopleCount);

  /// No description provided for @overviewBalanceExplain.
  ///
  /// In en, this message translates to:
  /// **'Net = paid − share + sent − received. Positive means they should get money back.'**
  String get overviewBalanceExplain;

  /// No description provided for @overviewBalancesTitle.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get overviewBalancesTitle;

  /// No description provided for @balanceSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get balanceSettled;

  /// No description provided for @balanceShouldReceive.
  ///
  /// In en, this message translates to:
  /// **'Should receive {amount}'**
  String balanceShouldReceive(String amount);

  /// No description provided for @balanceOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String balanceOwes(String amount);

  /// No description provided for @balanceBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} · Share {share} · Sent {sent} · Received {received}'**
  String balanceBreakdown(
    String paid,
    String share,
    String sent,
    String received,
  );

  /// No description provided for @balancePaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get balancePaidLabel;

  /// No description provided for @balanceDepositedLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposited'**
  String get balanceDepositedLabel;

  /// No description provided for @balanceShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get balanceShareLabel;

  /// No description provided for @balanceSentLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get balanceSentLabel;

  /// No description provided for @balanceReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get balanceReceivedLabel;

  /// No description provided for @settleHint.
  ///
  /// In en, this message translates to:
  /// **'Suggestions help you track who pays whom. Real money moves outside the app.'**
  String get settleHint;

  /// No description provided for @settleSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested payments'**
  String get settleSuggestionsTitle;

  /// No description provided for @settleSuggestionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Everyone is settled. Nice!'**
  String get settleSuggestionsEmpty;

  /// No description provided for @settleHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get settleHistoryTitle;

  /// No description provided for @settleHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments logged yet.'**
  String get settleHistoryEmpty;

  /// No description provided for @settleTransferLine.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} · {amount}'**
  String settleTransferLine(String from, String to, String amount);

  /// No description provided for @settleTransferPair.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String settleTransferPair(String from, String to);

  /// No description provided for @settleRecordedLabel.
  ///
  /// In en, this message translates to:
  /// **'Logged in app (offline)'**
  String get settleRecordedLabel;

  /// No description provided for @settleSuggestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get settleSuggestionLabel;

  /// No description provided for @settleMarkRecorded.
  ///
  /// In en, this message translates to:
  /// **'Log payment'**
  String get settleMarkRecorded;

  /// No description provided for @settleAddCta.
  ///
  /// In en, this message translates to:
  /// **'Log payment'**
  String get settleAddCta;

  /// No description provided for @settleCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Log payment'**
  String get settleCreateTitle;

  /// No description provided for @settleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get settleEditTitle;

  /// No description provided for @settleFromLabel.
  ///
  /// In en, this message translates to:
  /// **'From (who pays)'**
  String get settleFromLabel;

  /// No description provided for @settleToLabel.
  ///
  /// In en, this message translates to:
  /// **'To (who receives)'**
  String get settleToLabel;

  /// No description provided for @settleMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'How paid (optional)'**
  String get settleMethodLabel;

  /// No description provided for @settleSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved.'**
  String get settleSaved;

  /// No description provided for @settleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Payment not found.'**
  String get settleNotFound;

  /// No description provided for @settleNeedTwoPeople.
  ///
  /// In en, this message translates to:
  /// **'Add at least two people before logging a payment.'**
  String get settleNeedTwoPeople;

  /// No description provided for @settleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get settleDeleteTitle;

  /// No description provided for @settleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Balances will update after you delete it.'**
  String get settleDeleteBody;

  /// No description provided for @settleDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted.'**
  String get settleDeletedMessage;

  /// No description provided for @participantsTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get participantsTitle;

  /// No description provided for @participantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who is sharing costs on this trip.'**
  String get participantsSubtitle;

  /// No description provided for @participantsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one added yet. Add names even if they don’t use the app.'**
  String get participantsEmpty;

  /// No description provided for @participantAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get participantAddCta;

  /// No description provided for @participantAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get participantAddTitle;

  /// No description provided for @participantEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get participantEditTitle;

  /// No description provided for @participantNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get participantNameLabel;

  /// No description provided for @participantNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get participantNameRequired;

  /// No description provided for @participantNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get participantNoteLabel;

  /// No description provided for @participantSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get participantSaved;

  /// No description provided for @participantDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed.'**
  String get participantDeletedMessage;

  /// No description provided for @participantDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this person?'**
  String get participantDeleteTitle;

  /// No description provided for @participantDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'You can fully remove them only if they have no expenses or settlements. Or mark them as left instead.'**
  String get participantDeleteBody;

  /// No description provided for @participantDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Same name already used'**
  String get participantDuplicateTitle;

  /// No description provided for @participantDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'Someone else on this trip has this name. Add anyway?'**
  String get participantDuplicateBody;

  /// No description provided for @participantsNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Add people first'**
  String get participantsNeededTitle;

  /// No description provided for @participantsNeededBody.
  ///
  /// In en, this message translates to:
  /// **'Add at least one person before saving an expense.'**
  String get participantsNeededBody;

  /// No description provided for @participantLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as left'**
  String get participantLeaveAction;

  /// No description provided for @participantLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Member left the trip?'**
  String get participantLeaveTitle;

  /// No description provided for @participantLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'They only share expenses up to the leave date. The trip continues with everyone else.'**
  String get participantLeaveBody;

  /// No description provided for @participantLeaveDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Left on'**
  String get participantLeaveDateLabel;

  /// No description provided for @participantLeftBadge.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get participantLeftBadge;

  /// No description provided for @participantLeftUntil.
  ///
  /// In en, this message translates to:
  /// **'Shared until {date}'**
  String participantLeftUntil(String date);

  /// No description provided for @participantRejoinAction.
  ///
  /// In en, this message translates to:
  /// **'Rejoin'**
  String get participantRejoinAction;

  /// No description provided for @participantRejoinedMessage.
  ///
  /// In en, this message translates to:
  /// **'Member is active again.'**
  String get participantRejoinedMessage;

  /// No description provided for @participantLeftMessage.
  ///
  /// In en, this message translates to:
  /// **'Member marked as left.'**
  String get participantLeftMessage;

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @expensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet. Tap Add expense to start.'**
  String get expensesEmpty;

  /// No description provided for @expenseAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAddCta;

  /// No description provided for @expenseCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get expenseCreateTitle;

  /// No description provided for @expenseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEditTitle;

  /// No description provided for @expenseTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get expenseTitleLabel;

  /// No description provided for @expenseTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a short title.'**
  String get expenseTitleRequired;

  /// No description provided for @expenseAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseAmountLabel;

  /// No description provided for @expenseAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get expenseAmountRequired;

  /// No description provided for @expenseAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a valid amount (example: 120.50).'**
  String get expenseAmountInvalid;

  /// No description provided for @expenseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDateLabel;

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategoryLabel;

  /// No description provided for @expensePayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Who paid?'**
  String get expensePayerLabel;

  /// No description provided for @expenseListPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String expenseListPaidBy(String name);

  /// No description provided for @expenseNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get expenseNoteLabel;

  /// No description provided for @expenseSplitMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'How to split?'**
  String get expenseSplitMethodLabel;

  /// No description provided for @expenseSplitAmongLabel.
  ///
  /// In en, this message translates to:
  /// **'Split among'**
  String get expenseSplitAmongLabel;

  /// No description provided for @expenseSelectPeople.
  ///
  /// In en, this message translates to:
  /// **'Select at least one person.'**
  String get expenseSelectPeople;

  /// No description provided for @expenseAllocationPreview.
  ///
  /// In en, this message translates to:
  /// **'Each person pays'**
  String get expenseAllocationPreview;

  /// No description provided for @expenseAllocationTotal.
  ///
  /// In en, this message translates to:
  /// **'Total allocated: {amount}'**
  String expenseAllocationTotal(String amount);

  /// No description provided for @expenseAllocationRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left to assign: {amount}'**
  String expenseAllocationRemaining(String amount);

  /// No description provided for @expenseAllocationBalanced.
  ///
  /// In en, this message translates to:
  /// **'Looks good — totals match.'**
  String get expenseAllocationBalanced;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved.'**
  String get expenseSaved;

  /// No description provided for @expenseDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted.'**
  String get expenseDeletedMessage;

  /// No description provided for @expenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseDeleteTitle;

  /// No description provided for @expenseDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Balances will update after you delete it.'**
  String get expenseDeleteBody;

  /// No description provided for @expenseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found.'**
  String get expenseNotFound;

  /// No description provided for @expensePhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos (max 2)'**
  String get expensePhotosLabel;

  /// No description provided for @expensePhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Add receipt or expense photos.'**
  String get expensePhotosHint;

  /// No description provided for @expensePhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get expensePhotoAdd;

  /// No description provided for @expensePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get expensePhotoRemove;

  /// No description provided for @expensePhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 2 photos.'**
  String get expensePhotoLimit;

  /// No description provided for @splitEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal'**
  String get splitEqual;

  /// No description provided for @splitExact.
  ///
  /// In en, this message translates to:
  /// **'Exact amounts'**
  String get splitExact;

  /// No description provided for @splitPercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get splitPercentage;

  /// No description provided for @splitWeighted.
  ///
  /// In en, this message translates to:
  /// **'Shares / weights'**
  String get splitWeighted;

  /// No description provided for @splitExactHint.
  ///
  /// In en, this message translates to:
  /// **'Type each person’s amount.'**
  String get splitExactHint;

  /// No description provided for @splitPercentageHint.
  ///
  /// In en, this message translates to:
  /// **'Percentages must add up to 100%.'**
  String get splitPercentageHint;

  /// No description provided for @splitWeightedHint.
  ///
  /// In en, this message translates to:
  /// **'Example: 2 shares vs 1 share.'**
  String get splitWeightedHint;

  /// No description provided for @splitWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitWeightLabel;

  /// No description provided for @splitPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get splitPercentLabel;

  /// No description provided for @category_accommodation.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get category_accommodation;

  /// No description provided for @category_food_drinks.
  ///
  /// In en, this message translates to:
  /// **'Food & drinks'**
  String get category_food_drinks;

  /// No description provided for @category_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get category_transport;

  /// No description provided for @category_fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get category_fuel;

  /// No description provided for @category_tickets_activities.
  ///
  /// In en, this message translates to:
  /// **'Tickets & fun'**
  String get category_tickets_activities;

  /// No description provided for @category_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get category_shopping;

  /// No description provided for @category_groceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get category_groceries;

  /// No description provided for @category_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get category_other;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageBangla.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get settingsLanguageBangla;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsDefaultCurrency;

  /// No description provided for @settingsDefaultCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Used when you make a new trip.'**
  String get settingsDefaultCurrencyHint;

  /// No description provided for @settingsCurrencyMarkPosition.
  ///
  /// In en, this message translates to:
  /// **'Currency mark position'**
  String get settingsCurrencyMarkPosition;

  /// No description provided for @settingsCurrencyMarkPositionHint.
  ///
  /// In en, this message translates to:
  /// **'Show the symbol or code before or after amounts.'**
  String get settingsCurrencyMarkPositionHint;

  /// No description provided for @settingsCurrencyMarkPrefix.
  ///
  /// In en, this message translates to:
  /// **'Before amount'**
  String get settingsCurrencyMarkPrefix;

  /// No description provided for @settingsCurrencyMarkSuffix.
  ///
  /// In en, this message translates to:
  /// **'After amount'**
  String get settingsCurrencyMarkSuffix;

  /// No description provided for @settingsAddCustomCurrency.
  ///
  /// In en, this message translates to:
  /// **'Add custom currency'**
  String get settingsAddCustomCurrency;

  /// No description provided for @settingsCustomCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom currency'**
  String get settingsCustomCurrencyTitle;

  /// No description provided for @settingsCurrencyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get settingsCurrencyCodeLabel;

  /// No description provided for @settingsCurrencyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Example: CAD, THB, NPR'**
  String get settingsCurrencyCodeHint;

  /// No description provided for @settingsCurrencyCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a currency code.'**
  String get settingsCurrencyCodeRequired;

  /// No description provided for @settingsCurrencySymbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Symbol (optional)'**
  String get settingsCurrencySymbolLabel;

  /// No description provided for @settingsCurrencySymbolHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to show the code instead.'**
  String get settingsCurrencySymbolHint;

  /// No description provided for @settingsCurrencyDecimalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Decimal places'**
  String get settingsCurrencyDecimalsLabel;

  /// No description provided for @settingsCustomCurrencySaved.
  ///
  /// In en, this message translates to:
  /// **'Custom currency saved.'**
  String get settingsCustomCurrencySaved;

  /// No description provided for @settingsCustomCurrenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your currencies'**
  String get settingsCustomCurrenciesTitle;

  /// No description provided for @tripCurrenciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip currencies'**
  String get tripCurrenciesTitle;

  /// No description provided for @tripCurrenciesHint.
  ///
  /// In en, this message translates to:
  /// **'International trips can track each currency separately. No conversion.'**
  String get tripCurrenciesHint;

  /// No description provided for @tripCurrenciesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add currency'**
  String get tripCurrenciesAdd;

  /// No description provided for @tripCurrenciesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Only the default currency is available.'**
  String get tripCurrenciesEmpty;

  /// No description provided for @tripCurrencyInUse.
  ///
  /// In en, this message translates to:
  /// **'This currency has expenses or payments, so it can’t be removed.'**
  String get tripCurrencyInUse;

  /// No description provided for @tripCurrencyAdded.
  ///
  /// In en, this message translates to:
  /// **'Currency added to this trip.'**
  String get tripCurrencyAdded;

  /// No description provided for @tripCurrencyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Currency removed.'**
  String get tripCurrencyRemoved;

  /// No description provided for @tripDefaultCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Default for new entries'**
  String get tripDefaultCurrencyLabel;

  /// No description provided for @expenseKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get expenseKindLabel;

  /// No description provided for @expenseKindStandard.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseKindStandard;

  /// No description provided for @expenseKindAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance / deposit'**
  String get expenseKindAdvance;

  /// No description provided for @expenseKindAdvanceBadge.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get expenseKindAdvanceBadge;

  /// No description provided for @settleCurrencyFilter.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settleCurrencyFilter;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'TravelSplit keeps trip expenses on this phone. No account. No cloud sync in this version. Share or export only when you choose.'**
  String get aboutBody;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Trip names, people, expenses, and settlements stay in this app’s private storage on your phone.\n\nWe do not create accounts or upload your trip data to a TravelSplit server in this version.\n\nIf you share a summary or export CSV, you choose the app and who receives it. Private notes are left out of share/export by default.\n\nThis build may load Google AdMob banner ads (currently Google sample test ads) on the Trips screen. AdMob can use network access and device advertising identifiers as described by Google. Billing and analytics are not included yet. Core trip features still work if ads fail to load.'**
  String get privacyBody;

  /// No description provided for @exportSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Share / export'**
  String get exportSheetTitle;

  /// No description provided for @exportSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Share a readable summary, or export CSV files. Notes are not included by default.'**
  String get exportSheetBody;

  /// No description provided for @exportShareTextAction.
  ///
  /// In en, this message translates to:
  /// **'Share text summary'**
  String get exportShareTextAction;

  /// No description provided for @exportShareTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Balances and suggested payments for messaging apps.'**
  String get exportShareTextSubtitle;

  /// No description provided for @exportShareCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportShareCsvAction;

  /// No description provided for @exportShareCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses, allocations, balances, and settlements.'**
  String get exportShareCsvSubtitle;

  /// No description provided for @exportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'TravelSplit — {tripName}'**
  String exportShareSubject(String tripName);

  /// No description provided for @exportTextSummaryHeading.
  ///
  /// In en, this message translates to:
  /// **'Trip summary'**
  String get exportTextSummaryHeading;

  /// No description provided for @exportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Shared from TravelSplit. This tracks who owes whom — money moves outside the app.'**
  String get exportDisclaimer;

  /// No description provided for @exportTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Exported (UTC): {timestamp}'**
  String exportTimestamp(String timestamp);

  /// No description provided for @exportSharedMessage.
  ///
  /// In en, this message translates to:
  /// **'Share sheet opened.'**
  String get exportSharedMessage;

  /// No description provided for @exportCsvSharedMessage.
  ///
  /// In en, this message translates to:
  /// **'CSV export ready to share.'**
  String get exportCsvSharedMessage;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @listSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get listSortLabel;

  /// No description provided for @listFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get listFilterLabel;

  /// No description provided for @listFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listFilterAll;

  /// No description provided for @listResultCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String listResultCount(String shown, String total);

  /// No description provided for @listSortDateNewest.
  ///
  /// In en, this message translates to:
  /// **'Date (newest)'**
  String get listSortDateNewest;

  /// No description provided for @listSortDateOldest.
  ///
  /// In en, this message translates to:
  /// **'Date (oldest)'**
  String get listSortDateOldest;

  /// No description provided for @listSortAmountHigh.
  ///
  /// In en, this message translates to:
  /// **'Amount (high → low)'**
  String get listSortAmountHigh;

  /// No description provided for @listSortAmountLow.
  ///
  /// In en, this message translates to:
  /// **'Amount (low → high)'**
  String get listSortAmountLow;

  /// No description provided for @listSortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A → Z)'**
  String get listSortNameAsc;

  /// No description provided for @listSortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name (Z → A)'**
  String get listSortNameDesc;

  /// No description provided for @listFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get listFilterActive;

  /// No description provided for @listFilterLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get listFilterLeft;

  /// No description provided for @listFilterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No items match this filter.'**
  String get listFilterNoMatch;

  /// No description provided for @participantDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Member details'**
  String get participantDetailTitle;

  /// No description provided for @participantDetailProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get participantDetailProfile;

  /// No description provided for @participantDetailPaidExpenses.
  ///
  /// In en, this message translates to:
  /// **'Paid by this member'**
  String get participantDetailPaidExpenses;

  /// No description provided for @participantDetailSharedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses shared'**
  String get participantDetailSharedExpenses;

  /// No description provided for @participantDetailSettlements.
  ///
  /// In en, this message translates to:
  /// **'Payments involving this member'**
  String get participantDetailSettlements;

  /// No description provided for @participantDetailNone.
  ///
  /// In en, this message translates to:
  /// **'None yet.'**
  String get participantDetailNone;

  /// No description provided for @participantNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person was not found on the trip.'**
  String get participantNotFound;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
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
