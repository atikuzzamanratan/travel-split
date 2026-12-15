import 'package:drift/drift.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/expenses/domain/expense_repository.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';

final class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<Expense>> create({
    required String tripId,
    required String title,
    required int amountMinor,
    required String currencyCode,
    required DateOnly expenseDate,
    int expenseTimeMinutes = 0,
    required String categoryId,
    String? payerParticipantId,
    required SplitMethod splitMethod,
    required List<SplitAllocation> allocations,
    ExpenseKind kind = ExpenseKind.standard,
    String? note,
  }) async {
    try {
      final validation = _validateExpenseFields(
        title: title,
        amountMinor: amountMinor,
        currencyCode: currencyCode,
        allocations: allocations,
      );
      if (validation != null) {
        return Failure(validation);
      }

      final id = _ids.next();
      final now = DateTime.now().toUtc();

      await _db.transaction(() async {
        await _db
            .into(_db.expenses)
            .insert(
              ExpensesCompanion.insert(
                id: id,
                tripId: tripId,
                title: title.trim(),
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                expenseDate: expenseDate.toIso(),
                expenseTimeMinutes: Value(expenseTimeMinutes),
                categoryId: categoryId,
                payerParticipantId: Value(payerParticipantId),
                splitMethod: splitMethod.name,
                kind: Value(kind.storageValue),
                createdAt: now,
                updatedAt: now,
                note: Value(note),
              ),
            );

        await _insertAllocations(expenseId: id, allocations: allocations);
      });

      final loaded = await getById(id);
      return Success(loaded.valueOrNull!);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not create expense.', cause: error));
    }
  }

  @override
  Future<Result<Expense>> update(Expense expense) async {
    try {
      final validation = _validateExpenseFields(
        title: expense.title,
        amountMinor: expense.amountMinor,
        currencyCode: expense.currencyCode,
        allocations: expense.allocations,
      );
      if (validation != null) {
        return Failure(validation);
      }

      final now = DateTime.now().toUtc();
      await _db.transaction(() async {
        final updated =
            await (_db.update(
              _db.expenses,
            )..where((e) => e.id.equals(expense.id))).write(
              ExpensesCompanion(
                title: Value(expense.title.trim()),
                amountMinor: Value(expense.amountMinor),
                currencyCode: Value(expense.currencyCode),
                expenseDate: Value(expense.expenseDate.toIso()),
                expenseTimeMinutes: Value(expense.expenseTimeMinutes),
                categoryId: Value(expense.categoryId),
                payerParticipantId: Value(expense.payerParticipantId),
                splitMethod: Value(expense.splitMethod.name),
                kind: Value(expense.kind.storageValue),
                note: Value(expense.note),
                updatedAt: Value(now),
              ),
            );
        if (updated == 0) {
          throw const _NotFound();
        }

        await (_db.delete(
          _db.expenseAllocations,
        )..where((a) => a.expenseId.equals(expense.id))).go();
        await _insertAllocations(
          expenseId: expense.id,
          allocations: expense.allocations,
        );
      });

      final loaded = await getById(expense.id);
      return Success(loaded.valueOrNull!);
    } on _NotFound {
      return const Failure(NotFoundFailure('Expense not found.'));
    } on Object catch (error) {
      return Failure(StorageFailure('Could not update expense.', cause: error));
    }
  }

  @override
  Future<Result<void>> delete(String expenseId) async {
    try {
      final deleted = await (_db.delete(
        _db.expenses,
      )..where((e) => e.id.equals(expenseId))).go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Expense not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not delete expense.', cause: error));
    }
  }

  @override
  Future<Result<Expense?>> getById(String expenseId) async {
    try {
      final row = await (_db.select(
        _db.expenses,
      )..where((e) => e.id.equals(expenseId))).getSingleOrNull();
      if (row == null) {
        return const Success(null);
      }
      final allocations = await (_db.select(
        _db.expenseAllocations,
      )..where((a) => a.expenseId.equals(expenseId))).get();
      return Success(mapExpense(row, allocations));
    } on Object catch (error) {
      return Failure(StorageFailure('Could not load expense.', cause: error));
    }
  }

  @override
  Future<Result<List<Expense>>> listByTrip(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.expenses)
                ..where((e) => e.tripId.equals(tripId))
                ..orderBy([
                  (e) => OrderingTerm.desc(e.expenseDate),
                  (e) => OrderingTerm.desc(e.expenseTimeMinutes),
                  (e) => OrderingTerm.desc(e.createdAt),
                ]))
              .get();

      final expenses = <Expense>[];
      for (final row in rows) {
        final allocations = await (_db.select(
          _db.expenseAllocations,
        )..where((a) => a.expenseId.equals(row.id))).get();
        expenses.add(mapExpense(row, allocations));
      }
      return Success(expenses);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not list expenses.', cause: error));
    }
  }

  Future<void> _insertAllocations({
    required String expenseId,
    required List<SplitAllocation> allocations,
  }) async {
    await _db.batch((batch) {
      batch.insertAll(_db.expenseAllocations, [
        for (final allocation in allocations)
          ExpenseAllocationsCompanion.insert(
            id: _ids.next(),
            expenseId: expenseId,
            participantId: allocation.participantId,
            amountMinor: allocation.amountMinor,
          ),
      ]);
    });
  }

  ValidationFailure? _validateExpenseFields({
    required String title,
    required int amountMinor,
    required String currencyCode,
    required List<SplitAllocation> allocations,
  }) {
    if (title.trim().isEmpty) {
      return const ValidationFailure('Expense title is required.');
    }
    if (amountMinor <= 0) {
      return const ValidationFailure(
        'Expense amount must be greater than zero.',
      );
    }
    if (allocations.isEmpty) {
      return const ValidationFailure('Select at least one participant.');
    }
    final sum = allocations.fold<int>(0, (s, a) => s + a.amountMinor);
    if (sum != amountMinor) {
      final currency = SupportedCurrencies.byCode(currencyCode);
      final expected = formatMoney(
        minorUnits: amountMinor,
        currencyCode: currency.code,
        minorUnit: currency.minorUnit,
      );
      final got = formatMoney(
        minorUnits: sum,
        currencyCode: currency.code,
        minorUnit: currency.minorUnit,
      );
      return ValidationFailure(
        'Expense allocations must equal the expense total '
        '(expected $expected, got $got).',
      );
    }
    return null;
  }
}

final class DriftExpenseCategoryRepository
    implements ExpenseCategoryRepository {
  DriftExpenseCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Result<List<ExpenseCategory>>> listAll() async {
    try {
      final rows = await (_db.select(
        _db.expenseCategories,
      )..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).get();
      return Success([for (final row in rows) mapCategory(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list categories.', cause: error),
      );
    }
  }
}

final class _NotFound implements Exception {
  const _NotFound();
}
