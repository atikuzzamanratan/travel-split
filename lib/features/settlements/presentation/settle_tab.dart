import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_suggestion.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

class SettleTab extends ConsumerWidget {
  const SettleTab({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final suggestionsAsync = ref.watch(settlementSuggestionsProvider(trip.id));
    final settlementsAsync = ref.watch(settlementsByTripProvider(trip.id));
    final participantsAsync = ref.watch(participantsByTripProvider(trip.id));
    final participants = participantsAsync.asData?.value ?? [];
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
          l10n.settleHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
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
                    amountLabel:
                        '${money(suggestion.amountMinor)} ${trip.currencyCode}',
                    onRecord: () async {
                      await context.push(
                        AppRoutes.settlementNew(
                          trip.id,
                          fromId: suggestion.fromParticipantId,
                          toId: suggestion.toParticipantId,
                          amountMinor: suggestion.amountMinor,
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
            if (settlements.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.settleHistoryEmpty),
              );
            }
            return Column(
              children: [
                for (final settlement in settlements)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.settleTransferLine(
                        nameById[settlement.fromParticipantId] ??
                            settlement.fromParticipantId,
                        nameById[settlement.toParticipantId] ??
                            settlement.toParticipantId,
                        '${money(settlement.amountMinor)} ${trip.currencyCode}',
                      ),
                    ),
                    subtitle: Text(
                      [
                        settlement.settlementDate.toIso(),
                        if (settlement.note != null &&
                            settlement.note!.trim().isNotEmpty)
                          settlement.note!,
                        l10n.settleRecordedLabel,
                      ].join(' · '),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await context.push(
                            AppRoutes.settlementEdit(trip.id, settlement.id),
                          );
                          _invalidate(ref, trip.id);
                        } else if (value == 'delete') {
                          await _deleteSettlement(context, ref, settlement);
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
        _invalidate(ref, trip.id);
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
    required this.onRecord,
  });

  final SettlementSuggestion suggestion;
  final String fromName;
  final String toName;
  final String amountLabel;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(l10n.settleTransferLine(fromName, toName, amountLabel)),
        subtitle: Text(l10n.settleSuggestionLabel),
        trailing: FilledButton(
          onPressed: onRecord,
          child: Text(l10n.settleMarkRecorded),
        ),
      ),
    );
  }
}
