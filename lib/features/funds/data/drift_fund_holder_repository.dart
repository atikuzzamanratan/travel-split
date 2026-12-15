import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_assignment.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_repository.dart';

final class DriftFundHolderRepository implements FundHolderRepository {
  DriftFundHolderRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<FundHolderAssignment?>> currentHolder(String tripId) async {
    try {
      final row =
          await (_db.select(_db.fundHolderHistory)
                ..where((t) => t.tripId.equals(tripId))
                ..orderBy([
                  (t) => OrderingTerm.desc(t.startedAt),
                ])
                ..limit(1))
              .getSingleOrNull();
      return Success(row == null ? null : mapFundHolder(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not load fund holder.', cause: error),
      );
    }
  }

  @override
  Future<Result<List<FundHolderAssignment>>> listHistory(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.fundHolderHistory)
                ..where((t) => t.tripId.equals(tripId))
                ..orderBy([
                  (t) => OrderingTerm.desc(t.startedAt),
                ]))
              .get();
      return Success([for (final row in rows) mapFundHolder(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list fund holder history.', cause: error),
      );
    }
  }

  @override
  Future<Result<FundHolderAssignment>> assign({
    required String tripId,
    required String holderParticipantId,
    String? note,
  }) async {
    try {
      final current = await currentHolder(tripId);
      if (current.isFailure) {
        return Failure(current.failureOrNull!);
      }
      final existing = current.valueOrNull;
      if (existing != null &&
          existing.holderParticipantId == holderParticipantId) {
        return Failure(
          ValidationFailure('That member is already the fund holder.'),
        );
      }

      final id = _ids.next();
      final now = DateTime.now().toUtc();
      final trimmedNote = note?.trim();
      await _db
          .into(_db.fundHolderHistory)
          .insert(
            FundHolderHistoryCompanion.insert(
              id: id,
              tripId: tripId,
              holderParticipantId: holderParticipantId,
              previousHolderParticipantId: Value(
                existing?.holderParticipantId,
              ),
              startedAt: now,
              note: Value(
                trimmedNote == null || trimmedNote.isEmpty
                    ? null
                    : trimmedNote,
              ),
            ),
          );

      final rows = await (_db.select(
        _db.fundHolderHistory,
      )..where((t) => t.id.equals(id))).get();
      return Success(mapFundHolder(rows.single));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not assign fund holder.', cause: error),
      );
    }
  }
}
