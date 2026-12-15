import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';

/// Money value in integer minor units. Never uses [double] for storage or math.
final class CurrencyAmount {
  const CurrencyAmount({required this.minorUnits, required this.currency});

  final int minorUnits;
  final CurrencyDefinition currency;

  String get currencyCode => currency.code;

  int get scale => currency.minorUnit;

  bool get isZero => minorUnits == 0;

  bool get isPositive => minorUnits > 0;

  bool get isNegative => minorUnits < 0;

  CurrencyAmount abs() =>
      CurrencyAmount(minorUnits: minorUnits.abs(), currency: currency);

  CurrencyAmount negate() =>
      CurrencyAmount(minorUnits: -minorUnits, currency: currency);

  Result<CurrencyAmount> plus(CurrencyAmount other) {
    final mismatch = _ensureSameCurrency(other);
    if (mismatch != null) {
      return Failure(mismatch);
    }
    return Success(
      CurrencyAmount(
        minorUnits: minorUnits + other.minorUnits,
        currency: currency,
      ),
    );
  }

  Result<CurrencyAmount> minus(CurrencyAmount other) {
    final mismatch = _ensureSameCurrency(other);
    if (mismatch != null) {
      return Failure(mismatch);
    }
    return Success(
      CurrencyAmount(
        minorUnits: minorUnits - other.minorUnits,
        currency: currency,
      ),
    );
  }

  /// Formats using ASCII digits and `.` as decimal separator (not locale-aware).
  /// Suitable for CSV and tests; UI should use locale formatting separately.
  String toNormalizedDecimalString() {
    if (scale == 0) {
      return minorUnits.toString();
    }

    final sign = minorUnits < 0 ? '-' : '';
    final absValue = minorUnits.abs();
    final factor = currency.scaleFactor;
    final whole = absValue ~/ factor;
    final fraction = absValue % factor;
    final fractionText = fraction.toString().padLeft(scale, '0');
    return '$sign$whole.$fractionText';
  }

  /// Parses a normalized decimal string (optional leading `-`, `.` separator).
  static Result<CurrencyAmount> parseNormalized({
    required String input,
    required CurrencyDefinition currency,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const Failure(ValidationFailure('Amount is required.'));
    }

    final negative = trimmed.startsWith('-');
    final raw = negative ? trimmed.substring(1) : trimmed;
    if (raw.isEmpty || raw.startsWith('-')) {
      return const Failure(ValidationFailure('Invalid amount format.'));
    }

    final parts = raw.split('.');
    if (parts.length > 2) {
      return const Failure(ValidationFailure('Invalid amount format.'));
    }

    final wholeText = parts[0].isEmpty ? '0' : parts[0];
    if (!_isDigits(wholeText)) {
      return const Failure(ValidationFailure('Invalid amount format.'));
    }

    var fractionText = parts.length == 2 ? parts[1] : '';
    if (fractionText.isNotEmpty && !_isDigits(fractionText)) {
      return const Failure(ValidationFailure('Invalid amount format.'));
    }

    if (fractionText.length > currency.minorUnit) {
      return Failure(
        ValidationFailure(
          'Amount has more than ${currency.minorUnit} decimal places.',
        ),
      );
    }

    fractionText = fractionText.padRight(currency.minorUnit, '0');
    final whole = int.parse(wholeText);
    final fraction = currency.minorUnit == 0 ? 0 : int.parse(fractionText);
    final minor = whole * currency.scaleFactor + fraction;
    return Success(
      CurrencyAmount(minorUnits: negative ? -minor : minor, currency: currency),
    );
  }

  ValidationFailure? _ensureSameCurrency(CurrencyAmount other) {
    if (other.currency != currency) {
      return ValidationFailure(
        'Currency mismatch: ${currency.code} vs ${other.currency.code}.',
      );
    }
    return null;
  }

  static bool _isDigits(String value) {
    if (value.isEmpty) {
      return false;
    }
    for (final code in value.codeUnits) {
      if (code < 48 || code > 57) {
        return false;
      }
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is CurrencyAmount &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() =>
      'CurrencyAmount(${toNormalizedDecimalString()} ${currency.code})';
}
