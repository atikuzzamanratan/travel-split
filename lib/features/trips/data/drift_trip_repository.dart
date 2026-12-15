import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_repository.dart';

final class DriftTripRepository implements TripRepository {
  DriftTripRepository(this._db, {IdGenerator idGenerator = const IdGenerator()})
    : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<Trip>> create({
    required String name,
    required String currencyCode,
    required int currencyMinorUnit,
    FundingModel fundingModel = FundingModel.payAsYouGo,
    String? destination,
    DateOnly? startDate,
    DateOnly? endDate,
    String? notes,
  }) async {
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) {
        return const Failure(ValidationFailure('Trip name is required.'));
      }
      if (currencyMinorUnit < 0) {
        return const Failure(
          ValidationFailure('Currency minor unit must be non-negative.'),
        );
      }

      final now = DateTime.now().toUtc();
      final id = _ids.next();
      await _db.transaction(() async {
        await _db
            .into(_db.trips)
            .insert(
              TripsCompanion.insert(
                id: id,
                name: trimmed,
                currencyCode: currencyCode,
                currencyMinorUnit: currencyMinorUnit,
                status: TripStatus.active.name,
                fundingModel: Value(fundingModel.storageValue),
                createdAt: now,
                updatedAt: now,
                destination: Value(destination),
                startDate: Value(startDate?.toIso()),
                endDate: Value(endDate?.toIso()),
                notes: Value(notes),
                coverImagePath: const Value(null),
              ),
            );
        await _db
            .into(_db.tripCurrencies)
            .insert(
              TripCurrenciesCompanion.insert(
                tripId: id,
                currencyCode: currencyCode.toUpperCase(),
                currencyMinorUnit: currencyMinorUnit,
                createdAt: now,
              ),
            );
      });

      final trip = await getById(id);
      return Success(trip.valueOrNull!);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not create trip.', cause: error));
    }
  }

  @override
  Future<Result<Trip>> update(Trip trip) async {
    try {
      final trimmed = trip.name.trim();
      if (trimmed.isEmpty) {
        return const Failure(ValidationFailure('Trip name is required.'));
      }

      final now = DateTime.now().toUtc();
      final updated =
          await (_db.update(
            _db.trips,
          )..where((t) => t.id.equals(trip.id))).write(
            TripsCompanion(
              name: Value(trimmed),
              destination: Value(trip.destination),
              startDate: Value(trip.startDate?.toIso()),
              endDate: Value(trip.endDate?.toIso()),
              currencyCode: Value(trip.currencyCode),
              currencyMinorUnit: Value(trip.currencyMinorUnit),
              notes: Value(trip.notes),
              coverImagePath: Value(trip.coverImagePath),
              status: Value(trip.status.name),
              updatedAt: Value(now),
            ),
          );

      if (updated == 0) {
        return const Failure(NotFoundFailure('Trip not found.'));
      }

      final result = await getById(trip.id);
      return Success(result.valueOrNull!);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not update trip.', cause: error));
    }
  }

  @override
  Future<Result<Trip>> archive(String tripId) =>
      _setStatus(tripId, TripStatus.archived);

  @override
  Future<Result<Trip>> restore(String tripId) =>
      _setStatus(tripId, TripStatus.active);

  Future<Result<Trip>> _setStatus(String tripId, TripStatus status) async {
    try {
      final now = DateTime.now().toUtc();
      final updated =
          await (_db.update(
            _db.trips,
          )..where((t) => t.id.equals(tripId))).write(
            TripsCompanion(status: Value(status.name), updatedAt: Value(now)),
          );
      if (updated == 0) {
        return const Failure(NotFoundFailure('Trip not found.'));
      }
      final result = await getById(tripId);
      return Success(result.valueOrNull!);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not update trip status.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> delete(String tripId) async {
    try {
      final deleted = await (_db.delete(
        _db.trips,
      )..where((t) => t.id.equals(tripId))).go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Trip not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not delete trip.', cause: error));
    }
  }

  @override
  Future<Result<Trip?>> getById(String tripId) async {
    try {
      final row = await (_db.select(
        _db.trips,
      )..where((t) => t.id.equals(tripId))).getSingleOrNull();
      return Success(row == null ? null : mapTrip(row));
    } on Object catch (error) {
      return Failure(StorageFailure('Could not load trip.', cause: error));
    }
  }

  @override
  Future<Result<List<Trip>>> listByStatus(TripStatus status) async {
    try {
      final rows =
          await (_db.select(_db.trips)
                ..where((t) => t.status.equals(status.name))
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
              .get();
      return Success([for (final row in rows) mapTrip(row)]);
    } on Object catch (error) {
      return Failure(StorageFailure('Could not list trips.', cause: error));
    }
  }
}
