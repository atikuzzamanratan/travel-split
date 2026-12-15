/// Immutable expense snapshot used for balance calculation.
final class ExpenseInput {
  const ExpenseInput({
    required this.id,
    required this.payerParticipantId,
    required this.amountMinor,
    required this.allocations,
  });

  final String id;
  final String payerParticipantId;
  final int amountMinor;
  final List<AllocationInput> allocations;
}

final class AllocationInput {
  const AllocationInput({
    required this.participantId,
    required this.amountMinor,
  });

  final String participantId;
  final int amountMinor;
}

/// Immutable settlement snapshot used for balance calculation.
final class SettlementInput {
  const SettlementInput({
    required this.id,
    required this.fromParticipantId,
    required this.toParticipantId,
    required this.amountMinor,
  });

  final String id;
  final String fromParticipantId;
  final String toParticipantId;
  final int amountMinor;
}

/// Per-participant paid / share / settlement / net totals in minor units.
final class ParticipantBalance {
  const ParticipantBalance({
    required this.participantId,
    required this.paidMinor,
    required this.shareMinor,
    required this.settlementSentMinor,
    required this.settlementReceivedMinor,
    required this.netMinor,
  });

  final String participantId;
  final int paidMinor;
  final int shareMinor;
  final int settlementSentMinor;
  final int settlementReceivedMinor;

  /// `paid - share + settlementSent - settlementReceived` (CALCULATIONS.md / C-01).
  final int netMinor;

  bool get shouldReceive => netMinor > 0;

  bool get owes => netMinor < 0;

  bool get isSettled => netMinor == 0;

  @override
  bool operator ==(Object other) =>
      other is ParticipantBalance &&
      other.participantId == participantId &&
      other.paidMinor == paidMinor &&
      other.shareMinor == shareMinor &&
      other.settlementSentMinor == settlementSentMinor &&
      other.settlementReceivedMinor == settlementReceivedMinor &&
      other.netMinor == netMinor;

  @override
  int get hashCode => Object.hash(
    participantId,
    paidMinor,
    shareMinor,
    settlementSentMinor,
    settlementReceivedMinor,
    netMinor,
  );
}

final class TripBalanceSummary {
  const TripBalanceSummary({
    required this.balances,
    required this.totalExpensesMinor,
  });

  final List<ParticipantBalance> balances;
  final int totalExpensesMinor;

  int get netSum =>
      balances.fold<int>(0, (sum, balance) => sum + balance.netMinor);
}
