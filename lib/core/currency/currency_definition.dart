/// ISO-style currency metadata with explicit minor-unit scale.
final class CurrencyDefinition {
  const CurrencyDefinition({
    required this.code,
    required this.minorUnit,
    this.symbol = '',
  }) : assert(minorUnit >= 0, 'minorUnit must be non-negative');

  final String code;

  /// Optional display symbol. When empty, [displayMark] falls back to [code].
  final String symbol;

  /// Number of digits after the decimal separator (e.g. 2 for BDT/USD, 0 for JPY, 3 for KWD).
  final int minorUnit;

  /// Symbol if set, otherwise the currency code.
  String get displayMark {
    final trimmed = symbol.trim();
    return trimmed.isEmpty ? code : trimmed;
  }

  bool get hasSymbol => symbol.trim().isNotEmpty;

  static const bdt = CurrencyDefinition(code: 'BDT', minorUnit: 2, symbol: '৳');
  static const usd = CurrencyDefinition(code: 'USD', minorUnit: 2, symbol: '\$');
  static const eur = CurrencyDefinition(code: 'EUR', minorUnit: 2, symbol: '€');
  static const gbp = CurrencyDefinition(code: 'GBP', minorUnit: 2, symbol: '£');
  static const inr = CurrencyDefinition(code: 'INR', minorUnit: 2, symbol: '₹');
  static const jpy = CurrencyDefinition(code: 'JPY', minorUnit: 0, symbol: '¥');
  static const kwd = CurrencyDefinition(code: 'KWD', minorUnit: 3, symbol: 'د.ك');

  int get scaleFactor {
    var factor = 1;
    for (var i = 0; i < minorUnit; i++) {
      factor *= 10;
    }
    return factor;
  }

  CurrencyDefinition copyWith({
    String? code,
    int? minorUnit,
    String? symbol,
  }) {
    return CurrencyDefinition(
      code: code ?? this.code,
      minorUnit: minorUnit ?? this.minorUnit,
      symbol: symbol ?? this.symbol,
    );
  }

  Map<String, Object?> toJson() => {
    'code': code,
    'minorUnit': minorUnit,
    'symbol': symbol,
  };

  static CurrencyDefinition fromJson(Map<String, Object?> json) {
    return CurrencyDefinition(
      code: (json['code'] as String? ?? '').toUpperCase(),
      minorUnit: (json['minorUnit'] as num?)?.toInt() ?? 2,
      symbol: json['symbol'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CurrencyDefinition &&
      other.code == code &&
      other.minorUnit == minorUnit &&
      other.symbol == symbol;

  @override
  int get hashCode => Object.hash(code, minorUnit, symbol);

  @override
  String toString() =>
      'CurrencyDefinition($code, symbol=$symbol, minorUnit=$minorUnit)';
}
