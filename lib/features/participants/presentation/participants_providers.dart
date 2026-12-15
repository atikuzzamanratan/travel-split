import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';

final participantsByTripProvider = FutureProvider.autoDispose
    .family<List<Participant>, String>((ref, tripId) async {
      final result = await ref
          .watch(participantRepositoryProvider)
          .listByTrip(tripId);
      return result.fold(
        onSuccess: (participants) => participants,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
