final class TripCurrency {
  const TripCurrency({
    required this.tripId,
    required this.currencyCode,
    required this.currencyMinorUnit,
    required this.createdAt,
    this.symbol,
  });

  final String tripId;
  final String currencyCode;
  final String? symbol;
  final int currencyMinorUnit;
  final DateTime createdAt;

  String get displayMark {
    final trimmed = symbol?.trim() ?? '';
    return trimmed.isEmpty ? currencyCode : trimmed;
  }
}
