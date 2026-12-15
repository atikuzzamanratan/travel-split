import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';

abstract interface class TripCurrencyRepository {
  Future<Result<List<TripCurrency>>> listByTrip(String tripId);

  Future<Result<TripCurrency>> add({
    required String tripId,
    required String currencyCode,
    required int currencyMinorUnit,
    String? symbol,
  });

  Future<Result<void>> remove({
    required String tripId,
    required String currencyCode,
  });

  /// True when expenses or settlements already use this currency on the trip.
  Future<Result<bool>> isInUse({
    required String tripId,
    required String currencyCode,
  });
}
