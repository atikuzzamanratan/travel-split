import 'package:travelsplit/core/currency/currency_definition.dart';

/// Currencies offered when creating/editing a trip in MVP.
abstract final class SupportedCurrencies {
  static const all = <CurrencyDefinition>[
    CurrencyDefinition.bdt,
    CurrencyDefinition.usd,
    CurrencyDefinition(code: 'EUR', minorUnit: 2),
    CurrencyDefinition(code: 'GBP', minorUnit: 2),
    CurrencyDefinition(code: 'INR', minorUnit: 2),
    CurrencyDefinition.jpy,
    CurrencyDefinition.kwd,
  ];

  static CurrencyDefinition byCode(String code) {
    return all.firstWhere(
      (c) => c.code == code,
      orElse: () => CurrencyDefinition(code: code, minorUnit: 2),
    );
  }
}
