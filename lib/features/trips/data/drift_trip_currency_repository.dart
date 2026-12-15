import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';
import 'package:travelsplit/features/trips/domain/trip_currency_repository.dart';

final class DriftTripCurrencyRepository implements TripCurrencyRepository {
  DriftTripCurrencyRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Result<List<TripCurrency>>> listByTrip(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.tripCurrencies)
                ..where((t) => t.tripId.equals(tripId))
                ..orderBy([(t) => OrderingTerm.asc(t.currencyCode)]))
              .get();
      return Success([for (final row in rows) mapTripCurrency(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list trip currencies.', cause: error),
      );
    }
  }

  @override
  Future<Result<TripCurrency>> add({
    required String tripId,
    required String currencyCode,
    required int currencyMinorUnit,
    String? symbol,
  }) async {
    try {
      final code = currencyCode.trim().toUpperCase();
      if (code.isEmpty) {
        return const Failure(ValidationFailure('Currency code is required.'));
      }
      if (currencyMinorUnit < 0) {
        return const Failure(
          ValidationFailure('Currency minor unit must be non-negative.'),
        );
      }

      final now = DateTime.now().toUtc();
      await _db
          .into(_db.tripCurrencies)
          .insert(
            TripCurrenciesCompanion.insert(
              tripId: tripId,
              currencyCode: code,
              currencyMinorUnit: currencyMinorUnit,
              createdAt: now,
              symbol: Value(
                symbol == null || symbol.trim().isEmpty ? null : symbol.trim(),
              ),
            ),
            mode: InsertMode.insertOrIgnore,
          );

      final row =
          await (_db.select(_db.tripCurrencies)..where(
                (t) =>
                    t.tripId.equals(tripId) & t.currencyCode.equals(code),
              ))
              .getSingle();
      return Success(mapTripCurrency(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not add trip currency.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> remove({
    required String tripId,
    required String currencyCode,
  }) async {
    try {
      final inUse = await isInUse(tripId: tripId, currencyCode: currencyCode);
      if (inUse.isFailure) return Failure(inUse.failureOrNull!);
      if (inUse.valueOrNull == true) {
        return const Failure(
          ValidationFailure(
            'Currency is in use by expenses or settlements.',
          ),
        );
      }

      final deleted =
          await (_db.delete(_db.tripCurrencies)..where(
                (t) =>
                    t.tripId.equals(tripId) &
                    t.currencyCode.equals(currencyCode.toUpperCase()),
              ))
              .go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Trip currency not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not remove trip currency.', cause: error),
      );
    }
  }

  @override
  Future<Result<bool>> isInUse({
    required String tripId,
    required String currencyCode,
  }) async {
    try {
      final code = currencyCode.toUpperCase();
      final expenses =
          await (_db.select(_db.expenses)..where(
                (e) =>
                    e.tripId.equals(tripId) & e.currencyCode.equals(code),
              ))
              .get();
      if (expenses.isNotEmpty) return const Success(true);

      final settlements =
          await (_db.select(_db.settlements)..where(
                (s) =>
                    s.tripId.equals(tripId) & s.currencyCode.equals(code),
              ))
              .get();
      return Success(settlements.isNotEmpty);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not check currency usage.', cause: error),
      );
    }
  }
}
