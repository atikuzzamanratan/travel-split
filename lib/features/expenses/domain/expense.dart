import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';

final class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amountMinor,
    required this.currencyCode,
    required this.expenseDate,
    required this.categoryId,
    required this.payerParticipantId,
    required this.splitMethod,
    required this.kind,
    required this.allocations,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final String id;
  final String tripId;
  final String title;
  final int amountMinor;
  final String currencyCode;
  final DateOnly expenseDate;
  final String categoryId;
  final String payerParticipantId;
  final SplitMethod splitMethod;
  final ExpenseKind kind;
  final String? note;
  final List<SplitAllocation> allocations;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isAdvance => kind == ExpenseKind.advance;
}

final class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.nameKey,
    required this.iconKey,
    required this.isDefault,
    required this.sortOrder,
  });

  final String id;
  final String nameKey;
  final String iconKey;
  final bool isDefault;
  final int sortOrder;
}
