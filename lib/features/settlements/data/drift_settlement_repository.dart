import 'package:drift/drift.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_repository.dart';

final class DriftSettlementRepository implements SettlementRepository {
  DriftSettlementRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<Settlement>> create({
    required String tripId,
    required String fromParticipantId,
    required String toParticipantId,
    required int amountMinor,
    required String currencyCode,
    required DateOnly settlementDate,
    String? note,
    String? paymentMethodLabel,
  }) async {
    try {
      final validation = _validate(
        fromParticipantId: fromParticipantId,
        toParticipantId: toParticipantId,
        amountMinor: amountMinor,
      );
      if (validation != null) {
        return Failure(validation);
      }

      final id = _ids.next();
      final now = DateTime.now().toUtc();
      await _db
          .into(_db.settlements)
          .insert(
            SettlementsCompanion.insert(
              id: id,
              tripId: tripId,
              fromParticipantId: fromParticipantId,
              toParticipantId: toParticipantId,
              amountMinor: amountMinor,
              currencyCode: Value(currencyCode),
              settlementDate: settlementDate.toIso(),
              createdAt: now,
              updatedAt: now,
              note: Value(note),
              paymentMethodLabel: Value(paymentMethodLabel),
            ),
          );

      final row = await (_db.select(
        _db.settlements,
      )..where((s) => s.id.equals(id))).getSingle();
      return Success(mapSettlement(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not create settlement.', cause: error),
      );
    }
  }

  @override
  Future<Result<Settlement>> update(Settlement settlement) async {
    try {
      final validation = _validate(
        fromParticipantId: settlement.fromParticipantId,
        toParticipantId: settlement.toParticipantId,
        amountMinor: settlement.amountMinor,
      );
      if (validation != null) {
        return Failure(validation);
      }

      final now = DateTime.now().toUtc();
      final updated =
          await (_db.update(
            _db.settlements,
          )..where((s) => s.id.equals(settlement.id))).write(
            SettlementsCompanion(
              fromParticipantId: Value(settlement.fromParticipantId),
              toParticipantId: Value(settlement.toParticipantId),
              amountMinor: Value(settlement.amountMinor),
              currencyCode: Value(settlement.currencyCode),
              settlementDate: Value(settlement.settlementDate.toIso()),
              note: Value(settlement.note),
              paymentMethodLabel: Value(settlement.paymentMethodLabel),
              updatedAt: Value(now),
            ),
          );
      if (updated == 0) {
        return const Failure(NotFoundFailure('Settlement not found.'));
      }

      final row = await (_db.select(
        _db.settlements,
      )..where((s) => s.id.equals(settlement.id))).getSingle();
      return Success(mapSettlement(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not update settlement.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> delete(String settlementId) async {
    try {
      final deleted = await (_db.delete(
        _db.settlements,
      )..where((s) => s.id.equals(settlementId))).go();
      if (deleted == 0) {
        return const Failure(NotFoundFailure('Settlement not found.'));
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not delete settlement.', cause: error),
      );
    }
  }

  @override
  Future<Result<List<Settlement>>> listByTrip(String tripId) async {
    try {
      final rows =
          await (_db.select(_db.settlements)
                ..where((s) => s.tripId.equals(tripId))
                ..orderBy([
                  (s) => OrderingTerm.desc(s.settlementDate),
                  (s) => OrderingTerm.desc(s.createdAt),
                ]))
              .get();
      return Success([for (final row in rows) mapSettlement(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not list settlements.', cause: error),
      );
    }
  }

  ValidationFailure? _validate({
    required String fromParticipantId,
    required String toParticipantId,
    required int amountMinor,
  }) {
    if (amountMinor <= 0) {
      return const ValidationFailure(
        'Settlement amount must be greater than zero.',
      );
    }
    if (fromParticipantId == toParticipantId) {
      return const ValidationFailure(
        'Settlement sender and receiver must differ.',
      );
    }
    return null;
  }
}
