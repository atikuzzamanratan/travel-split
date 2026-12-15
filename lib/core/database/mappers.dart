import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/expenses/domain/expense_photo.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_assignment.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';

Trip mapTrip(TripRow row) {
  return Trip(
    id: row.id,
    name: row.name,
    destination: row.destination,
    startDate: row.startDate == null ? null : DateOnly.parseIso(row.startDate!),
    endDate: row.endDate == null ? null : DateOnly.parseIso(row.endDate!),
    currencyCode: row.currencyCode,
    currencyMinorUnit: row.currencyMinorUnit,
    notes: row.notes,
    coverImagePath: row.coverImagePath,
    status: TripStatus.values.byName(row.status),
    fundingModel: FundingModelX.fromStorage(row.fundingModel),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

FundDeposit mapFundDeposit(FundDepositRow row) {
  return FundDeposit(
    id: row.id,
    tripId: row.tripId,
    participantId: row.participantId,
    amountMinor: row.amountMinor,
    currencyCode: row.currencyCode,
    depositDate: DateOnly.parseIso(row.depositDate),
    note: row.note,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

FundHolderAssignment mapFundHolder(FundHolderRow row) {
  return FundHolderAssignment(
    id: row.id,
    tripId: row.tripId,
    holderParticipantId: row.holderParticipantId,
    previousHolderParticipantId: row.previousHolderParticipantId,
    startedAt: row.startedAt,
    note: row.note,
  );
}

Participant mapParticipant(ParticipantRow row) {
  return Participant(
    id: row.id,
    tripId: row.tripId,
    displayName: row.displayName,
    colorKey: row.colorKey,
    note: row.note,
    leftOn: row.leftOn == null ? null : DateOnly.parseIso(row.leftOn!),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

ExpensePhoto mapExpensePhoto(ExpensePhotoRow row) {
  return ExpensePhoto(
    id: row.id,
    expenseId: row.expenseId,
    localPath: row.localPath,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt,
  );
}

ExpenseCategory mapCategory(ExpenseCategoryRow row) {
  return ExpenseCategory(
    id: row.id,
    nameKey: row.nameKey,
    iconKey: row.iconKey,
    isDefault: row.isDefault,
    sortOrder: row.sortOrder,
  );
}

Expense mapExpense(ExpenseRow row, List<ExpenseAllocationRow> allocationRows) {
  return Expense(
    id: row.id,
    tripId: row.tripId,
    title: row.title,
    amountMinor: row.amountMinor,
    currencyCode: row.currencyCode,
    expenseDate: DateOnly.parseIso(row.expenseDate),
    expenseTimeMinutes: row.expenseTimeMinutes,
    categoryId: row.categoryId,
    payerParticipantId: row.payerParticipantId,
    splitMethod: SplitMethod.values.byName(row.splitMethod),
    kind: ExpenseKindX.fromStorage(row.kind),
    note: row.note,
    allocations: [
      for (final allocation in allocationRows)
        SplitAllocation(
          participantId: allocation.participantId,
          amountMinor: allocation.amountMinor,
        ),
    ],
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

Settlement mapSettlement(SettlementRow row) {
  return Settlement(
    id: row.id,
    tripId: row.tripId,
    fromParticipantId: row.fromParticipantId,
    toParticipantId: row.toParticipantId,
    amountMinor: row.amountMinor,
    currencyCode: row.currencyCode,
    settlementDate: DateOnly.parseIso(row.settlementDate),
    note: row.note,
    paymentMethodLabel: row.paymentMethodLabel,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

TripCurrency mapTripCurrency(TripCurrencyRow row) {
  return TripCurrency(
    tripId: row.tripId,
    currencyCode: row.currencyCode,
    symbol: row.symbol,
    currencyMinorUnit: row.currencyMinorUnit,
    createdAt: row.createdAt,
  );
}
