import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

abstract interface class TripRepository {
  Future<Result<Trip>> create({
    required String name,
    required String currencyCode,
    required int currencyMinorUnit,
    FundingModel fundingModel = FundingModel.payAsYouGo,
    String? destination,
    DateOnly? startDate,
    DateOnly? endDate,
    String? notes,
  });

  Future<Result<Trip>> update(Trip trip);

  Future<Result<Trip>> archive(String tripId);

  Future<Result<Trip>> restore(String tripId);

  Future<Result<void>> delete(String tripId);

  Future<Result<Trip?>> getById(String tripId);

  Future<Result<List<Trip>>> listByStatus(TripStatus status);
}
