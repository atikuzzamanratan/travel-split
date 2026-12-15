import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';

/// Computes paid / share / settlement / net balances from source records.
final class TripBalanceCalculator {
  const TripBalanceCalculator();

  Result<TripBalanceSummary> calculate({
    required List<String> participantIds,
    required List<ExpenseInput> expenses,
    required List<SettlementInput> settlements,
    FundingModel fundingModel = FundingModel.payAsYouGo,
    List<DepositInput> deposits = const [],
  }) {
    if (_hasDuplicateIds(participantIds)) {
      return const Failure(
        ValidationFailure('Duplicate participants are not allowed.'),
      );
    }

    final known = participantIds.toSet();
    final paid = {for (final id in participantIds) id: 0};
    final share = {for (final id in participantIds) id: 0};
    final sent = {for (final id in participantIds) id: 0};
    final received = {for (final id in participantIds) id: 0};

    var totalExpenses = 0;
    var totalDeposited = 0;

    final isCommonFund = fundingModel == FundingModel.commonFund;

    if (isCommonFund) {
      for (final deposit in deposits) {
        if (deposit.amountMinor <= 0) {
          return Failure(
            ValidationFailure(
              'Deposit amount must be greater than zero.',
              field: deposit.id,
            ),
          );
        }
        if (!known.contains(deposit.participantId)) {
          return Failure(
            ValidationFailure(
              'Deposit participant must belong to the trip.',
              field: deposit.id,
            ),
          );
        }
        paid[deposit.participantId] =
            paid[deposit.participantId]! + deposit.amountMinor;
        totalDeposited += deposit.amountMinor;
      }
    } else if (deposits.isNotEmpty) {
      return const Failure(
        ValidationFailure(
          'Fund deposits are only valid for common-fund trips.',
        ),
      );
    }

    for (final expense in expenses) {
      if (expense.amountMinor <= 0) {
        return Failure(
          ValidationFailure(
            'Expense amount must be greater than zero.',
            field: expense.id,
          ),
        );
      }

      if (isCommonFund) {
        if (expense.payerParticipantId != null) {
          return Failure(
            ValidationFailure(
              'Common-fund expenses must not have an individual payer.',
              field: expense.id,
            ),
          );
        }
      } else {
        final payer = expense.payerParticipantId;
        if (payer == null || !known.contains(payer)) {
          return Failure(
            ValidationFailure(
              'Payer must be a trip participant.',
              field: expense.id,
            ),
          );
        }
      }

      final allocationSum = expense.allocations.fold<int>(
        0,
        (sum, allocation) => sum + allocation.amountMinor,
      );
      if (allocationSum != expense.amountMinor) {
        return Failure(
          ValidationFailure(
            'Expense allocations must equal the expense total.',
            field: expense.id,
          ),
        );
      }

      for (final allocation in expense.allocations) {
        if (allocation.amountMinor < 0) {
          return Failure(
            ValidationFailure(
              'Allocation cannot be negative.',
              field: expense.id,
            ),
          );
        }
        if (!known.contains(allocation.participantId)) {
          return Failure(
            ValidationFailure(
              'Allocation participant must belong to the trip.',
              field: expense.id,
            ),
          );
        }
        share[allocation.participantId] =
            share[allocation.participantId]! + allocation.amountMinor;
      }

      if (!isCommonFund) {
        final payer = expense.payerParticipantId!;
        paid[payer] = paid[payer]! + expense.amountMinor;
      }
      totalExpenses += expense.amountMinor;
    }

    // Unused pot credit attributed only into net (display paid stays gross).
    final potReturn = {for (final id in participantIds) id: 0};

    if (isCommonFund) {
      // Leftover pot (or deficit) must be attributed so sum(net) == 0.
      final potDelta = totalDeposited - totalExpenses;
      if (potDelta > 0 && totalDeposited > 0) {
        // Credit leftover to depositors in proportion to deposits.
        final returns = _allocateProportionally(
          total: potDelta,
          weights: {
            for (final id in participantIds)
              if (paid[id]! > 0) id: paid[id]!,
          },
          orderedIds: participantIds,
        );
        for (final entry in returns.entries) {
          potReturn[entry.key] = entry.value;
        }
      } else if (potDelta < 0) {
        // Overspent pot: assign deficit as extra share by existing shares,
        // or equally among all participants if nobody has a share yet.
        final deficit = -potDelta;
        final weightSource = share.values.any((v) => v > 0)
            ? {
                for (final id in participantIds)
                  if (share[id]! > 0) id: share[id]!,
              }
            : {for (final id in participantIds) id: 1};
        final extras = _allocateProportionally(
          total: deficit,
          weights: weightSource,
          orderedIds: participantIds,
        );
        for (final entry in extras.entries) {
          share[entry.key] = share[entry.key]! + entry.value;
        }
      }
    }

    for (final settlement in settlements) {
      if (settlement.amountMinor <= 0) {
        return Failure(
          ValidationFailure(
            'Settlement amount must be greater than zero.',
            field: settlement.id,
          ),
        );
      }
      if (settlement.fromParticipantId == settlement.toParticipantId) {
        return Failure(
          ValidationFailure(
            'Settlement sender and receiver must differ.',
            field: settlement.id,
          ),
        );
      }
      if (!known.contains(settlement.fromParticipantId) ||
          !known.contains(settlement.toParticipantId)) {
        return Failure(
          ValidationFailure(
            'Settlement participants must belong to the trip.',
            field: settlement.id,
          ),
        );
      }

      sent[settlement.fromParticipantId] =
          sent[settlement.fromParticipantId]! + settlement.amountMinor;
      received[settlement.toParticipantId] =
          received[settlement.toParticipantId]! + settlement.amountMinor;
    }

    final balances = [
      for (final id in participantIds)
        ParticipantBalance(
          participantId: id,
          // Gross paid / deposited (before unused-pot credit).
          paidMinor: paid[id]!,
          shareMinor: share[id]!,
          settlementSentMinor: sent[id]!,
          settlementReceivedMinor: received[id]!,
          unusedFundCreditMinor: potReturn[id]!,
          netMinor: paid[id]! -
              potReturn[id]! -
              share[id]! +
              sent[id]! -
              received[id]!,
        ),
    ];

    final summary = TripBalanceSummary(
      balances: balances,
      totalExpensesMinor: totalExpenses,
      totalDepositedMinor: totalDeposited,
    );

    assert(
      summary.netSum == 0,
      'Net balance sum must be zero, got ${summary.netSum}',
    );

    return Success(summary);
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

  /// Largest-remainder proportional allocation of [total] by [weights].
  Map<String, int> _allocateProportionally({
    required int total,
    required Map<String, int> weights,
    required List<String> orderedIds,
  }) {
    if (total <= 0 || weights.isEmpty) {
      return {for (final id in orderedIds) id: 0};
    }
    final weightSum = weights.values.fold<int>(0, (s, w) => s + w);
    if (weightSum <= 0) {
      return {for (final id in orderedIds) id: 0};
    }

    final floors = <String, int>{};
    final remainders = <String, double>{};
    var assigned = 0;
    for (final id in orderedIds) {
      final weight = weights[id] ?? 0;
      if (weight <= 0) {
        floors[id] = 0;
        remainders[id] = 0;
        continue;
      }
      final exact = total * weight / weightSum;
      final floor = exact.floor();
      floors[id] = floor;
      remainders[id] = exact - floor;
      assigned += floor;
    }

    var leftover = total - assigned;
    final byRemainder = [
      for (final id in orderedIds)
        if ((weights[id] ?? 0) > 0) id,
    ]..sort((a, b) {
        final cmp = remainders[b]!.compareTo(remainders[a]!);
        if (cmp != 0) return cmp;
        return orderedIds.indexOf(a).compareTo(orderedIds.indexOf(b));
      });

    for (final id in byRemainder) {
      if (leftover <= 0) break;
      floors[id] = floors[id]! + 1;
      leftover--;
    }

    return {
      for (final id in orderedIds) id: floors[id] ?? 0,
    };
  }
}
