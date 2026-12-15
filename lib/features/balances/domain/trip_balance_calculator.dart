import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';

/// Computes paid / share / settlement / net balances from source records.
final class TripBalanceCalculator {
  const TripBalanceCalculator();

  Result<TripBalanceSummary> calculate({
    required List<String> participantIds,
    required List<ExpenseInput> expenses,
    required List<SettlementInput> settlements,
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

    for (final expense in expenses) {
      if (expense.amountMinor <= 0) {
        return Failure(
          ValidationFailure(
            'Expense amount must be greater than zero.',
            field: expense.id,
          ),
        );
      }
      if (!known.contains(expense.payerParticipantId)) {
        return Failure(
          ValidationFailure(
            'Payer must be a trip participant.',
            field: expense.id,
          ),
        );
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

      paid[expense.payerParticipantId] =
          paid[expense.payerParticipantId]! + expense.amountMinor;
      totalExpenses += expense.amountMinor;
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
          paidMinor: paid[id]!,
          shareMinor: share[id]!,
          settlementSentMinor: sent[id]!,
          settlementReceivedMinor: received[id]!,
          // Worked-example-correct formula (see ParticipantBalance.netMinor).
          netMinor: paid[id]! - share[id]! + sent[id]! - received[id]!,
        ),
    ];

    final summary = TripBalanceSummary(
      balances: balances,
      totalExpensesMinor: totalExpenses,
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
}
