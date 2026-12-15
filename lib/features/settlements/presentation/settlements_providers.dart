import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';

final settlementsByTripProvider = FutureProvider.autoDispose
    .family<List<Settlement>, String>((ref, tripId) async {
      final result = await ref
          .watch(settlementRepositoryProvider)
          .listByTrip(tripId);
      return result.fold(
        onSuccess: (settlements) => settlements,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
