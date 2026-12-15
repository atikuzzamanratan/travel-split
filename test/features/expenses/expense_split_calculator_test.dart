import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/expenses/domain/expense_split_calculator.dart';

void main() {
  const calculator = ExpenseSplitCalculator();

  group('equal split', () {
    test('exact division', () {
      final result = calculator.splitEqual(
        totalMinor: 90000,
        participantIds: ['A', 'B', 'C'],
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.map((a) => a.amountMinor).toList(), [
        30000,
        30000,
        30000,
      ]);
    });

    test('remainder goes to earliest participants', () {
      final result = calculator.splitEqual(
        totalMinor: 1001,
        participantIds: ['A', 'B', 'C'],
      );

      expect(result.valueOrNull!.map((a) => a.amountMinor).toList(), [
        334,
        334,
        333,
      ]);
      expect(
        result.valueOrNull!.fold<int>(0, (s, a) => s + a.amountMinor),
        1001,
      );
    });

    test('rejects empty participants and non-positive total', () {
      expect(
        calculator.splitEqual(totalMinor: 100, participantIds: []).isFailure,
        isTrue,
      );
      expect(
        calculator.splitEqual(totalMinor: 0, participantIds: ['A']).isFailure,
        isTrue,
      );
    });
  });

  group('exact split', () {
    test('accepts exact total', () {
      final result = calculator.splitExact(
        totalMinor: 1000,
        amountsByParticipantId: {'A': 400, 'B': 600},
      );

      expect(result.isSuccess, isTrue);
    });

    test('rejects under and over total', () {
      expect(
        calculator
            .splitExact(
              totalMinor: 1000,
              amountsByParticipantId: {'A': 400, 'B': 500},
            )
            .isFailure,
        isTrue,
      );
      expect(
        calculator
            .splitExact(
              totalMinor: 1000,
              amountsByParticipantId: {'A': 400, 'B': 700},
            )
            .isFailure,
        isTrue,
      );
    });

    test('mismatch message uses decimal money amounts', () {
      final failure = calculator
          .splitExact(
            totalMinor: 120000,
            amountsByParticipantId: {'A': 75000, 'B': 250000},
            currencyCode: 'BDT',
            minorUnit: 2,
          )
          .failureOrNull!;

      expect(failure.message, contains('৳1200.00'));
      expect(failure.message, contains('৳3250.00'));
      expect(failure.message, isNot(contains('120000')));
      expect(failure.message, isNot(contains('325000')));
    });

    test('rejects negative shares', () {
      expect(
        calculator
            .splitExact(
              totalMinor: 100,
              amountsByParticipantId: {'A': -1, 'B': 101},
            )
            .isFailure,
        isTrue,
      );
    });
  });

  group('percentage split', () {
    test('exact percentages without remainder', () {
      final result = calculator.splitPercentage(
        totalMinor: 10000,
        percentHundredthsByParticipantId: {
          'A': 5000, // 50.00%
          'B': 5000,
        },
      );

      expect(result.valueOrNull!.map((a) => a.amountMinor).toList(), [
        5000,
        5000,
      ]);
    });

    test('distributes residual minor units deterministically', () {
      // 1001 among 3 at ~33.33/33.33/33.34
      final result = calculator.splitPercentage(
        totalMinor: 1001,
        percentHundredthsByParticipantId: {'A': 3333, 'B': 3333, 'C': 3334},
      );

      final amounts = {
        for (final a in result.valueOrNull!) a.participantId: a.amountMinor,
      };
      expect(amounts.values.fold<int>(0, (s, v) => s + v), 1001);
      expect(amounts['C'], greaterThanOrEqualTo(amounts['A']!));
    });

    test('rejects percentages not summing to 100.00%', () {
      expect(
        calculator
            .splitPercentage(
              totalMinor: 1000,
              percentHundredthsByParticipantId: {'A': 4000, 'B': 4000},
            )
            .isFailure,
        isTrue,
      );
    });
  });

  group('weighted split', () {
    test('simple 2:1 weights', () {
      final result = calculator.splitWeighted(
        totalMinor: 900,
        weightsByParticipantId: {'A': 2, 'B': 1},
      );

      expect(result.valueOrNull!.map((a) => a.amountMinor).toList(), [
        600,
        300,
      ]);
    });

    test('tie remainders prefer earlier participant order', () {
      // T=100, weights 1,1,1 → floors 33 each, leftover 1 → first by tie order
      final result = calculator.splitWeighted(
        totalMinor: 100,
        weightsByParticipantId: {'A': 1, 'B': 1, 'C': 1},
      );

      expect(result.valueOrNull!.map((a) => a.amountMinor).toList(), [
        34,
        33,
        33,
      ]);
    });

    test('rejects non-positive weights', () {
      expect(
        calculator
            .splitWeighted(
              totalMinor: 100,
              weightsByParticipantId: {'A': 0, 'B': 1},
            )
            .isFailure,
        isTrue,
      );
    });
  });
}
