import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/format_money_ref.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/core/widgets/list_query_bar.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/balances/presentation/common_fund_balance_card.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';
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
    final depositsAsync = trip.usesCommonFund
        ? ref.watch(fundDepositsByTripProvider(trip.id))
        : null;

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
        final deposits = depositsAsync?.asData?.value ?? [];
        final nameById = {for (final p in participants) p.id: p.displayName};
        final commonFund = trip.usesCommonFund;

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
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(
                  commonFund
                      ? Icons.savings_outlined
                      : Icons.payments_outlined,
                  size: 18,
                ),
                label: Text(
                  commonFund
                      ? l10n.fundingModelCommonFund
                      : l10n.fundingModelPayAsYouGo,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              commonFund
                  ? l10n.overviewBalanceExplainCommonFund
                  : l10n.overviewBalanceExplain,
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
            if (commonFund) ...[
              const SizedBox(height: 16),
              _FundHolderSummary(
                tripId: trip.id,
                nameById: nameById,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.fundDepositListTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _FundDepositsSection(
                trip: trip,
                deposits: deposits,
                tripCurrencies: tripCurrencies,
                nameById: nameById,
              ),
            ],
            for (final code in codes) ...[
              const SizedBox(height: 20),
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
                      if (commonFund)
                        _FundSummaryCard(
                          currencyCode: code,
                          totalDeposit: money(summary.totalDepositedMinor),
                          totalExpense: money(summary.totalExpensesMinor),
                          remainingFund: money(summary.potRemainingMinor),
                        )
                      else ...[
                        Text(
                          code,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.overviewTotalExpenses,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          money(summary.totalExpensesMinor),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        l10n.overviewBalancesTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (summary.balances.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(l10n.participantsEmpty),
                        )
                      else
                        for (final balance in summary.balances)
                          if (commonFund)
                            CommonFundBalanceCard(
                              title: nameById[balance.participantId] ??
                                  balance.participantId,
                              balance: balance,
                              money: money,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                            )
                          else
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

class _FundSummaryCard extends StatelessWidget {
  const _FundSummaryCard({
    required this.currencyCode,
    required this.totalDeposit,
    required this.totalExpense,
    required this.remainingFund,
  });

  final String currencyCode;
  final String totalDeposit;
  final String totalExpense;
  final String remainingFund;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currencyCode,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _FundStatRow(
              label: l10n.fundTotalDepositLabel,
              value: totalDeposit,
            ),
            const SizedBox(height: 10),
            _FundStatRow(
              label: l10n.fundTotalExpenseLabel,
              value: totalExpense,
            ),
            const SizedBox(height: 10),
            _FundStatRow(
              label: l10n.fundRemainingFundLabel,
              value: remainingFund,
              emphasize: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _FundStatRow extends StatelessWidget {
  const _FundStatRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = emphasize
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyLarge;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(value, style: valueStyle),
      ],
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
    final theme = Theme.of(context);
    final netLabel = balance.netMinor == 0
        ? l10n.balanceSettled
        : balance.netMinor > 0
        ? l10n.balanceShouldReceive(money(balance.netMinor))
        : l10n.balanceOwes(money(-balance.netMinor));

    final rows = <(String, String)>[
      (l10n.balancePaidLabel, money(balance.paidMinor)),
      (l10n.balanceShareLabel, money(balance.shareMinor)),
      (l10n.balanceSentLabel, money(balance.settlementSentMinor)),
      (l10n.balanceReceivedLabel, money(balance.settlementReceivedMinor)),
    ];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(netLabel, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 10),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              _FundStatRow(label: rows[i].$1, value: rows[i].$2),
            ],
          ],
        ),
      ),
    );
  }
}

class _FundHolderSummary extends ConsumerWidget {
  const _FundHolderSummary({
    required this.tripId,
    required this.nameById,
  });

  final String tripId;
  final Map<String, String> nameById;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final holderAsync = ref.watch(fundHolderCurrentProvider(tripId));

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        title: Text(l10n.fundHolderSectionTitle),
        subtitle: holderAsync.when(
          loading: () => Text(l10n.fundHolderUnassigned),
          error: (_, _) => Text(l10n.fundHolderUnassigned),
          data: (holder) {
            if (holder == null) return Text(l10n.fundHolderUnassigned);
            final name =
                nameById[holder.holderParticipantId] ??
                holder.holderParticipantId;
            return Text(
              '${l10n.fundHolderCurrentLabel}: $name',
              style: theme.textTheme.bodyMedium,
            );
          },
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.tripSettings(tripId)),
      ),
    );
  }
}

class _FundDepositsSection extends ConsumerWidget {
  const _FundDepositsSection({
    required this.trip,
    required this.deposits,
    required this.tripCurrencies,
    required this.nameById,
  });

  final Trip trip;
  final List<FundDeposit> deposits;
  final List<TripCurrency> tripCurrencies;
  final Map<String, String> nameById;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (deposits.isEmpty) {
      return Text(
        l10n.fundDepositEmpty,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    final sorted = [...deposits]..sort(
        (a, b) => b.depositDate.compareTo(a.depositDate),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < sorted.length; index++)
          Builder(
            builder: (context) {
              final deposit = sorted[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: NumberedListBadge(number: index + 1),
                title: Text(
                  nameById[deposit.participantId] ?? deposit.participantId,
                ),
                subtitle: Text(DateDisplay.format(deposit.depositDate)),
                trailing: Text(
                  formatMoneyWithRef(
                    ref,
                    minorUnits: deposit.amountMinor,
                    currencyCode: deposit.currencyCode,
                    minorUnit: minorUnitForTripCurrency(
                      currencyCode: deposit.currencyCode,
                      tripCurrencies: tripCurrencies,
                      fallbackMinorUnit: trip.currencyMinorUnit,
                    ),
                    symbolOverride: symbolForTripCurrency(
                      currencyCode: deposit.currencyCode,
                      tripCurrencies: tripCurrencies,
                    ),
                  ),
                ),
                onTap: () async {
                  await context.push(
                    AppRoutes.fundDepositEdit(trip.id, deposit.id),
                  );
                  ref.invalidate(fundDepositsByTripProvider(trip.id));
                  ref.invalidate(
                    multiCurrencyBalanceSummaryProvider(trip.id),
                  );
                },
                onLongPress: () => _deleteDeposit(context, ref, deposit),
              );
            },
          ),
      ],
    );
  }

  Future<void> _deleteDeposit(
    BuildContext context,
    WidgetRef ref,
    FundDeposit deposit,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.fundDepositDeleteTitle),
        content: Text(l10n.fundDepositDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result =
        await ref.read(fundDepositRepositoryProvider).delete(deposit.id);
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(fundDepositsByTripProvider(trip.id));
        ref.invalidate(multiCurrencyBalanceSummaryProvider(trip.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.fundDepositDeleted)),
        );
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureMessage(failure))),
        );
      },
    );
  }
}
