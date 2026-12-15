final class Participant {
  const Participant({
    required this.id,
    required this.tripId,
    required this.displayName,
    required this.createdAt,
    required this.updatedAt,
    this.colorKey,
    this.note,
  });

  final String id;
  final String tripId;
  final String displayName;
  final String? colorKey;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
}
