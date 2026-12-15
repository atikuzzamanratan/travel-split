import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/features/funds/domain/fund_holder_assignment.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class TripSettingsScreen extends ConsumerWidget {
  const TripSettingsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripAsync = ref.watch(tripProvider(tripId));

    return tripAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.tripSettingsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.tripSettingsTitle)),
        body: Center(child: Text(failureMessage(error))),
      ),
      data: (trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.tripSettingsTitle)),
            body: Center(child: Text(l10n.tripNotFound)),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(l10n.tripSettingsTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.tripSettingsEditDetails),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.tripEdit(tripId)),
              ),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                l10n.tripFundingModelLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                trip.usesCommonFund
                    ? l10n.fundingModelCommonFund
                    : l10n.fundingModelPayAsYouGo,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                l10n.tripFundingModelLockedHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _TripCurrenciesSection(trip: trip),
              if (trip.usesCommonFund) ...[
                const SizedBox(height: 24),
                _FundHolderSection(tripId: tripId),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TripCurrenciesSection extends ConsumerWidget {
  const _TripCurrenciesSection({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripCurrencies =
        ref.watch(tripCurrenciesProvider(trip.id)).asData?.value ?? [];
    final custom = ref.watch(customCurrenciesProvider);
    final catalog = [
      ...SupportedCurrencies.all,
      ...custom,
      if (!SupportedCurrencies.all.any((c) => c.code == trip.currencyCode) &&
          !custom.any((c) => c.code == trip.currencyCode))
        SupportedCurrencies.byCode(trip.currencyCode),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tripSettingsCurrenciesSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.tripSettingsCurrenciesHint,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        for (final currency in tripCurrencies)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              currency.symbol == null || currency.symbol!.trim().isEmpty
                  ? currency.currencyCode
                  : '${currency.displayMark} ${currency.currencyCode}',
            ),
            trailing: currency.currencyCode == trip.currencyCode
                ? Chip(
                    label: Text(l10n.tripCardCurrencyLabel),
                    visualDensity: VisualDensity.compact,
                  )
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _removeCurrency(context, ref, currency),
                  ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => _addCurrency(context, ref, catalog, tripCurrencies),
            icon: const Icon(Icons.add),
            label: Text(l10n.tripCurrenciesAdd),
          ),
        ),
      ],
    );
  }

  Future<void> _removeCurrency(
    BuildContext context,
    WidgetRef ref,
    TripCurrency currency,
  ) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(tripCurrencyRepositoryProvider).remove(
          tripId: trip.id,
          currencyCode: currency.currencyCode,
        );
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(tripCurrenciesProvider(trip.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.tripCurrencyRemoved)),
        );
      },
      onFailure: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.tripCurrencyInUse)),
        );
      },
    );
  }

  Future<void> _addCurrency(
    BuildContext context,
    WidgetRef ref,
    List<CurrencyDefinition> catalog,
    List<TripCurrency> existing,
  ) async {
    final l10n = AppLocalizations.of(context);
    final existingCodes = {for (final c in existing) c.currencyCode};
    final available = [
      for (final currency in catalog)
        if (!existingCodes.contains(currency.code)) currency,
    ];
    if (available.isEmpty) return;

    final selected = await showModalBottomSheet<CurrencyDefinition>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final currency in available)
              ListTile(
                title: Text(
                  currency.hasSymbol
                      ? '${currency.displayMark} ${currency.code}'
                      : currency.code,
                ),
                onTap: () => Navigator.pop(context, currency),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !context.mounted) return;

    final result = await ref.read(tripCurrencyRepositoryProvider).add(
          tripId: trip.id,
          currencyCode: selected.code,
          currencyMinorUnit: selected.minorUnit,
          symbol: selected.hasSymbol ? selected.symbol : null,
        );
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(tripCurrenciesProvider(trip.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.tripCurrencyAdded)),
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

class _FundHolderSection extends ConsumerWidget {
  const _FundHolderSection({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final participants =
        ref.watch(participantsByTripProvider(tripId)).asData?.value ?? [];
    final active = [
      for (final p in participants)
        if (!p.hasLeft) p,
    ];
    final nameById = {for (final p in participants) p.id: p.displayName};
    final currentAsync = ref.watch(fundHolderCurrentProvider(tripId));
    final historyAsync = ref.watch(fundHolderHistoryProvider(tripId));
    final current = currentAsync.asData?.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.fundHolderSectionTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.fundHolderSectionHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.fundHolderCurrentLabel),
          subtitle: Text(
            current == null
                ? l10n.fundHolderUnassigned
                : (nameById[current.holderParticipantId] ??
                    current.holderParticipantId),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: active.isEmpty
                ? null
                : () => _pickHolder(
                      context,
                      ref,
                      active: active,
                      current: current,
                    ),
            icon: Icon(
              current == null
                  ? Icons.person_add_alt_1
                  : Icons.swap_horiz,
            ),
            label: Text(
              current == null
                  ? l10n.fundHolderAssignCta
                  : l10n.fundHolderTransferCta,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.fundHolderHistoryTitle,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        historyAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(failureMessage(error)),
          data: (history) {
            if (history.isEmpty) {
              return Text(
                l10n.fundHolderHistoryEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            }
            return Column(
              children: [
                for (final entry in history)
                  _HolderHistoryTile(
                    entry: entry,
                    nameById: nameById,
                    isCurrent: current?.id == entry.id,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _pickHolder(
    BuildContext context,
    WidgetRef ref, {
    required List<Participant> active,
    required FundHolderAssignment? current,
  }) async {
    final l10n = AppLocalizations.of(context);
    final candidates = [
      for (final p in active)
        if (current == null || p.id != current.holderParticipantId) p,
    ];
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.fundHolderSameMember)),
      );
      return;
    }

    final selected = await showModalBottomSheet<Participant>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                l10n.fundHolderPickTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final p in candidates)
              ListTile(
                title: Text(p.displayName),
                onTap: () => Navigator.pop(context, p),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !context.mounted) return;

    final result = await ref.read(fundHolderRepositoryProvider).assign(
          tripId: tripId,
          holderParticipantId: selected.id,
        );
    if (!context.mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(fundHolderCurrentProvider(tripId));
        ref.invalidate(fundHolderHistoryProvider(tripId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.fundHolderAssigned)),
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

class _HolderHistoryTile extends StatelessWidget {
  const _HolderHistoryTile({
    required this.entry,
    required this.nameById,
    required this.isCurrent,
  });

  final FundHolderAssignment entry;
  final Map<String, String> nameById;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final holderName =
        nameById[entry.holderParticipantId] ?? entry.holderParticipantId;
    final previous = entry.previousHolderParticipantId;
    final detail = previous == null
        ? l10n.fundHolderHistoryAssigned
        : l10n.fundHolderHistoryTransferred(
            nameById[previous] ?? previous,
          );

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(holderName),
      subtitle: Text(
        '$detail · ${DateDisplay.formatDateTime(entry.startedAt)}',
      ),
      trailing: isCurrent
          ? Chip(
              label: Text(l10n.fundHolderCurrentLabel),
              visualDensity: VisualDensity.compact,
            )
          : null,
    );
  }
}
