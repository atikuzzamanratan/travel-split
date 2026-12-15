import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final balanceAsync = ref.watch(tripBalanceSummaryProvider(trip.id));
    final participantsAsync = ref.watch(participantsByTripProvider(trip.id));
    final expensesAsync = ref.watch(expensesByTripProvider(trip.id));

    return balanceAsync.when(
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
                    ref.invalidate(tripBalanceSummaryProvider(trip.id)),
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
      ),
      data: (summary) {
        final participants = participantsAsync.asData?.value ?? [];
        final expenseCount = expensesAsync.asData?.value.length ?? 0;
        final nameById = {for (final p in participants) p.id: p.displayName};

        String money(int minor) => formatMinorUnits(
          minorUnits: minor,
          currencyCode: trip.currencyCode,
          minorUnit: trip.currencyMinorUnit,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            Text(
              l10n.overviewTotalExpenses,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${money(summary.totalExpensesMinor)} ${trip.currencyCode}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.overviewCounts(
                expenseCount.toString(),
                participants.length.toString(),
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.overviewBalanceExplain,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.overviewBalancesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (summary.balances.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l10n.participantsEmpty),
              )
            else
              for (final balance in summary.balances)
                _BalanceTile(
                  name:
                      nameById[balance.participantId] ?? balance.participantId,
                  balance: balance,
                  money: money,
                  currencyCode: trip.currencyCode,
                ),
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
    required this.currencyCode,
  });

  final String name;
  final ParticipantBalance balance;
  final String Function(int minor) money;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final netLabel = balance.netMinor == 0
        ? l10n.balanceSettled
        : balance.netMinor > 0
        ? l10n.balanceShouldReceive('${money(balance.netMinor)} $currencyCode')
        : l10n.balanceOwes('${money(-balance.netMinor)} $currencyCode');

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
                '${money(balance.paidMinor)} $currencyCode',
                '${money(balance.shareMinor)} $currencyCode',
                '${money(balance.settlementSentMinor)} $currencyCode',
                '${money(balance.settlementReceivedMinor)} $currencyCode',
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
