import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';
import 'package:travelsplit/features/export/domain/trip_export_builder.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

void main() {
  const builder = TripExportBuilder();
  final now = DateTime.utc(2026, 12, 15, 6, 0, 0);

  const labels = TripExportTextLabels(
    appTitle: 'TravelSplit',
    summaryTitle: 'Trip summary',
    totalExpensesLabel: 'Total expenses',
    balancesTitle: 'Balances',
    suggestionsTitle: 'Suggested payments',
    expensesTitle: 'Expenses',
    settlementsTitle: 'Recorded settlements',
    settledLabel: 'Settled up',
    shouldReceiveLabel: _shouldReceive,
    owesLabel: _owes,
    transferLine: _transfer,
    noSuggestions: 'Everyone is settled. Nice!',
    noExpenses: 'No expenses yet.',
    disclaimer: 'Shared from TravelSplit.',
    exportedAtLabel: _exportedAt,
  );

  test('builds text summary without private notes by default', () {
    final bundle = builder.build(
      trip: _trip,
      participants: _participants,
      expenses: _expenses,
      categories: _categories,
      settlements: _settlements,
      balanceSummary: _summary,
      suggestions: const [
        SettlementSuggestion(
          fromParticipantId: 'p2',
          toParticipantId: 'p1',
          amountMinor: 5000,
        ),
      ],
      labels: labels,
      exportedAtUtc: now,
    );

    expect(bundle.textSummary, contains('Beach Trip'));
    expect(bundle.textSummary, contains('Total expenses'));
    expect(bundle.textSummary, contains('Alice'));
    expect(bundle.textSummary, contains('Bob'));
    expect(bundle.textSummary, contains('Dinner'));
    expect(bundle.textSummary, contains('3:30 PM'));
    expect(bundle.textSummary, isNot(contains('secret note')));
    expect(bundle.textSummary, contains('Shared from TravelSplit.'));
    expect(bundle.files, hasLength(4));
  });

  test('csv files use normalized amounts and escape commas', () {
    final bundle = builder.build(
      trip: _trip,
      participants: _participants,
      expenses: _expenses,
      categories: _categories,
      settlements: _settlements,
      balanceSummary: _summary,
      suggestions: const [],
      labels: labels,
      exportedAtUtc: now,
    );

    final expensesCsv = bundle.files
        .firstWhere((f) => f.fileName.contains('expenses'))
        .contents;
    expect(expensesCsv, startsWith('\uFEFF'));
    expect(
      expensesCsv,
      contains('date,time,title,category,payer,total,currency,split_method'),
    );
    expect(expensesCsv, contains('3:30 PM'));
    expect(expensesCsv, contains('৳100.00'));
    expect(expensesCsv, contains('BDT'));
    expect(expensesCsv, isNot(contains('secret note')));

    final balancesCsv = bundle.files
        .firstWhere((f) => f.fileName.contains('balances'))
        .contents;
    expect(balancesCsv, contains('participant,paid,share'));
    expect(balancesCsv, contains('Alice'));

    final settlementsCsv = bundle.files
        .firstWhere((f) => f.fileName.contains('settlements'))
        .contents;
    expect(settlementsCsv, contains('date,from,to,amount,currency'));
    expect(settlementsCsv, isNot(contains('keep private')));
  });

  test('includeNotes adds notes to text and csv', () {
    final bundle = builder.build(
      trip: _trip,
      participants: _participants,
      expenses: _expenses,
      categories: _categories,
      settlements: _settlements,
      balanceSummary: _summary,
      suggestions: const [],
      labels: labels,
      exportedAtUtc: now,
      includeNotes: true,
    );

    expect(bundle.textSummary, contains('secret note'));
    final expensesCsv = bundle.files
        .firstWhere((f) => f.fileName.contains('expenses'))
        .contents;
    expect(expensesCsv, contains('note'));
    expect(expensesCsv, contains('secret note'));
  });
}

String _shouldReceive(String amount) => 'Should receive $amount';
String _owes(String amount) => 'Owes $amount';
String _transfer(String from, String to, String amount) =>
    '$from → $to · $amount';
String _exportedAt(String timestamp) => 'Exported (UTC): $timestamp';

final _created = DateTime.utc(2026, 12, 1);
final _trip = Trip(
  id: 't1',
  name: 'Beach Trip',
  destination: 'Cox\'s Bazar',
  currencyCode: 'BDT',
  currencyMinorUnit: 2,
  status: TripStatus.active,
  fundingModel: FundingModel.payAsYouGo,
  createdAt: _created,
  updatedAt: _created,
);
final _participants = [
  Participant(
    id: 'p1',
    tripId: 't1',
    displayName: 'Alice',
    createdAt: _created,
    updatedAt: _created,
  ),
  Participant(
    id: 'p2',
    tripId: 't1',
    displayName: 'Bob, Jr.',
    createdAt: _created,
    updatedAt: _created,
  ),
];
final _categories = [
  const ExpenseCategory(
    id: 'c1',
    nameKey: 'food_drinks',
    iconKey: 'food',
    isDefault: true,
    sortOrder: 1,
  ),
];
final _expenses = [
  Expense(
    id: 'e1',
    tripId: 't1',
    title: 'Dinner',
    amountMinor: 10000,
    currencyCode: 'BDT',
    expenseDate: const DateOnly(2026, 12, 10),
    expenseTimeMinutes: 930,
    categoryId: 'c1',
    payerParticipantId: 'p1',
    splitMethod: SplitMethod.equal,
    kind: ExpenseKind.standard,
    allocations: const [
      SplitAllocation(participantId: 'p1', amountMinor: 5000),
      SplitAllocation(participantId: 'p2', amountMinor: 5000),
    ],
    note: 'secret note',
    createdAt: _created,
    updatedAt: _created,
  ),
];
final _settlements = [
  Settlement(
    id: 's1',
    tripId: 't1',
    fromParticipantId: 'p2',
    toParticipantId: 'p1',
    amountMinor: 2500,
    currencyCode: 'BDT',
    settlementDate: const DateOnly(2026, 12, 11),
    note: 'keep private',
    createdAt: _created,
    updatedAt: _created,
  ),
];
const _summary = TripBalanceSummary(
  totalExpensesMinor: 10000,
  balances: [
    ParticipantBalance(
      participantId: 'p1',
      paidMinor: 10000,
      shareMinor: 5000,
      settlementSentMinor: 0,
      settlementReceivedMinor: 2500,
      netMinor: 2500,
    ),
    ParticipantBalance(
      participantId: 'p2',
      paidMinor: 0,
      shareMinor: 5000,
      settlementSentMinor: 2500,
      settlementReceivedMinor: 0,
      netMinor: -2500,
    ),
  ],
);
