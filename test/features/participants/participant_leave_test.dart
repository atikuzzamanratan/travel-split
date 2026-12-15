import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';

void main() {
  final created = DateTime.utc(2026, 1, 1);

  Participant member({DateOnly? leftOn}) {
    return Participant(
      id: 'p1',
      tripId: 't1',
      displayName: 'Alex',
      leftOn: leftOn,
      createdAt: created,
      updatedAt: created,
    );
  }

  test('active member is included on any expense date', () {
    final p = member();
    expect(p.wasActiveOn(const DateOnly(2026, 12, 1)), isTrue);
    expect(p.hasLeft, isFalse);
  });

  test('left member only shares expenses on or before leave date', () {
    final p = member(leftOn: const DateOnly(2026, 12, 10));
    expect(p.hasLeft, isTrue);
    expect(p.wasActiveOn(const DateOnly(2026, 12, 10)), isTrue);
    expect(p.wasActiveOn(const DateOnly(2026, 12, 9)), isTrue);
    expect(p.wasActiveOn(const DateOnly(2026, 12, 11)), isFalse);
  });

  test('rejoin clears leave date', () {
    final p = member(leftOn: const DateOnly(2026, 12, 10))
        .copyWith(clearLeftOn: true);
    expect(p.leftOn, isNull);
    expect(p.wasActiveOn(const DateOnly(2026, 12, 20)), isTrue);
  });
}
