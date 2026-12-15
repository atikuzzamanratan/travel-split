import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';

void main() {
  group('Result', () {
    test('Success exposes value and folds to onSuccess', () {
      const result = Success<int>(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);
      expect(
        result.fold(onSuccess: (v) => 'ok:$v', onFailure: (_) => 'fail'),
        'ok:42',
      );
    });

    test('Failure exposes failure and folds to onFailure', () {
      const failure = ValidationFailure('bad', field: 'amount');
      const result = Failure<int>(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(failure));
      expect(
        result.fold(onSuccess: (_) => 'ok', onFailure: (f) => f.message),
        'bad',
      );
    });
  });
}
