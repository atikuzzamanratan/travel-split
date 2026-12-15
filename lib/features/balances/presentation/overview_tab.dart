import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/format_money_ref.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final multiAsync = ref.watch(multiCurrencyBalanceSummaryProvider(trip.id));
    final participantsAsync = ref.watch(participantsByTripProvider(trip.id));
    final expensesAsync = ref.watch(expensesByTripProvider(trip.id));
    final currenciesAsync = ref.watch(tripCurrenciesProvider(trip.id));

    return multiAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(failureMessage(error), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(multiCurrencyBalanceSummaryProvider(trip.id)),
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
      ),
      data: (multi) {
        final participants = participantsAsync.asData?.value ?? [];
        final expenses = expensesAsync.asData?.value ?? [];
        final tripCurrencies = currenciesAsync.asData?.value ?? [];
        final nameById = {for (final p in participants) p.id: p.displayName};

        final codes = [
          ...{
            trip.currencyCode,
            ...multi.currencyCodes,
            for (final c in tripCurrencies) c.currencyCode,
          },
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            Text(
              l10n.overviewBalanceExplain,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.overviewCounts(
                expenses.length.toString(),
                participants.length.toString(),
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            for (final code in codes) ...[
              const SizedBox(height: 20),
              Text(
                code,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Builder(
                builder: (context) {
                  final summary =
                      multi.forCurrency(code) ??
                      const TripBalanceSummary(
                        balances: [],
                        totalExpensesMinor: 0,
                      );
                  final minor = minorUnitForTripCurrency(
                    currencyCode: code,
                    tripCurrencies: tripCurrencies,
                    fallbackMinorUnit: trip.currencyMinorUnit,
                  );
                  final symbol = symbolForTripCurrency(
                    currencyCode: code,
                    tripCurrencies: tripCurrencies,
                  );
                  String money(int amountMinor) => formatMoneyWithRef(
                    ref,
                    minorUnits: amountMinor,
                    currencyCode: code,
                    minorUnit: minor,
                    symbolOverride: symbol,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.overviewTotalExpenses,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        money(summary.totalExpensesMinor),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.overviewBalancesTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (summary.balances.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(l10n.participantsEmpty),
                        )
                      else
                        for (final balance in summary.balances)
                          _BalanceTile(
                            name:
                                nameById[balance.participantId] ??
                                balance.participantId,
                            balance: balance,
                            money: money,
                          ),
                    ],
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({
    required this.name,
    required this.balance,
    required this.money,
  });

  final String name;
  final ParticipantBalance balance;
  final String Function(int minor) money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final netLabel = balance.netMinor == 0
        ? l10n.balanceSettled
        : balance.netMinor > 0
        ? l10n.balanceShouldReceive(money(balance.netMinor))
        : l10n.balanceOwes(money(-balance.netMinor));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(netLabel, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 6),
            Text(
              l10n.balanceBreakdown(
                money(balance.paidMinor),
                money(balance.shareMinor),
                money(balance.settlementSentMinor),
                money(balance.settlementReceivedMinor),
              ),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
