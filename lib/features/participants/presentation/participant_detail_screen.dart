import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/format_money_ref.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/balances/presentation/common_fund_balance_card.dart';
import 'package:travelsplit/features/expenses/presentation/category_labels.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

/// Full trip participation summary for one member.
class ParticipantDetailScreen extends ConsumerWidget {
  const ParticipantDetailScreen({
    super.key,
    required this.tripId,
    required this.participantId,
  });

  final String tripId;
  final String participantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripAsync = ref.watch(tripProvider(tripId));
    final participantsAsync = ref.watch(participantsByTripProvider(tripId));
    final expensesAsync = ref.watch(expensesByTripProvider(tripId));
    final settlementsAsync = ref.watch(settlementsByTripProvider(tripId));
    final depositsAsync = ref.watch(fundDepositsByTripProvider(tripId));
    final multiAsync = ref.watch(multiCurrencyBalanceSummaryProvider(tripId));
    final currenciesAsync = ref.watch(tripCurrenciesProvider(tripId));
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    final loading = tripAsync.isLoading ||
        participantsAsync.isLoading ||
        expensesAsync.isLoading ||
        settlementsAsync.isLoading ||
        multiAsync.isLoading;

    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.participantDetailTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final error = tripAsync.error ??
        participantsAsync.error ??
        expensesAsync.error ??
        settlementsAsync.error ??
        multiAsync.error;
    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.participantDetailTitle)),
        body: Center(child: Text(failureMessage(error))),
      );
    }

    final trip = tripAsync.asData?.value;
    final participants = participantsAsync.asData?.value ?? [];
    final participant = participants
        .where((p) => p.id == participantId)
        .firstOrNull;
    if (trip == null || participant == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.participantDetailTitle)),
        body: Center(child: Text(l10n.participantNotFound)),
      );
    }

    final nameById = {for (final p in participants) p.id: p.displayName};
    final expenses = expensesAsync.asData?.value ?? [];
    final settlements = settlementsAsync.asData?.value ?? [];
    final deposits = depositsAsync.asData?.value ?? [];
    final tripCurrencies = currenciesAsync.asData?.value ?? [];
    final categories = categoriesAsync.asData?.value ?? [];
    final multi = multiAsync.asData?.value;
    final commonFund = trip.fundingModel == FundingModel.commonFund;

    final paidExpenses = [
      for (final e in expenses)
        if (e.payerParticipantId == participantId) e,
    ];
    final shareExpenses = [
      for (final e in expenses)
        if (e.allocations.any((a) => a.participantId == participantId)) e,
    ];
    final memberSettlements = [
      for (final s in settlements)
        if (s.fromParticipantId == participantId ||
            s.toParticipantId == participantId)
          s,
    ];
    final memberDeposits = [
      for (final d in deposits)
        if (d.participantId == participantId) d,
    ];

    String money(int amountMinor, String currencyCode) {
      return formatMoneyWithRef(
        ref,
        minorUnits: amountMinor,
        currencyCode: currencyCode,
        minorUnit: minorUnitForTripCurrency(
          currencyCode: currencyCode,
          tripCurrencies: tripCurrencies,
          fallbackMinorUnit: trip.currencyMinorUnit,
        ),
        symbolOverride: symbolForTripCurrency(
          currencyCode: currencyCode,
          tripCurrencies: tripCurrencies,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(participant.displayName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.participantDetailProfile,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: l10n.participantNameLabel,
                    value: participant.displayName,
                  ),
                  _InfoRow(
                    label: l10n.tripStatusChange,
                    value: participant.hasLeft
                        ? l10n.listFilterLeft
                        : l10n.listFilterActive,
                  ),
                  if (participant.leftOn != null)
                    _InfoRow(
                      label: l10n.participantLeaveDateLabel,
                      value: DateDisplay.format(participant.leftOn!),
                    ),
                  if (participant.note != null &&
                      participant.note!.trim().isNotEmpty)
                    _InfoRow(
                      label: l10n.participantNoteLabel,
                      value: participant.note!.trim(),
                    ),
                  _InfoRow(
                    label: l10n.tripCardFundingLabel,
                    value: commonFund
                        ? l10n.fundingModelCommonFund
                        : l10n.fundingModelPayAsYouGo,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.overviewBalancesTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (multi == null || multi.currencyCodes.isEmpty)
            Text(l10n.balanceSettled)
          else
            for (final code in multi.currencyCodes) ...[
              Builder(
                builder: (context) {
                  final summary = multi.forCurrency(code);
                  final balance = summary?.balances
                      .where((b) => b.participantId == participantId)
                      .firstOrNull;
                  if (balance == null) {
                    return const SizedBox.shrink();
                  }
                  if (commonFund) {
                    return CommonFundBalanceCard(
                      title: code,
                      balance: balance,
                      money: (minor) => money(minor, code),
                    );
                  }

                  final netLabel = balance.netMinor == 0
                      ? l10n.balanceSettled
                      : balance.netMinor > 0
                      ? l10n.balanceShouldReceive(
                          money(balance.netMinor, code),
                        )
                      : l10n.balanceOwes(money(-balance.netMinor, code));
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            code,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(netLabel),
                          const SizedBox(height: 10),
                          Text(
                            l10n.balanceBreakdown(
                              money(balance.paidMinor, code),
                              money(balance.shareMinor, code),
                              money(balance.settlementSentMinor, code),
                              money(balance.settlementReceivedMinor, code),
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          if (commonFund) ...[
            const SizedBox(height: 12),
            Text(
              l10n.fundDepositListTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (memberDeposits.isEmpty)
              Text(
                l10n.fundDepositEmpty,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final deposit in memberDeposits)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(DateDisplay.format(deposit.depositDate)),
                  trailing: Text(
                    money(deposit.amountMinor, deposit.currencyCode),
                  ),
                  subtitle: deposit.note == null || deposit.note!.trim().isEmpty
                      ? null
                      : Text(deposit.note!),
                ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.participantDetailPaidExpenses,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (paidExpenses.isEmpty)
            Text(
              l10n.participantDetailNone,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final expense in paidExpenses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(expense.title),
                subtitle: Text(
                  [
                    DateDisplay.formatWithTime(
                      expense.expenseDate,
                      expense.expenseTimeMinutes,
                    ),
                    ...categories
                        .where((c) => c.id == expense.categoryId)
                        .map((c) => categoryLabel(l10n, c.nameKey)),
                  ].join(' · '),
                ),
                trailing: Text(
                  money(expense.amountMinor, expense.currencyCode),
                ),
              ),
          const SizedBox(height: 12),
          Text(
            l10n.participantDetailSharedExpenses,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (shareExpenses.isEmpty)
            Text(
              l10n.participantDetailNone,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final expense in shareExpenses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(expense.title),
                subtitle: Text(
                  [
                    DateDisplay.formatWithTime(
                      expense.expenseDate,
                      expense.expenseTimeMinutes,
                    ),
                    money(
                      expense.allocations
                          .where((a) => a.participantId == participantId)
                          .fold<int>(0, (s, a) => s + a.amountMinor),
                      expense.currencyCode,
                    ),
                  ].join(' · '),
                ),
                trailing: Text(
                  money(expense.amountMinor, expense.currencyCode),
                ),
              ),
          const SizedBox(height: 12),
          Text(
            l10n.participantDetailSettlements,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (memberSettlements.isEmpty)
            Text(
              l10n.participantDetailNone,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final settlement in memberSettlements)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.settleTransferPair(
                    nameById[settlement.fromParticipantId] ??
                        settlement.fromParticipantId,
                    nameById[settlement.toParticipantId] ??
                        settlement.toParticipantId,
                  ),
                ),
                subtitle: Text(DateDisplay.format(settlement.settlementDate)),
                trailing: Text(
                  money(settlement.amountMinor, settlement.currencyCode),
                ),
              ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
