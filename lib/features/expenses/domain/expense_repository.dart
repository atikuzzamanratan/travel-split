import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';

abstract interface class ExpenseRepository {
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
  });

  Future<Result<Expense>> update(Expense expense);

  Future<Result<void>> delete(String expenseId);

  Future<Result<Expense?>> getById(String expenseId);

  Future<Result<List<Expense>>> listByTrip(String tripId);
}

abstract interface class ExpenseCategoryRepository {
  Future<Result<List<ExpenseCategory>>> listAll();
}
