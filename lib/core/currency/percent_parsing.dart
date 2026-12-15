import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';

/// Parses a percentage string into hundredths of a percent (10000 = 100.00%).
Result<int> parsePercentHundredths(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return const Failure(ValidationFailure('Percentage is required.'));
  }
  if (trimmed.startsWith('-')) {
    return const Failure(ValidationFailure('Percentage cannot be negative.'));
  }

  final parts = trimmed.split('.');
  if (parts.length > 2) {
    return const Failure(ValidationFailure('Invalid percentage.'));
  }

  final wholeText = parts[0].isEmpty ? '0' : parts[0];
  if (!_isDigits(wholeText)) {
    return const Failure(ValidationFailure('Invalid percentage.'));
  }

  var fractionText = parts.length == 2 ? parts[1] : '';
  if (fractionText.isNotEmpty && !_isDigits(fractionText)) {
    return const Failure(ValidationFailure('Invalid percentage.'));
  }
  if (fractionText.length > 2) {
    return const Failure(
      ValidationFailure('Use at most 2 decimal places for percentages.'),
    );
  }
  fractionText = fractionText.padRight(2, '0');

  final whole = int.parse(wholeText);
  final fraction = int.parse(fractionText);
  return Success(whole * 100 + fraction);
}

String formatPercentHundredths(int hundredths) {
  final whole = hundredths ~/ 100;
  final fraction = hundredths % 100;
  if (fraction == 0) {
    return '$whole';
  }
  return '$whole.${fraction.toString().padLeft(2, '0')}';
}

bool _isDigits(String value) {
  if (value.isEmpty) return false;
  for (final code in value.codeUnits) {
    if (code < 48 || code > 57) return false;
  }
  return true;
}
