/// Immutable expense snapshot used for balance calculation.
final class ExpenseInput {
  const ExpenseInput({
    required this.id,
    required this.amountMinor,
    required this.allocations,
    this.payerParticipantId,
  });

  final String id;

  /// Null when the expense is paid from a common fund.
  final String? payerParticipantId;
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

/// Member deposit into a common fund (credits `paid` / deposited).
final class DepositInput {
  const DepositInput({
    required this.id,
    required this.participantId,
    required this.amountMinor,
  });

  final String id;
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
    this.unusedFundCreditMinor = 0,
  });

  final String participantId;

  /// Pay-as-you-go: amount paid. Common fund: gross amount deposited.
  final int paidMinor;
  final int shareMinor;
  final int settlementSentMinor;
  final int settlementReceivedMinor;

  /// Common fund only: this member's share of money still sitting in the pot
  /// (unused deposit credit). Zero for pay-as-you-go.
  final int unusedFundCreditMinor;

  /// Common fund:
  /// `deposited - unusedFundCredit - share + sent - received`.
  /// Pay-as-you-go: `paid - share + sent - received`.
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
      other.unusedFundCreditMinor == unusedFundCreditMinor &&
      other.netMinor == netMinor;

  @override
  int get hashCode => Object.hash(
    participantId,
    paidMinor,
    shareMinor,
    settlementSentMinor,
    settlementReceivedMinor,
    unusedFundCreditMinor,
    netMinor,
  );
}

final class TripBalanceSummary {
  const TripBalanceSummary({
    required this.balances,
    required this.totalExpensesMinor,
    this.totalDepositedMinor = 0,
  });

  final List<ParticipantBalance> balances;
  final int totalExpensesMinor;
  final int totalDepositedMinor;

  /// Common-fund pot remaining; meaningful when deposits are used.
  int get potRemainingMinor => totalDepositedMinor - totalExpensesMinor;

  int get netSum =>
      balances.fold<int>(0, (sum, balance) => sum + balance.netMinor);
}
