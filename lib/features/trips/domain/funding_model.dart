/// How a trip funds shared costs. Chosen at create time; immutable afterward.
enum FundingModel {
  /// Members pay expense-by-expense (current default).
  payAsYouGo,

  /// Members deposit into a shared pot; expenses draw from the pot.
  commonFund,
}

extension FundingModelX on FundingModel {
  String get storageValue => name;

  static FundingModel fromStorage(String? value) {
    return FundingModel.values.firstWhere(
      (model) => model.name == value,
      orElse: () => FundingModel.payAsYouGo,
    );
  }
}
