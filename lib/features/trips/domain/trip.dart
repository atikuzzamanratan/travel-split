import 'package:travelsplit/core/time/date_only.dart';

enum TripStatus { active, archived }

final class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.currencyMinorUnit,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.destination,
    this.startDate,
    this.endDate,
    this.notes,
  });

  final String id;
  final String name;
  final String? destination;
  final DateOnly? startDate;
  final DateOnly? endDate;
  final String currencyCode;
  final int currencyMinorUnit;
  final String? notes;
  final TripStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
