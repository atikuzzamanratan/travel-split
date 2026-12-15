import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/currency/percent_parsing.dart';

void main() {
  test('parses percentages into hundredths', () {
    expect(parsePercentHundredths('100').valueOrNull, 10000);
    expect(parsePercentHundredths('33.33').valueOrNull, 3333);
    expect(parsePercentHundredths('50.5').valueOrNull, 5050);
    expect(formatPercentHundredths(3333), '33.33');
  });
}
