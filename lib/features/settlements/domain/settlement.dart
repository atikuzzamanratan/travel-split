import 'package:travelsplit/core/time/date_only.dart';

final class Settlement {
  const Settlement({
    required this.id,
    required this.tripId,
    required this.fromParticipantId,
    required this.toParticipantId,
    required this.amountMinor,
    required this.currencyCode,
    required this.settlementDate,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.paymentMethodLabel,
  });

  final String id;
  final String tripId;
  final String fromParticipantId;
  final String toParticipantId;
  final int amountMinor;
  final String currencyCode;
  final DateOnly settlementDate;
  final String? note;
  final String? paymentMethodLabel;
  final DateTime createdAt;
  final DateTime updatedAt;
}
