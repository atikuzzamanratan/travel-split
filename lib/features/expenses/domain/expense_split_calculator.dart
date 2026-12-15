import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/currency/percent_parsing.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';

/// Pure split calculator. All money math uses integer minor units.
///
/// Percentage inputs use hundredths of a percent: `10000` == `100.00%`
/// (up to 2 decimal places of percentage precision).
final class ExpenseSplitCalculator {
  const ExpenseSplitCalculator();

  static const percentageScale = 10000; // 100.00%

  /// Equal split among [participantIds] in the given order.
  /// Remainder minor units go one-by-one to the earliest participants.
  Result<List<SplitAllocation>> splitEqual({
    required int totalMinor,
    required List<String> participantIds,
  }) {
    final validation = _validateTotalAndParticipants(
      totalMinor,
      participantIds,
    );
    if (validation != null) {
      return Failure(validation);
    }

    final n = participantIds.length;
    final base = totalMinor ~/ n;
    final remainder = totalMinor % n;

    final allocations = <SplitAllocation>[
      for (var i = 0; i < n; i++)
        SplitAllocation(
          participantId: participantIds[i],
          amountMinor: base + (i < remainder ? 1 : 0),
        ),
    ];

    return Success(_assertExactSum(allocations, totalMinor));
  }

  /// Exact amounts entered by the user; must sum to [totalMinor].
  /// Selected participants must have non-negative amounts; zeros are allowed.
  Result<List<SplitAllocation>> splitExact({
    required int totalMinor,
    required Map<String, int> amountsByParticipantId,
    String currencyCode = 'BDT',
    int minorUnit = 2,
  }) {
    if (totalMinor <= 0) {
      return const Failure(
        ValidationFailure('Expense amount must be greater than zero.'),
      );
    }
    if (amountsByParticipantId.isEmpty) {
      return const Failure(
        ValidationFailure('Select at least one participant.'),
      );
    }
    if (_hasDuplicateIds(amountsByParticipantId.keys)) {
      return const Failure(
        ValidationFailure('Duplicate participants are not allowed.'),
      );
    }

    for (final entry in amountsByParticipantId.entries) {
      if (entry.value < 0) {
        return Failure(
          ValidationFailure('Share cannot be negative.', field: entry.key),
        );
      }
    }

    final sum = amountsByParticipantId.values.fold<int>(0, (a, b) => a + b);
    if (sum != totalMinor) {
      final expected = formatMoney(
        minorUnits: totalMinor,
        currencyCode: currencyCode,
        minorUnit: minorUnit,
      );
      final got = formatMoney(
        minorUnits: sum,
        currencyCode: currencyCode,
        minorUnit: minorUnit,
      );
      return Failure(
        ValidationFailure(
          'Exact shares must sum to the expense total '
          '(expected $expected, got $got).',
        ),
      );
    }

    final allocations = [
      for (final entry in amountsByParticipantId.entries)
        SplitAllocation(participantId: entry.key, amountMinor: entry.value),
    ];
    return Success(allocations);
  }

  /// Percentage split. [percentHundredthsByParticipantId] values use
  /// hundredths of a percent and must sum exactly to [percentageScale].
  Result<List<SplitAllocation>> splitPercentage({
    required int totalMinor,
    required Map<String, int> percentHundredthsByParticipantId,
  }) {
    final ids = percentHundredthsByParticipantId.keys.toList(growable: false);
    final validation = _validateTotalAndParticipants(totalMinor, ids);
    if (validation != null) {
      return Failure(validation);
    }

    for (final entry in percentHundredthsByParticipantId.entries) {
      if (entry.value < 0) {
        return Failure(
          ValidationFailure('Percentage cannot be negative.', field: entry.key),
        );
      }
    }

    final percentSum = percentHundredthsByParticipantId.values.fold<int>(
      0,
      (a, b) => a + b,
    );
    if (percentSum != percentageScale) {
      final got = formatPercentHundredths(percentSum);
      return Failure(
        ValidationFailure(
          'Percentages must sum to 100.00% '
          '(expected 100.00%, got $got%).',
        ),
      );
    }

    return Success(
      _largestRemainderAllocate(
        totalMinor: totalMinor,
        participantIds: ids,
        numerators: [
          for (final id in ids) percentHundredthsByParticipantId[id]!,
        ],
        denominator: percentageScale,
      ),
    );
  }

  /// Weighted / shares split. Weights must be positive integers.
  Result<List<SplitAllocation>> splitWeighted({
    required int totalMinor,
    required Map<String, int> weightsByParticipantId,
  }) {
    final ids = weightsByParticipantId.keys.toList(growable: false);
    final validation = _validateTotalAndParticipants(totalMinor, ids);
    if (validation != null) {
      return Failure(validation);
    }

    for (final entry in weightsByParticipantId.entries) {
      if (entry.value <= 0) {
        return Failure(
          ValidationFailure(
            'Weight must be a positive integer.',
            field: entry.key,
          ),
        );
      }
    }

    final weightSum = weightsByParticipantId.values.fold<int>(
      0,
      (a, b) => a + b,
    );
    return Success(
      _largestRemainderAllocate(
        totalMinor: totalMinor,
        participantIds: ids,
        numerators: [for (final id in ids) weightsByParticipantId[id]!],
        denominator: weightSum,
      ),
    );
  }

  /// Largest-remainder allocation using integer math only.
  /// Tie-break: higher fractional remainder first, then earlier participant order.
  List<SplitAllocation> _largestRemainderAllocate({
    required int totalMinor,
    required List<String> participantIds,
    required List<int> numerators,
    required int denominator,
  }) {
    final floors = <int>[];
    final remainders = <int>[];

    for (var i = 0; i < participantIds.length; i++) {
      final product = totalMinor * numerators[i];
      floors.add(product ~/ denominator);
      remainders.add(product % denominator);
    }

    var assigned = floors.fold<int>(0, (a, b) => a + b);
    var leftover = totalMinor - assigned;

    final order = List<int>.generate(participantIds.length, (i) => i);
    order.sort((a, b) {
      final byRemainder = remainders[b].compareTo(remainders[a]);
      if (byRemainder != 0) {
        return byRemainder;
      }
      return a.compareTo(b);
    });

    final amounts = List<int>.from(floors);
    for (var i = 0; i < leftover; i++) {
      amounts[order[i]] += 1;
    }

    final allocations = [
      for (var i = 0; i < participantIds.length; i++)
        SplitAllocation(
          participantId: participantIds[i],
          amountMinor: amounts[i],
        ),
    ];
    return _assertExactSum(allocations, totalMinor);
  }

  ValidationFailure? _validateTotalAndParticipants(
    int totalMinor,
    List<String> participantIds,
  ) {
    if (totalMinor <= 0) {
      return const ValidationFailure(
        'Expense amount must be greater than zero.',
      );
    }
    if (participantIds.isEmpty) {
      return const ValidationFailure('Select at least one participant.');
    }
    if (_hasDuplicateIds(participantIds)) {
      return const ValidationFailure('Duplicate participants are not allowed.');
    }
    for (final id in participantIds) {
      if (id.trim().isEmpty) {
        return const ValidationFailure('Participant id is required.');
      }
    }
    return null;
  }

  bool _hasDuplicateIds(Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) {
        return true;
      }
    }
    return false;
  }

  List<SplitAllocation> _assertExactSum(
    List<SplitAllocation> allocations,
    int totalMinor,
  ) {
    final sum = allocations.fold<int>(0, (a, b) => a + b.amountMinor);
    assert(
      sum == totalMinor,
      'Allocation sum $sum must equal total $totalMinor',
    );
    return allocations;
  }
}
