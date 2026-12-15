import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';

final expensesByTripProvider = FutureProvider.autoDispose
    .family<List<Expense>, String>((ref, tripId) async {
      final result = await ref
          .watch(expenseRepositoryProvider)
          .listByTrip(tripId);
      return result.fold(
        onSuccess: (expenses) => expenses,
        onFailure: (AppFailure failure) => throw failure,
      );
    });

final expenseProvider = FutureProvider.autoDispose.family<Expense?, String>((
  ref,
  expenseId,
) async {
  final result = await ref.watch(expenseRepositoryProvider).getById(expenseId);
  return result.fold(
    onSuccess: (expense) => expense,
    onFailure: (failure) => throw failure,
  );
});

final expenseCategoriesProvider =
    FutureProvider.autoDispose<List<ExpenseCategory>>((ref) async {
      final result = await ref
          .watch(expenseCategoryRepositoryProvider)
          .listAll();
      return result.fold(
        onSuccess: (categories) => categories,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
