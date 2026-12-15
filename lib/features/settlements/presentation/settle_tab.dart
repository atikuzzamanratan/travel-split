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
import 'package:travelsplit/core/widgets/multi_line_list_subtitle.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class SettleTab extends ConsumerStatefulWidget {
  const SettleTab({super.key, required this.trip});

  final Trip trip;

  @override
  ConsumerState<SettleTab> createState() => _SettleTabState();
}

class _SettleTabState extends ConsumerState<SettleTab> {
  String? _selectedCurrency;

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final l10n = AppLocalizations.of(context);
    final currenciesAsync = ref.watch(tripCurrenciesProvider(trip.id));
    final settlementsAsync = ref.watch(settlementsByTripProvider(trip.id));
    final participantsAsync = ref.watch(participantsByTripProvider(trip.id));
    final multiAsync = ref.watch(multiCurrencyBalanceSummaryProvider(trip.id));
    final participants = participantsAsync.asData?.value ?? [];
    final nameById = {for (final p in participants) p.id: p.displayName};
    final tripCurrencies = currenciesAsync.asData?.value ?? [];

    final currencyCodes = <String>{
      trip.currencyCode,
      for (final c in tripCurrencies) c.currencyCode,
      for (final s in settlementsAsync.asData?.value ?? []) s.currencyCode,
      ...?multiAsync.asData?.value.currencyCodes,
    }.toList()
      ..sort();

    final selected = _selectedCurrency ??
        (currencyCodes.contains(trip.currencyCode)
            ? trip.currencyCode
            : currencyCodes.firstOrNull ?? trip.currencyCode);

    final suggestionsAsync = ref.watch(
      settlementSuggestionsForCurrencyProvider(
        CurrencyBalanceKey(trip.id, selected),
      ),
    );

    final minor = minorUnitForTripCurrency(
      currencyCode: selected,
      tripCurrencies: tripCurrencies,
      fallbackMinorUnit: trip.currencyMinorUnit,
    );
    final symbol = symbolForTripCurrency(
      currencyCode: selected,
      tripCurrencies: tripCurrencies,
    );

    String money(int amountMinor) => formatMoneyWithRef(
      ref,
      minorUnits: amountMinor,
      currencyCode: selected,
      minorUnit: minor,
      symbolOverride: symbol,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        Text(
          l10n.settleHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        if (currencyCodes.length > 1) ...[
          const SizedBox(height: 12),
          Text(l10n.settleCurrencyFilter),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<String>(
              segments: [
                for (final code in currencyCodes)
                  ButtonSegment(value: code, label: Text(code)),
              ],
              selected: {selected},
              onSelectionChanged: (value) {
                setState(() => _selectedCurrency = value.first);
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.settleSuggestionsTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        suggestionsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text(failureMessage(error)),
          data: (suggestions) {
            if (suggestions.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.settleSuggestionsEmpty),
              );
            }
            return Column(
              children: [
                for (final suggestion in suggestions)
                  _SuggestionTile(
                    suggestion: suggestion,
                    fromName:
                        nameById[suggestion.fromParticipantId] ??
                        suggestion.fromParticipantId,
                    toName:
                        nameById[suggestion.toParticipantId] ??
                        suggestion.toParticipantId,
                    amountLabel: money(suggestion.amountMinor),
                    onLogPayment: () async {
                      await context.push(
                        AppRoutes.settlementNew(
                          trip.id,
                          fromId: suggestion.fromParticipantId,
                          toId: suggestion.toParticipantId,
                          amountMinor: suggestion.amountMinor,
                          currencyCode: selected,
                        ),
                      );
                      _invalidate(ref, trip.id);
                    },
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          l10n.settleHistoryTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        settlementsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text(failureMessage(error)),
          data: (settlements) {
            final byCurrency = [
              for (final s in settlements)
                if (s.currencyCode == selected) s,
            ];
            if (byCurrency.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.settleHistoryEmpty),
              );
            }

            final sorted = [...byCurrency]
              ..sort((a, b) => b.settlementDate.compareTo(a.settlementDate));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < sorted.length; index++)
                  Builder(
                    builder: (context) {
                      final settlement = sorted[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        isThreeLine: true,
                        leading: NumberedListBadge(number: index + 1),
                        title: Text(
                          l10n.settleTransferPair(
                            nameById[settlement.fromParticipantId] ??
                                settlement.fromParticipantId,
                            nameById[settlement.toParticipantId] ??
                                settlement.toParticipantId,
                          ),
                        ),
                        subtitle: MultiLineListSubtitle(
                          lines: [
                            money(settlement.amountMinor),
                            DateDisplay.format(settlement.settlementDate),
                            if (settlement.note != null &&
                                settlement.note!.trim().isNotEmpty)
                              settlement.note!,
                            l10n.settleRecordedLabel,
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await context.push(
                                AppRoutes.settlementEdit(
                                  trip.id,
                                  settlement.id,
                                ),
                              );
                              _invalidate(ref, trip.id);
                            } else if (value == 'delete') {
                              await _deleteSettlement(
                                context,
                                ref,
                                settlement,
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(l10n.commonEdit),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(l10n.commonDelete),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  void _invalidate(WidgetRef ref, String tripId) {
    ref.invalidate(settlementsByTripProvider(tripId));
    ref.invalidate(multiCurrencyBalanceSummaryProvider(tripId));
    ref.invalidate(tripBalanceSummaryProvider(tripId));
    ref.invalidate(settlementSuggestionsProvider(tripId));
  }

  Future<void> _deleteSettlement(
    BuildContext context,
    WidgetRef ref,
    Settlement settlement,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settleDeleteTitle),
        content: Text(l10n.settleDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await ref
        .read(settlementRepositoryProvider)
        .delete(settlement.id);
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        _invalidate(ref, widget.trip.id);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.settleDeletedMessage)));
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.fromName,
    required this.toName,
    required this.amountLabel,
    required this.onLogPayment,
  });

  final SettlementSuggestion suggestion;
  final String fromName;
  final String toName;
  final String amountLabel;
  final VoidCallback onLogPayment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        isThreeLine: true,
        title: Text(l10n.settleTransferPair(fromName, toName)),
        subtitle: MultiLineListSubtitle(
          lines: [amountLabel, l10n.settleSuggestionLabel],
        ),
        trailing: FilledButton(
          onPressed: onLogPayment,
          child: Text(l10n.settleMarkRecorded),
        ),
      ),
    );
  }
}
