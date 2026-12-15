import 'package:drift/drift.dart';

@DataClassName('TripRow')
class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get destination => text().nullable()();
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get currencyCode => text()();
  IntColumn get currencyMinorUnit => integer()();
  TextColumn get notes => text().nullable()();
  TextColumn get status => text()();

  /// `payAsYouGo` (default) or `commonFund`. Immutable after create.
  TextColumn get fundingModel =>
      text().withDefault(const Constant('payAsYouGo'))();

  /// Local filesystem path for the trip cover / profile image.
  TextColumn get coverImagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ParticipantRow')
class Participants extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get displayName => text()();
  TextColumn get colorKey => text().nullable()();
  TextColumn get note => text().nullable()();

  /// ISO date (`YYYY-MM-DD`) when the member left; null = still active.
  TextColumn get leftOn => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseCategoryRow')
class ExpenseCategories extends Table {
  TextColumn get id => text()();
  TextColumn get nameKey => text()();
  TextColumn get iconKey => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseRow')
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text()();
  TextColumn get expenseDate => text()();

  /// Minutes since midnight (0–1439). Default 0 for older rows.
  IntColumn get expenseTimeMinutes =>
      integer().withDefault(const Constant(0))();
  TextColumn get categoryId => text().references(ExpenseCategories, #id)();

  /// Null when the trip uses a common fund (pot pays).
  TextColumn get payerParticipantId =>
      text().nullable().references(Participants, #id)();
  TextColumn get splitMethod => text()();

  /// `standard` or `advance` (deposit / prepaid group cost).
  TextColumn get kind => text().withDefault(const Constant('standard'))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseAllocationRow')
class ExpenseAllocations extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId =>
      text().references(Expenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get participantId => text().references(Participants, #id)();
  IntColumn get amountMinor => integer()();
  TextColumn get inputValue => text().nullable()();
  TextColumn get inputType => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {expenseId, participantId},
  ];
}

@DataClassName('SettlementRow')
class Settlements extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('settlementsFrom')
  TextColumn get fromParticipantId => text().references(Participants, #id)();
  @ReferenceName('settlementsTo')
  TextColumn get toParticipantId => text().references(Participants, #id)();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  TextColumn get settlementDate => text()();
  TextColumn get note => text().nullable()();
  TextColumn get paymentMethodLabel => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TripCurrencyRow')
class TripCurrencies extends Table {
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get currencyCode => text()();
  TextColumn get symbol => text().nullable()();
  IntColumn get currencyMinorUnit => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {tripId, currencyCode};
}

@DataClassName('ExpensePhotoRow')
class ExpensePhotos extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId =>
      text().references(Expenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get localPath => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('FundDepositRow')
class FundDeposits extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get participantId => text().references(Participants, #id)();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text()();
  TextColumn get depositDate => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// History of who is accountable for spending from a common fund.
@DataClassName('FundHolderRow')
class FundHolderHistory extends Table {
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('fundHoldersAsCurrent')
  TextColumn get holderParticipantId =>
      text().references(Participants, #id)();

  /// Null for the first assignment; otherwise the previous holder.
  @ReferenceName('fundHoldersAsPrevious')
  TextColumn get previousHolderParticipantId =>
      text().nullable().references(Participants, #id)();
  DateTimeColumn get startedAt => dateTime()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
