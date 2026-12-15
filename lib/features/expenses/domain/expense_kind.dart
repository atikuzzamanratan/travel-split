enum ExpenseKind { standard, advance }

extension ExpenseKindX on ExpenseKind {
  String get storageValue => name;

  static ExpenseKind fromStorage(String? value) {
    return ExpenseKind.values.firstWhere(
      (kind) => kind.name == value,
      orElse: () => ExpenseKind.standard,
    );
  }
}
