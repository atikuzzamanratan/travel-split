import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_assignment.dart';

final fundDepositsByTripProvider = FutureProvider.autoDispose
    .family<List<FundDeposit>, String>((ref, tripId) async {
      final result = await ref
          .watch(fundDepositRepositoryProvider)
          .listByTrip(tripId);
      return result.fold(
        onSuccess: (deposits) => deposits,
        onFailure: (AppFailure failure) => throw failure,
      );
    });

final fundHolderCurrentProvider = FutureProvider.autoDispose
    .family<FundHolderAssignment?, String>((ref, tripId) async {
      final result = await ref
          .watch(fundHolderRepositoryProvider)
          .currentHolder(tripId);
      return result.fold(
        onSuccess: (holder) => holder,
        onFailure: (AppFailure failure) => throw failure,
      );
    });

final fundHolderHistoryProvider = FutureProvider.autoDispose
    .family<List<FundHolderAssignment>, String>((ref, tripId) async {
      final result = await ref
          .watch(fundHolderRepositoryProvider)
          .listHistory(tripId);
      return result.fold(
        onSuccess: (history) => history,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
