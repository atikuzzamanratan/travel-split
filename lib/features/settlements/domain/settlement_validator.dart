import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';

/// Validates manual settlement recording rules (D-05: no over-settlement).
final class SettlementValidator {
  const SettlementValidator();

  Result<void> validate({
    required List<ParticipantBalance> balances,
    required String fromParticipantId,
    required String toParticipantId,
    required int amountMinor,
  }) {
    if (amountMinor <= 0) {
      return const Failure(
        ValidationFailure('Settlement amount must be greater than zero.'),
      );
    }
    if (fromParticipantId == toParticipantId) {
      return const Failure(
        ValidationFailure('Settlement sender and receiver must differ.'),
      );
    }

    ParticipantBalance? from;
    ParticipantBalance? to;
    for (final balance in balances) {
      if (balance.participantId == fromParticipantId) {
        from = balance;
      }
      if (balance.participantId == toParticipantId) {
        to = balance;
      }
    }

    if (from == null || to == null) {
      return const Failure(
        ValidationFailure('Settlement participants must belong to the trip.'),
      );
    }

    final maxSendable = from.netMinor < 0 ? -from.netMinor : 0;
    if (amountMinor > maxSendable) {
      return Failure(
        ValidationFailure(
          'Settlement exceeds the sender\'s outstanding debt '
          '(max $maxSendable minor units).',
        ),
      );
    }

    return const Success(null);
  }
}
