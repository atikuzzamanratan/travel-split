/// Where the currency symbol or code is placed relative to the amount.
enum CurrencyMarkPosition { prefix, suffix }

extension CurrencyMarkPositionX on CurrencyMarkPosition {
  String get storageValue => name;

  static CurrencyMarkPosition fromStorage(String? value) {
    return CurrencyMarkPosition.values.firstWhere(
      (position) => position.name == value,
      orElse: () => CurrencyMarkPosition.prefix,
    );
  }
}
