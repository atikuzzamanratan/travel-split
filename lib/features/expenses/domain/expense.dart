import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/time/time_of_day_minutes.dart';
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
    required this.expenseTimeMinutes,
    required this.categoryId,
    required this.splitMethod,
    required this.kind,
    required this.allocations,
    required this.createdAt,
    required this.updatedAt,
    this.payerParticipantId,
    this.note,
  });

  final String id;
  final String tripId;
  final String title;
  final int amountMinor;
  final String currencyCode;
  final DateOnly expenseDate;

  /// Minutes since midnight (0–1439).
  final int expenseTimeMinutes;
  final String categoryId;

  /// Null when paid from a common fund pot.
  final String? payerParticipantId;
  final SplitMethod splitMethod;
  final ExpenseKind kind;
  final String? note;
  final List<SplitAllocation> allocations;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isAdvance => kind == ExpenseKind.advance;

  bool get paidFromFund => payerParticipantId == null;

  String get timeLabel => TimeOfDayMinutes.format(expenseTimeMinutes);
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
