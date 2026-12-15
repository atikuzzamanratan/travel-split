import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/currency_mark_position.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';

String formatMinorUnits({
  required int minorUnits,
  required String currencyCode,
  required int minorUnit,
  List<CurrencyDefinition> customCurrencies = const [],
}) {
  final currency = SupportedCurrencies.resolve(
    currencyCode,
    custom: customCurrencies,
    minorUnitOverride: minorUnit,
  );
  return CurrencyAmount(
    minorUnits: minorUnits,
    currency: currency,
  ).toNormalizedDecimalString();
}

/// Formats money with the currency mark as prefix or suffix.
///
/// Uses [CurrencyDefinition.displayMark] (symbol, or code when symbol is empty).
String formatMoney({
  required int minorUnits,
  required String currencyCode,
  required int minorUnit,
  CurrencyMarkPosition position = CurrencyMarkPosition.prefix,
  List<CurrencyDefinition> customCurrencies = const [],
  String? symbolOverride,
}) {
  final currency = SupportedCurrencies.resolve(
    currencyCode,
    custom: customCurrencies,
    minorUnitOverride: minorUnit,
    symbolOverride: symbolOverride,
  );
  final amount = CurrencyAmount(
    minorUnits: minorUnits,
    currency: currency,
  ).toNormalizedDecimalString();
  final mark = currency.displayMark;

  final negative = amount.startsWith('-');
  final absAmount = negative ? amount.substring(1) : amount;
  final formatted = switch (position) {
    CurrencyMarkPosition.prefix => '$mark$absAmount',
    CurrencyMarkPosition.suffix => '$absAmount $mark',
  };
  return negative ? '-$formatted' : formatted;
}
