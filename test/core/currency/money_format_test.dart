import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/currency_mark_position.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';

void main() {
  group('formatMoney', () {
    test('prefixes symbol by default', () {
      expect(
        formatMoney(
          minorUnits: 56000,
          currencyCode: 'BDT',
          minorUnit: 2,
        ),
        '৳560.00',
      );
    });

    test('suffixes symbol when requested', () {
      expect(
        formatMoney(
          minorUnits: 56000,
          currencyCode: 'BDT',
          minorUnit: 2,
          position: CurrencyMarkPosition.suffix,
        ),
        '560.00 ৳',
      );
    });

    test('falls back to code when symbol missing', () {
      expect(
        formatMoney(
          minorUnits: 1000,
          currencyCode: 'XYZ',
          minorUnit: 2,
          customCurrencies: const [
            CurrencyDefinition(code: 'XYZ', minorUnit: 2),
          ],
        ),
        'XYZ10.00',
      );
      expect(
        SupportedCurrencies.resolve(
          'XYZ',
          custom: const [CurrencyDefinition(code: 'XYZ', minorUnit: 2)],
        ).displayMark,
        'XYZ',
      );
    });

    test('uses custom symbol when provided', () {
      expect(
        formatMoney(
          minorUnits: 2500,
          currencyCode: 'NPR',
          minorUnit: 2,
          customCurrencies: const [
            CurrencyDefinition(code: 'NPR', minorUnit: 2, symbol: 'Rs'),
          ],
        ),
        'Rs25.00',
      );
    });
  });
}
