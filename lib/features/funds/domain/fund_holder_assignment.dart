/// One stretch of time a participant was (or is) the common-fund holder.
final class FundHolderAssignment {
  const FundHolderAssignment({
    required this.id,
    required this.tripId,
    required this.holderParticipantId,
    required this.startedAt,
    this.previousHolderParticipantId,
    this.note,
  });

  final String id;
  final String tripId;
  final String holderParticipantId;
  final String? previousHolderParticipantId;
  final DateTime startedAt;
  final String? note;
}
