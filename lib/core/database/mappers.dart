import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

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
    status: TripStatus.values.byName(row.status),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

Participant mapParticipant(ParticipantRow row) {
  return Participant(
    id: row.id,
    tripId: row.tripId,
    displayName: row.displayName,
    colorKey: row.colorKey,
    note: row.note,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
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
    categoryId: row.categoryId,
    payerParticipantId: row.payerParticipantId,
    splitMethod: SplitMethod.values.byName(row.splitMethod),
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
    settlementDate: DateOnly.parseIso(row.settlementDate),
    note: row.note,
    paymentMethodLabel: row.paymentMethodLabel,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
