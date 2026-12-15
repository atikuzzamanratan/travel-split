import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';

abstract interface class ParticipantRepository {
  Future<Result<Participant>> add({
    required String tripId,
    required String displayName,
    String? colorKey,
    String? note,
  });

  Future<Result<Participant>> update(Participant participant);

  /// Fails if the participant is referenced by expenses or settlements.
  Future<Result<void>> delete(String participantId);

  Future<Result<List<Participant>>> listByTrip(String tripId);
}
