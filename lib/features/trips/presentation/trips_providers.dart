import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';

List<Trip> _requireTrips(Result<List<Trip>> result) {
  return result.fold(
    onSuccess: (trips) => trips,
    onFailure: (AppFailure failure) => throw failure,
  );
}

final activeTripsProvider = FutureProvider.autoDispose<List<Trip>>((ref) async {
  final result = await ref
      .watch(tripRepositoryProvider)
      .listByStatus(TripStatus.active);
  return _requireTrips(result);
});

final archivedTripsProvider = FutureProvider.autoDispose<List<Trip>>((
  ref,
) async {
  final result = await ref
      .watch(tripRepositoryProvider)
      .listByStatus(TripStatus.archived);
  return _requireTrips(result);
});

final tripProvider = FutureProvider.autoDispose.family<Trip?, String>((
  ref,
  tripId,
) async {
  final result = await ref.watch(tripRepositoryProvider).getById(tripId);
  return result.fold(
    onSuccess: (trip) => trip,
    onFailure: (failure) => throw failure,
  );
});

final tripCurrenciesProvider = FutureProvider.autoDispose
    .family<List<TripCurrency>, String>((ref, tripId) async {
      final result = await ref
          .watch(tripCurrencyRepositoryProvider)
          .listByTrip(tripId);
      return result.fold(
        onSuccess: (currencies) => currencies,
        onFailure: (failure) => throw failure,
      );
    });

void refreshTripLists(WidgetRef ref) {
  ref.invalidate(activeTripsProvider);
  ref.invalidate(archivedTripsProvider);
}
