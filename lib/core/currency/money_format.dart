import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';

String formatMinorUnits({
  required int minorUnits,
  required String currencyCode,
  required int minorUnit,
}) {
  return CurrencyAmount(
    minorUnits: minorUnits,
    currency: CurrencyDefinition(code: currencyCode, minorUnit: minorUnit),
  ).toNormalizedDecimalString();
}
