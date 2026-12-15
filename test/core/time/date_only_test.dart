import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/time/date_only.dart';

void main() {
  test('DateOnly round-trips ISO calendar dates', () {
    const date = DateOnly(2026, 12, 15);
    expect(date.toIso(), '2026-12-15');
    expect(DateOnly.parseIso('2026-12-15'), date);
  });
}
