import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/domain/trip_balance_calculator.dart';
import 'package:travelsplit/features/expenses/data/drift_expense_repository.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';
import 'package:travelsplit/features/participants/data/drift_participant_repository.dart';
import 'package:travelsplit/features/settlements/data/drift_settlement_repository.dart';
import 'package:travelsplit/features/funds/data/drift_fund_deposit_repository.dart';
import 'package:travelsplit/features/trips/data/drift_trip_repository.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

void main() {
  group('in-memory repositories', () {
    late AppDatabase db;
    late DriftTripRepository trips;
    late DriftParticipantRepository participants;
    late DriftExpenseRepository expenses;
    late DriftExpenseCategoryRepository categories;
    late DriftSettlementRepository settlements;
    late DriftFundDepositRepository deposits;

    setUp(() {
      db = AppDatabase.forExecutor(NativeDatabase.memory());
      trips = DriftTripRepository(db);
      participants = DriftParticipantRepository(db);
      expenses = DriftExpenseRepository(db);
      categories = DriftExpenseCategoryRepository(db);
      settlements = DriftSettlementRepository(db);
      deposits = DriftFundDepositRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('seeds default expense categories', () async {
      final result = await categories.listAll();
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isNotEmpty);
      expect(result.valueOrNull!.any((c) => c.id == 'food_drinks'), isTrue);
    });

    test('trip CRUD, archive, restore, and cascade delete', () async {
      final created = await trips.create(
        name: 'Cox Trip',
        currencyCode: 'BDT',
        currencyMinorUnit: 2,
        fundingModel: FundingModel.commonFund,
        destination: "Cox's Bazar",
      );
      expect(created.isSuccess, isTrue);
      final trip = created.valueOrNull!;
      expect(trip.fundingModel, FundingModel.commonFund);
      final tripId = trip.id;

      final archived = await trips.archive(tripId);
      expect(archived.valueOrNull!.status, TripStatus.archived);

      final restored = await trips.restore(tripId);
      expect(restored.valueOrNull!.status, TripStatus.active);

      final alice = await participants.add(
        tripId: tripId,
        displayName: 'Alice',
      );
      expect(alice.isSuccess, isTrue);

      final deleted = await trips.delete(tripId);
      expect(deleted.isSuccess, isTrue);

      final missing = await trips.getById(tripId);
      expect(missing.valueOrNull, isNull);

      final leftoverParticipants = await participants.listByTrip(tripId);
      expect(leftoverParticipants.valueOrNull, isEmpty);
    });

    test('expense and allocations persist atomically', () async {
      final trip = (await trips.create(
        name: 'Persist Trip',
        currencyCode: 'BDT',
        currencyMinorUnit: 2,
      )).valueOrNull!;
      final a = (await participants.add(
        tripId: trip.id,
        displayName: 'A',
      )).valueOrNull!;
      final b = (await participants.add(
        tripId: trip.id,
        displayName: 'B',
      )).valueOrNull!;

      final expense = (await expenses.create(
        tripId: trip.id,
        title: 'Dinner',
        amountMinor: 1000,
        currencyCode: 'BDT',
        expenseDate: DateOnly(2026, 12, 15),
        categoryId: 'food_drinks',
        payerParticipantId: a.id,
        splitMethod: SplitMethod.equal,
        allocations: [
          SplitAllocation(participantId: a.id, amountMinor: 500),
          SplitAllocation(participantId: b.id, amountMinor: 500),
        ],
      )).valueOrNull!;

      expect(expense.allocations.length, 2);

      final reloaded = (await expenses.getById(expense.id)).valueOrNull!;
      expect(reloaded.title, 'Dinner');
      expect(reloaded.amountMinor, 1000);
      expect(
        reloaded.allocations.fold<int>(0, (s, x) => s + x.amountMinor),
        1000,
      );
    });

    test('common fund deposits and pot-paid expenses persist', () async {
      final trip = (await trips.create(
        name: 'Fund Trip',
        currencyCode: 'BDT',
        currencyMinorUnit: 2,
        fundingModel: FundingModel.commonFund,
      )).valueOrNull!;
      expect(trip.fundingModel, FundingModel.commonFund);

      final a = (await participants.add(
        tripId: trip.id,
        displayName: 'A',
      )).valueOrNull!;
      final b = (await participants.add(
        tripId: trip.id,
        displayName: 'B',
      )).valueOrNull!;

      final deposit = (await deposits.create(
        tripId: trip.id,
        participantId: a.id,
        amountMinor: 5000,
        currencyCode: 'BDT',
        depositDate: DateOnly(2026, 12, 15),
      )).valueOrNull!;
      expect(deposit.amountMinor, 5000);

      final expense = (await expenses.create(
        tripId: trip.id,
        title: 'Taxi',
        amountMinor: 2000,
        currencyCode: 'BDT',
        expenseDate: DateOnly(2026, 12, 16),
        categoryId: 'transport',
        payerParticipantId: null,
        splitMethod: SplitMethod.equal,
        allocations: [
          SplitAllocation(participantId: a.id, amountMinor: 1000),
          SplitAllocation(participantId: b.id, amountMinor: 1000),
        ],
      )).valueOrNull!;
      expect(expense.payerParticipantId, isNull);
      expect(expense.paidFromFund, isTrue);

      final listed = (await deposits.listByTrip(trip.id)).valueOrNull!;
      expect(listed, hasLength(1));
    });

    test('rejects expense allocations that do not sum to total', () async {
      final trip = (await trips.create(
        name: 'Bad Expense',
        currencyCode: 'BDT',
        currencyMinorUnit: 2,
      )).valueOrNull!;
      final a = (await participants.add(
        tripId: trip.id,
        displayName: 'A',
      )).valueOrNull!;

      final result = await expenses.create(
        tripId: trip.id,
        title: 'Broken',
        amountMinor: 1000,
        currencyCode: 'BDT',
        expenseDate: DateOnly.today(),
        categoryId: 'other',
        payerParticipantId: a.id,
        splitMethod: SplitMethod.exact,
        allocations: [SplitAllocation(participantId: a.id, amountMinor: 400)],
      );

      expect(result.isFailure, isTrue);
    });

    test('blocks participant delete when financial history exists', () async {
      final trip = (await trips.create(
        name: 'History Trip',
        currencyCode: 'BDT',
        currencyMinorUnit: 2,
      )).valueOrNull!;
      final a = (await participants.add(
        tripId: trip.id,
        displayName: 'A',
      )).valueOrNull!;
      final b = (await participants.add(
        tripId: trip.id,
        displayName: 'B',
      )).valueOrNull!;

      await expenses.create(
        tripId: trip.id,
        title: 'Taxi',
        amountMinor: 200,
        currencyCode: 'BDT',
        expenseDate: DateOnly.today(),
        categoryId: 'transport',
        payerParticipantId: a.id,
        splitMethod: SplitMethod.equal,
        allocations: [
          SplitAllocation(participantId: a.id, amountMinor: 100),
          SplitAllocation(participantId: b.id, amountMinor: 100),
        ],
      );

      final deleteA = await participants.delete(a.id);
      expect(deleteA.isFailure, isTrue);

      final c = (await participants.add(
        tripId: trip.id,
        displayName: 'C',
      )).valueOrNull!;
      final deleteC = await participants.delete(c.id);
      expect(deleteC.isSuccess, isTrue);
    });

    test(
      'settlements persist and balances recompute from stored records',
      () async {
        const balanceCalculator = TripBalanceCalculator();

        final trip = (await trips.create(
          name: 'Settle Trip',
          currencyCode: 'BDT',
          currencyMinorUnit: 2,
        )).valueOrNull!;
        final a = (await participants.add(
          tripId: trip.id,
          displayName: 'A',
        )).valueOrNull!;
        final b = (await participants.add(
          tripId: trip.id,
          displayName: 'B',
        )).valueOrNull!;

        await expenses.create(
          tripId: trip.id,
          title: 'Hotel',
          amountMinor: 1000,
          currencyCode: 'BDT',
          expenseDate: DateOnly.today(),
          categoryId: 'accommodation',
          payerParticipantId: a.id,
          splitMethod: SplitMethod.equal,
          allocations: [
            SplitAllocation(participantId: a.id, amountMinor: 500),
            SplitAllocation(participantId: b.id, amountMinor: 500),
          ],
        );

        await settlements.create(
          tripId: trip.id,
          fromParticipantId: b.id,
          toParticipantId: a.id,
          amountMinor: 500,
          currencyCode: 'BDT',
          settlementDate: DateOnly.today(),
        );

        final storedExpenses = (await expenses.listByTrip(trip.id))
            .valueOrNull!;
        final storedSettlements = (await settlements.listByTrip(trip.id))
            .valueOrNull!;
        final people = (await participants.listByTrip(trip.id)).valueOrNull!;

        final summary = balanceCalculator
            .calculate(
              participantIds: [for (final p in people) p.id],
              expenses: [
                for (final e in storedExpenses)
                  ExpenseInput(
                    id: e.id,
                    payerParticipantId: e.payerParticipantId,
                    amountMinor: e.amountMinor,
                    allocations: [
                      for (final allocation in e.allocations)
                        AllocationInput(
                          participantId: allocation.participantId,
                          amountMinor: allocation.amountMinor,
                        ),
                    ],
                  ),
              ],
              settlements: [
                for (final s in storedSettlements)
                  SettlementInput(
                    id: s.id,
                    fromParticipantId: s.fromParticipantId,
                    toParticipantId: s.toParticipantId,
                    amountMinor: s.amountMinor,
                  ),
              ],
            )
            .valueOrNull!;

        expect(summary.netSum, 0);
        expect(summary.balances.every((b) => b.isSettled), isTrue);
      },
    );

    test('schema version is 7', () {
      expect(db.schemaVersion, 7);
    });
  });

  group('on-disk reopen', () {
    test('data survives database close and reopen', () async {
      final file = File(
        '${Directory.systemTemp.path}/travelsplit_phase3_${DateTime.now().microsecondsSinceEpoch}.sqlite',
      );
      addTearDown(() {
        if (file.existsSync()) {
          file.deleteSync();
        }
      });

      late String tripId;
      late String expenseId;

      final first = AppDatabase.forExecutor(NativeDatabase(file));
      try {
        final tripRepo = DriftTripRepository(first);
        final participantRepo = DriftParticipantRepository(first);
        final expenseRepo = DriftExpenseRepository(first);

        final trip = (await tripRepo.create(
          name: 'Disk Trip',
          currencyCode: 'BDT',
          currencyMinorUnit: 2,
        )).valueOrNull!;
        tripId = trip.id;
        final a = (await participantRepo.add(
          tripId: tripId,
          displayName: 'A',
        )).valueOrNull!;
        final b = (await participantRepo.add(
          tripId: tripId,
          displayName: 'B',
        )).valueOrNull!;
        final expense = (await expenseRepo.create(
          tripId: tripId,
          title: 'Snacks',
          amountMinor: 200,
          currencyCode: 'BDT',
          expenseDate: DateOnly.today(),
          categoryId: 'groceries',
          payerParticipantId: a.id,
          splitMethod: SplitMethod.equal,
          allocations: [
            SplitAllocation(participantId: a.id, amountMinor: 100),
            SplitAllocation(participantId: b.id, amountMinor: 100),
          ],
        )).valueOrNull!;
        expenseId = expense.id;
      } finally {
        await first.close();
      }

      final second = AppDatabase.forExecutor(NativeDatabase(file));
      try {
        final tripRepo = DriftTripRepository(second);
        final expenseRepo = DriftExpenseRepository(second);
        final participantRepo = DriftParticipantRepository(second);

        expect((await tripRepo.getById(tripId)).valueOrNull?.name, 'Disk Trip');
        expect(
          (await participantRepo.listByTrip(tripId)).valueOrNull?.length,
          2,
        );
        final expense = (await expenseRepo.getById(expenseId)).valueOrNull!;
        expect(expense.title, 'Snacks');
        expect(expense.allocations.length, 2);
      } finally {
        await second.close();
      }
    });
  });
}
