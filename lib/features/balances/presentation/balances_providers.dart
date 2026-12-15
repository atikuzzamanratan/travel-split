import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/domain/multi_currency_balance_summary.dart';
import 'package:travelsplit/features/balances/domain/trip_balance_calculator.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion_calculator.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

const _balanceCalculator = TripBalanceCalculator();
const _suggestionCalculator = SettlementSuggestionCalculator();

final class CurrencyBalanceKey {
  const CurrencyBalanceKey(this.tripId, this.currencyCode);

  final String tripId;
  final String currencyCode;

  @override
  bool operator ==(Object other) =>
      other is CurrencyBalanceKey &&
      other.tripId == tripId &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode => Object.hash(tripId, currencyCode);
}

/// All currency ledgers for a trip.
final multiCurrencyBalanceSummaryProvider = FutureProvider.autoDispose
    .family<MultiCurrencyBalanceSummary, String>((ref, tripId) async {
      final trip = await ref.watch(tripProvider(tripId).future);
      final currencies = await ref.watch(
        tripCurrenciesProvider(tripId).future,
      );
      final participants = await ref.watch(
        participantsByTripProvider(tripId).future,
      );
      final expenses = await ref.watch(expensesByTripProvider(tripId).future);
      final settlements = await ref.watch(
        settlementsByTripProvider(tripId).future,
      );
      final deposits = await ref.watch(
        fundDepositsByTripProvider(tripId).future,
      );

      final fundingModel = trip?.fundingModel ?? FundingModel.payAsYouGo;

      final codes = <String>{
        if (trip != null) trip.currencyCode,
        for (final currency in currencies) currency.currencyCode,
        for (final expense in expenses) expense.currencyCode,
        for (final settlement in settlements) settlement.currencyCode,
        for (final deposit in deposits) deposit.currencyCode,
      };

      final byCurrency = <String, TripBalanceSummary>{};
      final participantIds = [for (final p in participants) p.id];

      for (final code in codes) {
        final result = _balanceCalculator.calculate(
          participantIds: participantIds,
          fundingModel: fundingModel,
          deposits: [
            for (final d in deposits)
              if (d.currencyCode == code)
                DepositInput(
                  id: d.id,
                  participantId: d.participantId,
                  amountMinor: d.amountMinor,
                ),
          ],
          expenses: [
            for (final e in expenses)
              if (e.currencyCode == code)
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
              if (s.currencyCode == code)
                SettlementInput(
                  id: s.id,
                  fromParticipantId: s.fromParticipantId,
                  toParticipantId: s.toParticipantId,
                  amountMinor: s.amountMinor,
                ),
          ],
        );

        byCurrency[code] = result.fold(
          onSuccess: (summary) => summary,
          onFailure: (AppFailure failure) => throw failure,
        );
      }

      return MultiCurrencyBalanceSummary(byCurrency: byCurrency);
    });

/// Back-compat: summary for the trip default currency only.
final tripBalanceSummaryProvider = FutureProvider.autoDispose
    .family<TripBalanceSummary, String>((ref, tripId) async {
      final trip = await ref.watch(tripProvider(tripId).future);
      final multi = await ref.watch(
        multiCurrencyBalanceSummaryProvider(tripId).future,
      );
      final code = trip?.currencyCode ?? multi.currencyCodes.firstOrNull;
      if (code == null) {
        return const TripBalanceSummary(balances: [], totalExpensesMinor: 0);
      }
      return multi.forCurrency(code) ??
          const TripBalanceSummary(balances: [], totalExpensesMinor: 0);
    });

final tripBalanceSummaryForCurrencyProvider = FutureProvider.autoDispose
    .family<TripBalanceSummary, CurrencyBalanceKey>((ref, key) async {
      final multi = await ref.watch(
        multiCurrencyBalanceSummaryProvider(key.tripId).future,
      );
      return multi.forCurrency(key.currencyCode) ??
          const TripBalanceSummary(balances: [], totalExpensesMinor: 0);
    });

final settlementSuggestionsProvider = FutureProvider.autoDispose
    .family<List<SettlementSuggestion>, String>((ref, tripId) async {
      final trip = await ref.watch(tripProvider(tripId).future);
      final code = trip?.currencyCode;
      if (code == null) return const [];
      return ref.watch(
        settlementSuggestionsForCurrencyProvider(
          CurrencyBalanceKey(tripId, code),
        ).future,
      );
    });

final settlementSuggestionsForCurrencyProvider = FutureProvider.autoDispose
    .family<List<SettlementSuggestion>, CurrencyBalanceKey>((ref, key) async {
      final summary = await ref.watch(
        tripBalanceSummaryForCurrencyProvider(key).future,
      );
      final result = _suggestionCalculator.suggest(summary.balances);
      return result.fold(
        onSuccess: (suggestions) => suggestions,
        onFailure: (AppFailure failure) => throw failure,
      );
    });
