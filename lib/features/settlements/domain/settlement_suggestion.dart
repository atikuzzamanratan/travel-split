/// Advisory transfer suggestion. Never persisted automatically.
final class SettlementSuggestion {
  const SettlementSuggestion({
    required this.fromParticipantId,
    required this.toParticipantId,
    required this.amountMinor,
  });

  final String fromParticipantId;
  final String toParticipantId;
  final int amountMinor;

  @override
  bool operator ==(Object other) =>
      other is SettlementSuggestion &&
      other.fromParticipantId == fromParticipantId &&
      other.toParticipantId == toParticipantId &&
      other.amountMinor == amountMinor;

  @override
  int get hashCode =>
      Object.hash(fromParticipantId, toParticipantId, amountMinor);

  @override
  String toString() =>
      'SettlementSuggestion($fromParticipantId -> $toParticipantId: $amountMinor)';
}
