/// ISO-style currency metadata with explicit minor-unit scale.
final class CurrencyDefinition {
  const CurrencyDefinition({required this.code, required this.minorUnit})
    : assert(minorUnit >= 0, 'minorUnit must be non-negative');

  final String code;

  /// Number of digits after the decimal separator (e.g. 2 for BDT/USD, 0 for JPY, 3 for KWD).
  final int minorUnit;

  static const bdt = CurrencyDefinition(code: 'BDT', minorUnit: 2);
  static const usd = CurrencyDefinition(code: 'USD', minorUnit: 2);
  static const jpy = CurrencyDefinition(code: 'JPY', minorUnit: 0);
  static const kwd = CurrencyDefinition(code: 'KWD', minorUnit: 3);

  int get scaleFactor {
    var factor = 1;
    for (var i = 0; i < minorUnit; i++) {
      factor *= 10;
    }
    return factor;
  }

  @override
  bool operator ==(Object other) =>
      other is CurrencyDefinition &&
      other.code == code &&
      other.minorUnit == minorUnit;

  @override
  int get hashCode => Object.hash(code, minorUnit);

  @override
  String toString() => 'CurrencyDefinition($code, minorUnit=$minorUnit)';
}
