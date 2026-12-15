import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/domain/participant_repository.dart';

final class DriftParticipantRepository implements ParticipantRepository {
  DriftParticipantRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<Participant>> add({
    required String tripId,
    required String displayName,
    String? colorKey,
    String? note,
  }) async {
    try {
      final trimmed = displayName.trim();
      if (trimmed.isEmpty) {
        return const Failure(
          ValidationFailure('Participant name is required.'),
        );
      }

      final trip = await (_db.select(
        _db.trips,
      )..where((t) => t.id.equals(tripId))).getSingleOrNull();
      if (trip == null) {
        return const Failure(NotFoundFailure('Trip not found.'));
      }

      final now = DateTime.now().toUtc();
      final id = _ids.next();
      await _db
          .into(_db.participants)
          .insert(
            ParticipantsCompanion.insert(
              id: id,
              tripId: tripId,
              displayName: trimmed,
              createdAt: now,
              updatedAt: now,
              colorKey: Value(colorKey),
              note: Value(note),
            ),
          );

      final row = await (_db.select(
        _db.participants,
      )..where((p) => p.id.equals(id))).getSingle();
      return Success(mapParticipant(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not add participant.', cause: error),
      );
    }
  }

  @override
  Future<Result<Participant>> update(Participant participant) async {
    try {
      final trimmed = participant.displayName.trim();
      if (trimmed.isEmpty) {
        return const Failure(
          ValidationFailure('Participant name is required.'),
        );
      }

      final now = DateTime.now().toUtc();
      final updated =
          await (_db.update(
            _db.participants,
          )..where((p) => p.id.equals(participant.id))).write(
            ParticipantsCompanion(
              displayName: Value(trimmed),
              colorKey: Value(participant.colorKey),
              note: Value(participant.note),
              leftOn: Value(participant.leftOn?.toIso()),
              updatedAt: Value(now),
            ),
          );
      if (updated == 0) {
        return const Failure(NotFoundFailure('Participant not found.'));
      }

      final row = await (_db.select(
        _db.participants,
      )..where((p) => p.id.equals(participant.id))).getSingle();
      return Success(mapParticipant(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not update participant.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> delete(String participantId) async {
    try {
      final asPayer = await (_db.select(
        _db.expenses,
      )..where((e) => e.payerParticipantId.equals(participantId))).get();
      final asAllocation = await (_db.select(
        _db.expenseAllocations,
      )..where((a) => a.participantId.equals(participantId))).get();
      final asSettlement =
          await (_db.select(_db.settlements)..where(
                (s) =>
                    s.fromParticipantId.equals(participantId) |
                    s.toParticipantId.equals(participantId),
              ))
              .get();

      if (asPayer.isNotEmpty ||
          asAllocation.isNotEmpty ||
          asSettlement.isNotEmpty) {
        return const Failure(
          ValidationFailure(
            'Cannot delete a participant with expense or settlement history.',
          ),
        );
      }

      final deleted = await (_db.delete(
        _db.participants,
      )..where((p) => p.id.equals(participantId))).go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Participant not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not delete participant.', cause: error),
      );
    }
  }

  @override
  Future<Result<List<Participant>>> listByTrip(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.participants)
                ..where((p) => p.tripId.equals(tripId))
                ..orderBy([(p) => OrderingTerm.asc(p.createdAt)]))
              .get();
      return Success([for (final row in rows) mapParticipant(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list participants.', cause: error),
      );
    }
  }
}
