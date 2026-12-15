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
  String get tagline => 'ভ্রমণের খরচ ভাগ করুন। সহজে মিটিয়ে নিন।';

  @override
  String get navTrips => 'ভ্রমণ';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get tripsTitle => 'ভ্রমণ';

  @override
  String get tripsEmptyTitle => 'এখনো কোনো ভ্রমণ নেই';

  @override
  String get tripsEmptyBody =>
      'একটা ভ্রমণ তৈরি করুন আর সবার খরচ রাখুন — ইন্টারনেট ছাড়াই চলবে।';

  @override
  String get tripsCreateCta => 'নতুন ভ্রমণ';

  @override
  String get tripsArchivedTitle => 'আর্কাইভ';

  @override
  String get tripsArchivedEmpty => 'এখনো কিছু আর্কাইভ করা হয়নি।';

  @override
  String get tripCreateTitle => 'নতুন ভ্রমণ';

  @override
  String get tripEditTitle => 'ভ্রমণ সম্পাদনা';

  @override
  String get tripDetailTitle => 'ভ্রমণ';

  @override
  String get tripNameLabel => 'ভ্রমণের নাম';

  @override
  String get tripNameRequired => 'একটা নাম লিখুন।';

  @override
  String get tripDestinationLabel => 'জায়গা (ঐচ্ছিক)';

  @override
  String get tripCurrencyLabel => 'মুদ্রা';

  @override
  String get tripStartDateLabel => 'শুরুর তারিখ';

  @override
  String get tripEndDateLabel => 'শেষ তারিখ';

  @override
  String get tripEndDateHint => 'প্রয়োজনে পরে বাড়াতে বা কমাতে পারবেন।';

  @override
  String get tripCoverLabel => 'ভ্রমণের ছবি';

  @override
  String get tripCoverHint => 'এই ভ্রমণের জন্য ঐচ্ছিক কভার ছবি।';

  @override
  String get tripCoverAdd => 'ছবি যোগ';

  @override
  String get tripCoverRemove => 'ছবি সরান';

  @override
  String get tripNotesLabel => 'নোট (ঐচ্ছিক)';

  @override
  String get tripSaved => 'ভ্রমণ সংরক্ষিত হয়েছে।';

  @override
  String get tripNotFound => 'এই ভ্রমণ পাওয়া যায়নি।';

  @override
  String get tripArchiveAction => 'আর্কাইভ';

  @override
  String get tripRestoreAction => 'ফেরত আনুন';

  @override
  String get tripDeleteAction => 'স্থায়ীভাবে মুছুন';

  @override
  String get tripDeleteTitle => 'এই ভ্রমণ স্থায়ীভাবে মুছবেন?';

  @override
  String get tripDeleteBody =>
      'এই ফোন থেকে ভ্রমণ, সদস্য, খরচ, জমা আর মিটমাট সব স্থায়ীভাবে মুছে যাবে। আর ফেরানো যাবে না।';

  @override
  String get tripDeleteConfirm => 'স্থায়ীভাবে মুছুন';

  @override
  String get tripArchivedMessage => 'ভ্রমণ আর্কাইভ হয়েছে।';

  @override
  String get tripRestoredMessage => 'ভ্রমণ ফেরত এসেছে।';

  @override
  String get tripDeletedMessage => 'ভ্রমণ স্থায়ীভাবে মুছে গেছে।';

  @override
  String get tripStatusArchived => 'আর্কাইভ';

  @override
  String get tripStatusActive => 'সক্রিয়';

  @override
  String get tripStatusChange => 'স্ট্যাটাস বদলান';

  @override
  String get tripCardPlaceLabel => 'স্থান';

  @override
  String get tripCardDatesLabel => 'তারিখ';

  @override
  String tripCardTotalDays(String count) {
    return 'মোট দিন: $count';
  }

  @override
  String tripCardDaysCount(String count) {
    return '$count দিন';
  }

  @override
  String get tripCardCurrencyLabel => 'মুদ্রা';

  @override
  String get tripCardMembersLabel => 'সদস্য';

  @override
  String get tripSettingsTitle => 'ভ্রমণ সেটিংস';

  @override
  String get tripSettingsEditDetails => 'ভ্রমণের বিবরণ সম্পাদনা';

  @override
  String get tripSettingsCurrenciesSection => 'মুদ্রা';

  @override
  String get tripSettingsCurrenciesHint =>
      'প্রতিটি ভ্রমণে আলাদা মুদ্রা থাকতে পারে। শুধু এই ভ্রমণে ব্যবহৃত কোড যোগ করুন।';

  @override
  String get fundHolderSectionTitle => 'তহবিল ধারক';

  @override
  String get fundHolderSectionHint =>
      'সাধারণ তহবিল থেকে খরচের দায়িত্ব যাঁর। একসময় একজনই ধারক থাকবেন।';

  @override
  String get fundHolderCurrentLabel => 'বর্তমান ধারক';

  @override
  String get fundHolderUnassigned => 'এখনো নির্ধারিত নয়';

  @override
  String get fundHolderAssignCta => 'ধারক নির্ধারণ';

  @override
  String get fundHolderTransferCta => 'ধারক হস্তান্তর';

  @override
  String get fundHolderPickTitle => 'তহবিল ধারক বেছে নিন';

  @override
  String get fundHolderAssigned => 'তহবিল ধারক আপডেট হয়েছে।';

  @override
  String get fundHolderHistoryTitle => 'ধারকের ইতিহাস';

  @override
  String get fundHolderHistoryEmpty => 'এখনো কোনো ধারক ইতিহাস নেই।';

  @override
  String get fundHolderHistoryAssigned => 'নির্ধারিত';

  @override
  String fundHolderHistoryTransferred(String name) {
    return '$name থেকে হস্তান্তর';
  }

  @override
  String get fundHolderSameMember => 'এই সদস্য ইতিমধ্যে তহবিল ধারক।';

  @override
  String get tripFundingModelLabel => 'অর্থায়নের ধরন';

  @override
  String get tripFundingModelHint =>
      'ভাগাভাগি খরচ কীভাবে মেটানো হবে বেছে নিন। পরে আর বদলানো যাবে না।';

  @override
  String get tripFundingModelLockedHint =>
      'এই ভ্রমণের অর্থায়নের ধরন লক করা আছে।';

  @override
  String get fundingModelPayAsYouGo => 'খরচ অনুযায়ী পরিশোধ';

  @override
  String get fundingModelCommonFund => 'সাধারণ তহবিল';

  @override
  String get tripCardFundingLabel => 'অর্থায়ন';

  @override
  String get fundDepositAddCta => 'জমা যোগ';

  @override
  String get fundDepositCreateTitle => 'তহবিলে জমা';

  @override
  String get fundDepositEditTitle => 'জমা সম্পাদনা';

  @override
  String get fundDepositMemberLabel => 'কে জমা দিয়েছে?';

  @override
  String get fundDepositSaved => 'জমা সংরক্ষিত হয়েছে।';

  @override
  String get fundDepositDeleted => 'জমা মুছে গেছে।';

  @override
  String get fundDepositDeleteTitle => 'এই জমা মুছবেন?';

  @override
  String get fundDepositDeleteBody => 'সাধারণ তহবিলের ব্যালেন্স আপডেট হবে।';

  @override
  String get fundDepositListTitle => 'তহবিল জমা';

  @override
  String get fundDepositEmpty => 'এখনো কোনো জমা নেই। তহবিলে টাকা যোগ করুন।';

  @override
  String fundPotRemaining(String amount) {
    return 'অবশিষ্ট তহবিল: $amount';
  }

  @override
  String get fundTotalDepositLabel => 'মোট জমা';

  @override
  String get fundTotalExpenseLabel => 'মোট খরচ';

  @override
  String get fundRemainingFundLabel => 'অবশিষ্ট তহবিল';

  @override
  String get fundPotLowWarning => 'এই খরচ তহবিলের বাকি টাকার চেয়ে বেশি।';

  @override
  String get expensePaidFromFund => 'সাধারণ তহবিল থেকে';

  @override
  String get overviewBalanceExplainCommonFund =>
      'অন্যদের সঙ্গে মিটমাট = জমা − তহবিলে বাকি − খরচের অংশ + পাঠিয়েছে − পেয়েছে। তহবিলে থাকা টাকা সদস্যদের মধ্যে দেনা নয়।';

  @override
  String balanceBreakdownCommonFund(
    String paid,
    String credit,
    String share,
    String sent,
    String received,
  ) {
    return 'জমা $paid · তহবিলে বাকি $credit · খরচের অংশ $share · পাঠিয়েছে $sent · পেয়েছে $received';
  }

  @override
  String get balanceUnusedFundLabel => 'তহবিলে বাকি';

  @override
  String get balanceExpenseShareLabel => 'খরচের অংশ';

  @override
  String get balanceSettlementLabel => 'অন্যদের সঙ্গে মিটমাট';

  @override
  String get commonFundBalanceExplain =>
      'তহবিলে বাকি = পটে থাকা টাকায় আপনার অংশ। মিটমাট শুধু অন্য সদস্যদের কাছে দেনা/পাওনা।';

  @override
  String get commonFundBalanceFormula =>
      'জমা − তহবিলে বাকি − খরচের অংশ + পাঠিয়েছে − পেয়েছে';

  @override
  String get tripsHomeSubtitle => 'আপনার ভ্রমণ ও ভাগাভাগি খরচ — অফলাইনে।';

  @override
  String get unsavedChangesTitle => 'পরিবর্তন বাতিল করবেন?';

  @override
  String get unsavedChangesBody =>
      'অসংরক্ষিত তথ্য আছে। চলে গেলে সেগুলো হারিয়ে যাবে।';

  @override
  String get unsavedChangesDiscard => 'বাতিল করুন';

  @override
  String get tripOverviewHint => 'আগে সদস্য যোগ করুন, তারপর খরচ যোগ করুন।';

  @override
  String get tripTabOverview => 'সারাংশ';

  @override
  String get tripTabPeople => 'সদস্য';

  @override
  String get tripTabExpenses => 'খরচ';

  @override
  String get tripTabSettle => 'মিটমাট';

  @override
  String get overviewTotalExpenses => 'মোট খরচ';

  @override
  String overviewCounts(String expenseCount, String peopleCount) {
    return '$expenseCountটি খরচ · $peopleCount জন সদস্য';
  }

  @override
  String get overviewBalanceExplain =>
      'নেট = দিয়েছে − অংশ + পাঠিয়েছে − পেয়েছে। ধনাত্মক মানে টাকা পাবে।';

  @override
  String get overviewBalancesTitle => 'ব্যালেন্স';

  @override
  String get balanceSettled => 'মিটে গেছে';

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
    return 'দিয়েছে $paid · অংশ $share · পাঠিয়েছে $sent · পেয়েছে $received';
  }

  @override
  String get balancePaidLabel => 'দিয়েছে';

  @override
  String get balanceDepositedLabel => 'জমা';

  @override
  String get balanceShareLabel => 'অংশ';

  @override
  String get balanceSentLabel => 'পাঠিয়েছে';

  @override
  String get balanceReceivedLabel => 'পেয়েছে';

  @override
  String get settleHint =>
      'পরামর্শ শুধু হিসাব রাখার জন্য। আসল টাকা অ্যাপের বাইরে দেবেন।';

  @override
  String get settleSuggestionsTitle => 'প্রস্তাবিত পরিশোধ';

  @override
  String get settleSuggestionsEmpty => 'সবাই মিটে গেছে। দারুণ!';

  @override
  String get settleHistoryTitle => 'পরিশোধের ইতিহাস';

  @override
  String get settleHistoryEmpty => 'এখনো কোনো পরিশোধ নেই।';

  @override
  String settleTransferLine(String from, String to, String amount) {
    return '$from → $to · $amount';
  }

  @override
  String settleTransferPair(String from, String to) {
    return '$from → $to';
  }

  @override
  String get settleRecordedLabel => 'অ্যাপে লেখা (অফলাইন)';

  @override
  String get settleSuggestionLabel => 'প্রস্তাবিত';

  @override
  String get settleMarkRecorded => 'পরিশোধ লিখুন';

  @override
  String get settleAddCta => 'পরিশোধ লিখুন';

  @override
  String get settleCreateTitle => 'পরিশোধ লিখুন';

  @override
  String get settleEditTitle => 'পরিশোধ সম্পাদনা';

  @override
  String get settleFromLabel => 'কে দিবে';

  @override
  String get settleToLabel => 'কে পাবে';

  @override
  String get settleMethodLabel => 'কিভাবে দিয়েছে (ঐচ্ছিক)';

  @override
  String get settleSaved => 'পরিশোধ সংরক্ষিত হয়েছে।';

  @override
  String get settleNotFound => 'পরিশোধ পাওয়া যায়নি।';

  @override
  String get settleNeedTwoPeople => 'পরিশোধ লিখতে অন্তত দুইজন সদস্য লাগবে।';

  @override
  String get settleDeleteTitle => 'এই পরিশোধ মুছবেন?';

  @override
  String get settleDeleteBody => 'মুছলে ব্যালেন্স আপডেট হবে।';

  @override
  String get settleDeletedMessage => 'পরিশোধ মুছে গেছে।';

  @override
  String get participantsTitle => 'সদস্য';

  @override
  String get participantsSubtitle => 'যারা এই ভ্রমণে খরচ ভাগ করবে।';

  @override
  String get participantsEmpty =>
      'কেউ যোগ করা হয়নি। অ্যাপ না থাকলেও নাম লিখে রাখতে পারেন।';

  @override
  String get participantAddCta => 'সদস্য যোগ';

  @override
  String get participantAddTitle => 'সদস্য যোগ করুন';

  @override
  String get participantEditTitle => 'সদস্য সম্পাদনা';

  @override
  String get participantNameLabel => 'নাম';

  @override
  String get participantNameRequired => 'একটা নাম লিখুন।';

  @override
  String get participantNoteLabel => 'নোট (ঐচ্ছিক)';

  @override
  String get participantSaved => 'সংরক্ষিত হয়েছে।';

  @override
  String get participantDeletedMessage => 'সরানো হয়েছে।';

  @override
  String get participantDeleteTitle => 'এই সদস্য সরবেন?';

  @override
  String get participantDeleteBody =>
      'খরচ বা মিটমাট থাকলে পুরোপুরি সরানো যাবে না। চাইলে ‘ছেড়ে গেছেন’ চিহ্নিত করতে পারেন।';

  @override
  String get participantDuplicateTitle => 'এই নাম আগেই আছে';

  @override
  String get participantDuplicateBody =>
      'এই ভ্রমণে অন্য কারো একই নাম আছে। তবু যোগ করবেন?';

  @override
  String get participantsNeededTitle => 'আগে সদস্য লাগবে';

  @override
  String get participantsNeededBody => 'খরচ সংরক্ষণের আগে অন্তত একজন যোগ করুন।';

  @override
  String get participantLeaveAction => 'ছেড়ে গেছেন';

  @override
  String get participantLeaveTitle => 'সদস্য ছেড়ে গেছেন?';

  @override
  String get participantLeaveBody =>
      'তারা শুধু চলে যাওয়ার তারিখ পর্যন্ত খরচে ভাগ পাবে। ভ্রমণ চলতে থাকবে।';

  @override
  String get participantLeaveDateLabel => 'চলে যাওয়ার তারিখ';

  @override
  String get participantLeftBadge => 'ছেড়ে গেছেন';

  @override
  String participantLeftUntil(String date) {
    return '$date পর্যন্ত অংশ নিয়েছেন';
  }

  @override
  String get participantRejoinAction => 'আবার যোগ';

  @override
  String get participantRejoinedMessage => 'সদস্য আবার সক্রিয়।';

  @override
  String get participantLeftMessage => 'সদস্য ছেড়ে যাওয়া হিসেবে চিহ্নিত।';

  @override
  String get expensesTitle => 'খরচ';

  @override
  String get expensesEmpty => 'এখনো কোনো খরচ নেই। ‘খরচ যোগ’ চাপুন।';

  @override
  String get expenseAddCta => 'খরচ যোগ';

  @override
  String get expenseCreateTitle => 'নতুন খরচ';

  @override
  String get expenseEditTitle => 'খরচ সম্পাদনা';

  @override
  String get expenseTitleLabel => 'কিসের জন্য?';

  @override
  String get expenseTitleRequired => 'একটা ছোট শিরোনাম লিখুন।';

  @override
  String get expenseAmountLabel => 'পরিমাণ';

  @override
  String get expenseAmountRequired => '০-এর বেশি পরিমাণ লিখুন।';

  @override
  String get expenseAmountInvalid => 'সঠিক পরিমাণ লিখুন (যেমন: ১২০.৫০)।';

  @override
  String get expenseDateLabel => 'তারিখ';

  @override
  String get expenseCategoryLabel => 'খাত';

  @override
  String get expensePayerLabel => 'কে দিয়েছে?';

  @override
  String expenseListPaidBy(String name) {
    return 'দিয়েছেন: $name';
  }

  @override
  String get expenseNoteLabel => 'নোট (ঐচ্ছিক)';

  @override
  String get expenseSplitMethodLabel => 'কিভাবে ভাগ?';

  @override
  String get expenseSplitAmongLabel => 'যাদের মধ্যে ভাগ';

  @override
  String get expenseSelectPeople => 'অন্তত একজন বেছে নিন।';

  @override
  String get expenseAllocationPreview => 'প্রত্যেকের অংশ';

  @override
  String expenseAllocationTotal(String amount) {
    return 'মোট: $amount';
  }

  @override
  String expenseAllocationRemaining(String amount) {
    return 'বাকি বরাদ্দ: $amount';
  }

  @override
  String get expenseAllocationBalanced => 'ঠিক আছে — মোট মিলেছে।';

  @override
  String get expenseSaved => 'খরচ সংরক্ষিত হয়েছে।';

  @override
  String get expenseDeletedMessage => 'খরচ মুছে গেছে।';

  @override
  String get expenseDeleteTitle => 'এই খরচ মুছবেন?';

  @override
  String get expenseDeleteBody => 'মুছলে ব্যালেন্স আপডেট হবে।';

  @override
  String get expenseNotFound => 'খরচ পাওয়া যায়নি।';

  @override
  String get expensePhotosLabel => 'ছবি (সর্বোচ্চ ২টি)';

  @override
  String get expensePhotosHint => 'রসিদ বা খরচের ছবি যোগ করুন।';

  @override
  String get expensePhotoAdd => 'ছবি যোগ';

  @override
  String get expensePhotoRemove => 'সরান';

  @override
  String get expensePhotoLimit => 'সর্বোচ্চ ২টি ছবি যোগ করা যাবে।';

  @override
  String get splitEqual => 'সমান';

  @override
  String get splitExact => 'নির্দিষ্ট পরিমাণ';

  @override
  String get splitPercentage => 'শতাংশ';

  @override
  String get splitWeighted => 'অংশ / ওজন';

  @override
  String get splitExactHint => 'প্রত্যেকের পরিমাণ লিখুন।';

  @override
  String get splitPercentageHint => 'সব শতাংশ মিলিয়ে ১০০% হতে হবে।';

  @override
  String get splitWeightedHint => 'যেমন: ২ অংশ আর ১ অংশ।';

  @override
  String get splitWeightLabel => 'অংশ';

  @override
  String get splitPercentLabel => '%';

  @override
  String get category_accommodation => 'থাকা';

  @override
  String get category_food_drinks => 'খাবার ও পানীয়';

  @override
  String get category_transport => 'যাতায়াত';

  @override
  String get category_fuel => 'জ্বালানি';

  @override
  String get category_tickets_activities => 'টিকিট ও মজা';

  @override
  String get category_shopping => 'কেনাকাটা';

  @override
  String get category_groceries => 'বাজার';

  @override
  String get category_other => 'অন্যান্য';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsAppearance => 'দেখতে কেমন';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get settingsThemeSystem => 'সিস্টেম';

  @override
  String get settingsThemeLight => 'লাইট';

  @override
  String get settingsThemeDark => 'ডার্ক';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsLanguageSystem => 'ফোনের মতো';

  @override
  String get settingsLanguageEnglish => 'ইংরেজি';

  @override
  String get settingsLanguageBangla => 'বাংলা';

  @override
  String get settingsAbout => 'সম্পর্কে';

  @override
  String settingsVersion(String version) {
    return 'ভার্সন $version';
  }

  @override
  String get settingsPrivacy => 'গোপনীয়তা';

  @override
  String get settingsDefaultCurrency => 'ডিফল্ট মুদ্রা';

  @override
  String get settingsDefaultCurrencyHint =>
      'নতুন ভ্রমণ বানানোর সময় এটা ব্যবহার হবে।';

  @override
  String get settingsCurrencyMarkPosition => 'মুদ্রার চিহ্নের অবস্থান';

  @override
  String get settingsCurrencyMarkPositionHint =>
      'পরিমাণের আগে বা পরে প্রতীক/কোড দেখাবে।';

  @override
  String get settingsCurrencyMarkPrefix => 'পরিমাণের আগে';

  @override
  String get settingsCurrencyMarkSuffix => 'পরিমাণের পরে';

  @override
  String get settingsAddCustomCurrency => 'নিজের মুদ্রা যোগ';

  @override
  String get settingsCustomCurrencyTitle => 'নিজের মুদ্রা';

  @override
  String get settingsCurrencyCodeLabel => 'মুদ্রার কোড';

  @override
  String get settingsCurrencyCodeHint => 'যেমন: CAD, THB, NPR';

  @override
  String get settingsCurrencyCodeRequired => 'একটা মুদ্রার কোড লিখুন।';

  @override
  String get settingsCurrencySymbolLabel => 'প্রতীক (ঐচ্ছিক)';

  @override
  String get settingsCurrencySymbolHint => 'খালি রাখলে কোডই দেখাবে।';

  @override
  String get settingsCurrencyDecimalsLabel => 'দশমিক স্থান';

  @override
  String get settingsCustomCurrencySaved => 'নিজের মুদ্রা সংরক্ষিত হয়েছে।';

  @override
  String get settingsCustomCurrenciesTitle => 'আপনার মুদ্রা';

  @override
  String get tripCurrenciesTitle => 'ভ্রমণের মুদ্রা';

  @override
  String get tripCurrenciesHint =>
      'আন্তর্জাতিক ভ্রমণে প্রতিটি মুদ্রা আলাদা হিসাব হবে। রূপান্তর নেই।';

  @override
  String get tripCurrenciesAdd => 'মুদ্রা যোগ';

  @override
  String get tripCurrenciesEmpty => 'শুধু ডিফল্ট মুদ্রা আছে।';

  @override
  String get tripCurrencyInUse =>
      'এই মুদ্রায় খরচ বা পরিশোধ আছে, তাই সরানো যাবে না।';

  @override
  String get tripCurrencyAdded => 'ভ্রমণে মুদ্রা যোগ হয়েছে।';

  @override
  String get tripCurrencyRemoved => 'মুদ্রা সরানো হয়েছে।';

  @override
  String get tripDefaultCurrencyLabel => 'নতুন এন্ট্রির ডিফল্ট';

  @override
  String get expenseKindLabel => 'ধরন';

  @override
  String get expenseKindStandard => 'খরচ';

  @override
  String get expenseKindAdvance => 'অগ্রিম / জমা';

  @override
  String get expenseKindAdvanceBadge => 'অগ্রিম';

  @override
  String get settleCurrencyFilter => 'মুদ্রা';

  @override
  String get aboutTitle => 'সম্পর্কে';

  @override
  String get aboutBody =>
      'TravelSplit ভ্রমণের খরচ এই ফোনে রাখে। অ্যাকাউন্ট লাগে না। এই সংস্করণে ক্লাউড সিঙ্ক নেই। শেয়ার বা এক্সপোর্ট আপনি চাইলেই হবে।';

  @override
  String get privacyTitle => 'গোপনীয়তা';

  @override
  String get privacyBody =>
      'ভ্রমণের নাম, সদস্য, খরচ আর মিটমাট এই অ্যাপের ব্যক্তিগত স্টোরেজে থাকে।\n\nএই সংস্করণে অ্যাকাউন্ট বা TravelSplit সার্ভারে ভ্রমণের তথ্য আপলোড হয় না।\n\nসারাংশ শেয়ার বা CSV এক্সপোর্ট করলে আপনিই অ্যাপ আর প্রাপক বেছে নেন। ব্যক্তিগত নোট ডিফল্টে শেয়ার/এক্সপোর্টে যায় না।\n\nএই বিল্ড ভ্রমণ স্ক্রিনে Google AdMob ব্যানার দেখাতে পারে (এখন নমুনা টেস্ট বিজ্ঞাপন)। AdMob নেটওয়ার্ক ও বিজ্ঞাপন আইডি ব্যবহার করতে পারে। বিলিং ও অ্যানালিটিক্স এখনো নেই। বিজ্ঞাপন লোড না হলেও মূল ফিচার চলবে।';

  @override
  String get exportSheetTitle => 'শেয়ার / এক্সপোর্ট';

  @override
  String get exportSheetBody =>
      'পড়ার মতো সারাংশ শেয়ার করুন, অথবা CSV এক্সপোর্ট করুন। নোট ডিফল্টে যায় না।';

  @override
  String get exportShareTextAction => 'লেখা সারাংশ শেয়ার';

  @override
  String get exportShareTextSubtitle =>
      'ব্যালেন্স ও প্রস্তাবিত পরিশোধ — মেসেজ অ্যাপের জন্য।';

  @override
  String get exportShareCsvAction => 'CSV এক্সপোর্ট';

  @override
  String get exportShareCsvSubtitle => 'খরচ, বরাদ্দ, ব্যালেন্স আর মিটমাট।';

  @override
  String exportShareSubject(String tripName) {
    return 'TravelSplit — $tripName';
  }

  @override
  String get exportTextSummaryHeading => 'ভ্রমণের সারাংশ';

  @override
  String get exportDisclaimer =>
      'TravelSplit থেকে শেয়ার করা। কে কাকে কত দেবে ট্র্যাক করে — টাকা অ্যাপের বাইরে দেবেন।';

  @override
  String exportTimestamp(String timestamp) {
    return 'এক্সপোর্ট (UTC): $timestamp';
  }

  @override
  String get exportSharedMessage => 'শেয়ার শিট খুলেছে।';

  @override
  String get exportCsvSharedMessage => 'CSV শেয়ারের জন্য প্রস্তুত।';

  @override
  String get commonOk => 'ঠিক আছে';

  @override
  String get commonCancel => 'বাতিল';

  @override
  String get commonSave => 'সংরক্ষণ';

  @override
  String get commonRetry => 'আবার চেষ্টা';

  @override
  String get commonEdit => 'সম্পাদনা';

  @override
  String get commonDelete => 'মুছুন';

  @override
  String get commonContinue => 'এগোন';

  @override
  String get commonOptional => 'ঐচ্ছিক';

  @override
  String get commonShare => 'শেয়ার';

  @override
  String get listSortLabel => 'সাজানো';

  @override
  String get listFilterLabel => 'ফিল্টার';

  @override
  String get listFilterAll => 'সব';

  @override
  String listResultCount(String shown, String total) {
    return '$total-এর মধ্যে $shownটি দেখাচ্ছে';
  }

  @override
  String get listSortDateNewest => 'তারিখ (নতুন)';

  @override
  String get listSortDateOldest => 'তারিখ (পুরোনো)';

  @override
  String get listSortAmountHigh => 'টাকা (বেশি → কম)';

  @override
  String get listSortAmountLow => 'টাকা (কম → বেশি)';

  @override
  String get listSortNameAsc => 'নাম (ক → য়)';

  @override
  String get listSortNameDesc => 'নাম (য় → ক)';

  @override
  String get listFilterActive => 'সক্রিয়';

  @override
  String get listFilterLeft => 'চলে গেছে';

  @override
  String get listFilterNoMatch => 'এই ফিল্টারে কিছু নেই।';

  @override
  String get participantDetailTitle => 'সদস্যের বিবরণ';

  @override
  String get participantDetailProfile => 'প্রোফাইল';

  @override
  String get participantDetailPaidExpenses => 'এই সদস্য দিয়েছে';

  @override
  String get participantDetailSharedExpenses => 'ভাগ করা খরচ';

  @override
  String get participantDetailSettlements => 'এই সদস্যের মিটমাট';

  @override
  String get participantDetailNone => 'এখনো কিছু নেই।';

  @override
  String get participantNotFound => 'এই সদস্য ভ্রমণে পাওয়া যায়নি।';
}
