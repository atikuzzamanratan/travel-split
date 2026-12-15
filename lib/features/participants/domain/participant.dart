import 'package:travelsplit/core/time/date_only.dart';

final class Participant {
  const Participant({
    required this.id,
    required this.tripId,
    required this.displayName,
    required this.createdAt,
    required this.updatedAt,
    this.colorKey,
    this.note,
    this.leftOn,
  });

  final String id;
  final String tripId;
  final String displayName;
  final String? colorKey;
  final String? note;

  /// When set, member left the trip and only shares expenses on/before this date.
  final DateOnly? leftOn;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasLeft => leftOn != null;

  /// Active for an expense if they never left, or left on/after the expense date.
  bool wasActiveOn(DateOnly date) {
    final left = leftOn;
    if (left == null) return true;
    return left.compareTo(date) >= 0;
  }

  Participant copyWith({
    String? displayName,
    String? colorKey,
    String? note,
    DateOnly? leftOn,
    bool clearLeftOn = false,
    DateTime? updatedAt,
  }) {
    return Participant(
      id: id,
      tripId: tripId,
      displayName: displayName ?? this.displayName,
      colorKey: colorKey ?? this.colorKey,
      note: note ?? this.note,
      leftOn: clearLeftOn ? null : (leftOn ?? this.leftOn),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
