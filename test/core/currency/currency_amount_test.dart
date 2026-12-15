import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';

void main() {
  group('CurrencyAmount', () {
    test('parses and formats two-decimal currency', () {
      final parsed = CurrencyAmount.parseNormalized(
        input: '12.34',
        currency: CurrencyDefinition.bdt,
      );

      expect(parsed.isSuccess, isTrue);
      expect(parsed.valueOrNull!.minorUnits, 1234);
      expect(parsed.valueOrNull!.toNormalizedDecimalString(), '12.34');
    });

    test('parses zero-decimal currency', () {
      final parsed = CurrencyAmount.parseNormalized(
        input: '1500',
        currency: CurrencyDefinition.jpy,
      );

      expect(parsed.valueOrNull!.minorUnits, 1500);
      expect(parsed.valueOrNull!.toNormalizedDecimalString(), '1500');
    });

    test('parses three-decimal currency', () {
      final parsed = CurrencyAmount.parseNormalized(
        input: '1.250',
        currency: CurrencyDefinition.kwd,
      );

      expect(parsed.valueOrNull!.minorUnits, 1250);
      expect(parsed.valueOrNull!.toNormalizedDecimalString(), '1.250');
    });

    test('rejects excessive fraction digits', () {
      final parsed = CurrencyAmount.parseNormalized(
        input: '1.234',
        currency: CurrencyDefinition.bdt,
      );

      expect(parsed.isFailure, isTrue);
    });

    test('adds and subtracts same currency', () {
      const a = CurrencyAmount(
        minorUnits: 1000,
        currency: CurrencyDefinition.bdt,
      );
      const b = CurrencyAmount(
        minorUnits: 250,
        currency: CurrencyDefinition.bdt,
      );

      expect(a.plus(b).valueOrNull!.minorUnits, 1250);
      expect(a.minus(b).valueOrNull!.minorUnits, 750);
    });

    test('rejects cross-currency arithmetic', () {
      const a = CurrencyAmount(
        minorUnits: 100,
        currency: CurrencyDefinition.bdt,
      );
      const b = CurrencyAmount(
        minorUnits: 100,
        currency: CurrencyDefinition.usd,
      );

      expect(a.plus(b).isFailure, isTrue);
    });
  });
}
