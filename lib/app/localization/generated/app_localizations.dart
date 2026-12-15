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
  /// **'Delete'**
  String get tripDeleteAction;

  /// No description provided for @tripDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this trip?'**
  String get tripDeleteTitle;

  /// No description provided for @tripDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the trip and all its people, expenses, and settlements from this phone.'**
  String get tripDeleteBody;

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
  /// **'Trip deleted.'**
  String get tripDeletedMessage;

  /// No description provided for @tripStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get tripStatusArchived;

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
  /// **'Recorded settlements'**
  String get settleHistoryTitle;

  /// No description provided for @settleHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No settlements recorded yet.'**
  String get settleHistoryEmpty;

  /// No description provided for @settleTransferLine.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} · {amount}'**
  String settleTransferLine(String from, String to, String amount);

  /// No description provided for @settleRecordedLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded in app (offline)'**
  String get settleRecordedLabel;

  /// No description provided for @settleSuggestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get settleSuggestionLabel;

  /// No description provided for @settleMarkRecorded.
  ///
  /// In en, this message translates to:
  /// **'Mark recorded'**
  String get settleMarkRecorded;

  /// No description provided for @settleAddCta.
  ///
  /// In en, this message translates to:
  /// **'Record settlement'**
  String get settleAddCta;

  /// No description provided for @settleCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Record settlement'**
  String get settleCreateTitle;

  /// No description provided for @settleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit settlement'**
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
  /// **'Settlement saved.'**
  String get settleSaved;

  /// No description provided for @settleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Settlement not found.'**
  String get settleNotFound;

  /// No description provided for @settleNeedTwoPeople.
  ///
  /// In en, this message translates to:
  /// **'Add at least two people before recording a settlement.'**
  String get settleNeedTwoPeople;

  /// No description provided for @settleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this settlement?'**
  String get settleDeleteTitle;

  /// No description provided for @settleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Balances will update after you delete it.'**
  String get settleDeleteBody;

  /// No description provided for @settleDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Settlement deleted.'**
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
  /// **'You can remove them only if they have no expenses or settlements yet.'**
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
