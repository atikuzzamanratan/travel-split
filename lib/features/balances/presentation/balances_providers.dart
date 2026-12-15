import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/domain/trip_balance_calculator.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion_calculator.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';

const _balanceCalculator = TripBalanceCalculator();
const _suggestionCalculator = SettlementSuggestionCalculator();

final tripBalanceSummaryProvider = FutureProvider.autoDispose
    .family<TripBalanceSummary, String>((ref, tripId) async {
      final participants = await ref.watch(
        participantsByTripProvider(tripId).future,
      );
      final expenses = await ref.watch(expensesByTripProvider(tripId).future);
      final settlements = await ref.watch(
        settlementsByTripProvider(tripId).future,
      );

      final result = _balanceCalculator.calculate(
        participantIds: [for (final p in participants) p.id],
        expenses: [
          for (final e in expenses)
            ExpenseInput(
              id: e.id,
              payerParticipantId: e.payerParticipantId,
              amountMinor: e.amountMinor,
              allocations: [
                for (final a in e.allocations)
                  AllocationInput(
                    participantId: a.participantId,
                    amountMinor: a.amountMinor,
                  ),
              ],
            ),
        ],
        settlements: [
          for (final s in settlements)
            SettlementInput(
              id: s.id,
              fromParticipantId: s.fromParticipantId,
              toParticipantId: s.toParticipantId,
              amountMinor: s.amountMinor,
            ),
        ],
      );

      return result.fold(
        onSuccess: (summary) => summary,
        onFailure: (AppFailure failure) => throw failure,
      );
    });

final settlementSuggestionsProvider = FutureProvider.autoDispose
    .family<List<SettlementSuggestion>, String>((ref, tripId) async {
      final summary = await ref.watch(
        tripBalanceSummaryProvider(tripId).future,
      );
      final result = _suggestionCalculator.suggest(summary.balances);
      return result.fold(
        onSuccess: (suggestions) => suggestions,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
