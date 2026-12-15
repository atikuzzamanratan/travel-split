final class ExpensePhoto {
  const ExpensePhoto({
    required this.id,
    required this.expenseId,
    required this.localPath,
    required this.sortOrder,
    required this.createdAt,
  });

  final String id;
  final String expenseId;
  final String localPath;
  final int sortOrder;
  final DateTime createdAt;
}

abstract final class ExpensePhotoLimits {
  static const maxPerExpense = 2;
}
