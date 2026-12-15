import 'package:travelsplit/core/currency/currency_definition.dart';

/// Built-in currencies plus helpers to resolve customs / unknown codes.
abstract final class SupportedCurrencies {
  static const all = <CurrencyDefinition>[
    CurrencyDefinition.bdt,
    CurrencyDefinition.usd,
    CurrencyDefinition.eur,
    CurrencyDefinition.gbp,
    CurrencyDefinition.inr,
    CurrencyDefinition.jpy,
    CurrencyDefinition.kwd,
  ];

  static CurrencyDefinition? builtinByCode(String code) {
    final upper = code.toUpperCase();
    for (final currency in all) {
      if (currency.code == upper) return currency;
    }
    return null;
  }

  /// Resolve built-in → custom → fallback (code as mark, 2 dp).
  static CurrencyDefinition resolve(
    String code, {
    List<CurrencyDefinition> custom = const [],
    String? symbolOverride,
    int? minorUnitOverride,
  }) {
    final upper = code.toUpperCase();
    final builtin = builtinByCode(upper);
    CurrencyDefinition? customMatch;
    for (final currency in custom) {
      if (currency.code.toUpperCase() == upper) {
        customMatch = currency;
        break;
      }
    }

    final base =
        builtin ??
        customMatch ??
        CurrencyDefinition(code: upper, minorUnit: 2, symbol: '');

    return CurrencyDefinition(
      code: upper,
      minorUnit: minorUnitOverride ?? base.minorUnit,
      symbol: symbolOverride ?? base.symbol,
    );
  }

  static CurrencyDefinition byCode(String code) => resolve(code);

  static String displayMarkFor(
    String code, {
    List<CurrencyDefinition> custom = const [],
  }) => resolve(code, custom: custom).displayMark;

  static String symbolFor(String code) => byCode(code).displayMark;
}
