import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit_repository.dart';

final class DriftFundDepositRepository implements FundDepositRepository {
  DriftFundDepositRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<FundDeposit>> create({
    required String tripId,
    required String participantId,
    required int amountMinor,
    required String currencyCode,
    required DateOnly depositDate,
    String? note,
  }) async {
    try {
      if (amountMinor <= 0) {
        return const Failure(
          ValidationFailure('Deposit amount must be greater than zero.'),
        );
      }

      final id = _ids.next();
      final now = DateTime.now().toUtc();
      final trimmedNote = note?.trim();
      await _db
          .into(_db.fundDeposits)
          .insert(
            FundDepositsCompanion.insert(
              id: id,
              tripId: tripId,
              participantId: participantId,
              amountMinor: amountMinor,
              currencyCode: currencyCode.toUpperCase(),
              depositDate: depositDate.toIso(),
              createdAt: now,
              updatedAt: now,
              note: Value(
                trimmedNote == null || trimmedNote.isEmpty
                    ? null
                    : trimmedNote,
              ),
            ),
          );

      final loaded = await getById(id);
      return Success(loaded.valueOrNull!);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not create fund deposit.', cause: error),
      );
    }
  }

  @override
  Future<Result<FundDeposit>> update(FundDeposit deposit) async {
    try {
      if (deposit.amountMinor <= 0) {
        return const Failure(
          ValidationFailure('Deposit amount must be greater than zero.'),
        );
      }

      final now = DateTime.now().toUtc();
      final trimmedNote = deposit.note?.trim();
      final updated =
          await (_db.update(
            _db.fundDeposits,
          )..where((d) => d.id.equals(deposit.id))).write(
            FundDepositsCompanion(
              participantId: Value(deposit.participantId),
              amountMinor: Value(deposit.amountMinor),
              currencyCode: Value(deposit.currencyCode.toUpperCase()),
              depositDate: Value(deposit.depositDate.toIso()),
              note: Value(
                trimmedNote == null || trimmedNote.isEmpty
                    ? null
                    : trimmedNote,
              ),
              updatedAt: Value(now),
            ),
          );
      if (updated == 0) {
        return const Failure(NotFoundFailure('Fund deposit not found.'));
      }
      final loaded = await getById(deposit.id);
      return Success(loaded.valueOrNull!);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not update fund deposit.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> delete(String depositId) async {
    try {
      final deleted = await (_db.delete(
        _db.fundDeposits,
      )..where((d) => d.id.equals(depositId))).go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Fund deposit not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not delete fund deposit.', cause: error),
      );
    }
  }

  @override
  Future<Result<FundDeposit?>> getById(String depositId) async {
    try {
      final row = await (_db.select(
        _db.fundDeposits,
      )..where((d) => d.id.equals(depositId))).getSingleOrNull();
      return Success(row == null ? null : mapFundDeposit(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not load fund deposit.', cause: error),
      );
    }
  }

  @override
  Future<Result<List<FundDeposit>>> listByTrip(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.fundDeposits)
                ..where((d) => d.tripId.equals(tripId))
                ..orderBy([(d) => OrderingTerm.desc(d.depositDate)]))
              .get();
      return Success([for (final row in rows) mapFundDeposit(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list fund deposits.', cause: error),
      );
    }
  }
}
