/// One participant's share of an expense in minor units.
final class SplitAllocation {
  const SplitAllocation({
    required this.participantId,
    required this.amountMinor,
  });

  final String participantId;
  final int amountMinor;

  @override
  bool operator ==(Object other) =>
      other is SplitAllocation &&
      other.participantId == participantId &&
      other.amountMinor == amountMinor;

  @override
  int get hashCode => Object.hash(participantId, amountMinor);

  @override
  String toString() =>
      'SplitAllocation(participantId: $participantId, amountMinor: $amountMinor)';
}
