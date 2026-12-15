import 'package:travelsplit/core/time/date_only.dart';

/// A member contribution into a trip's common fund.
final class FundDeposit {
  const FundDeposit({
    required this.id,
    required this.tripId,
    required this.participantId,
    required this.amountMinor,
    required this.currencyCode,
    required this.depositDate,
    required this.createdAt,
    required this.updatedAt,
    this.note,
  });

  final String id;
  final String tripId;
  final String participantId;
  final int amountMinor;
  final String currencyCode;
  final DateOnly depositDate;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
}
