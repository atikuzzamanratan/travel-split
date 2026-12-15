import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';

/// Greedy settlement suggestions with deterministic participant order.
final class SettlementSuggestionCalculator {
  const SettlementSuggestionCalculator();

  /// [balances] should be in participant creation / stable order.
  Result<List<SettlementSuggestion>> suggest(
    List<ParticipantBalance> balances,
  ) {
    final netSum = balances.fold<int>(0, (sum, b) => sum + b.netMinor);
    if (netSum != 0) {
      return const Failure(
        ValidationFailure('Net balances must sum to zero before suggesting.'),
      );
    }

    final debtors = <_MutableBalance>[];
    final creditors = <_MutableBalance>[];

    for (final balance in balances) {
      if (balance.netMinor < 0) {
        debtors.add(_MutableBalance(balance.participantId, -balance.netMinor));
      } else if (balance.netMinor > 0) {
        creditors.add(_MutableBalance(balance.participantId, balance.netMinor));
      }
    }

    final suggestions = <SettlementSuggestion>[];
    var debtorIndex = 0;
    var creditorIndex = 0;

    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final debtor = debtors[debtorIndex];
      final creditor = creditors[creditorIndex];
      final transfer = debtor.remaining < creditor.remaining
          ? debtor.remaining
          : creditor.remaining;

      if (transfer > 0) {
        suggestions.add(
          SettlementSuggestion(
            fromParticipantId: debtor.participantId,
            toParticipantId: creditor.participantId,
            amountMinor: transfer,
          ),
        );
        debtor.remaining -= transfer;
        creditor.remaining -= transfer;
      }

      if (debtor.remaining == 0) {
        debtorIndex++;
      }
      if (creditor.remaining == 0) {
        creditorIndex++;
      }
    }

    return Success(List.unmodifiable(suggestions));
  }
}

final class _MutableBalance {
  _MutableBalance(this.participantId, this.remaining);

  final String participantId;
  int remaining;
}
