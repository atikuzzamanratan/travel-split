import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trip_cover_image.dart';
import 'package:travelsplit/features/trips/presentation/trip_info_details.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class TripListTile extends ConsumerWidget {
  const TripListTile({
    super.key,
    required this.trip,
    required this.onTap,
    this.onToggleStatus,
    this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currenciesAsync = ref.watch(tripCurrenciesProvider(trip.id));
    final tripCurrencies = currenciesAsync.asData?.value ?? [];
    final membersAsync = ref.watch(participantsByTripProvider(trip.id));
    final memberCount = membersAsync.asData?.value.length;

    final currencyMarks = <String>{
      if (tripCurrencies.isEmpty)
        SupportedCurrencies.displayMarkFor(trip.currencyCode),
      for (final currency in tripCurrencies) currency.displayMark,
    }.join(' · ');

    final isArchived = trip.status == TripStatus.archived;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TripCoverImage(
                    tripName: trip.name,
                    coverImagePath: trip.coverImagePath,
                    radius: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _StatusChip(active: !isArchived),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TripInfoDetails(
                trip: trip,
                currencyMarks: currencyMarks,
                variant: TripInfoVariant.home,
                memberCount: memberCount,
              ),
              if (onToggleStatus != null || onDelete != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (onToggleStatus != null)
                      OutlinedButton.icon(
                        onPressed: onToggleStatus,
                        icon: Icon(
                          isArchived
                              ? Icons.unarchive_outlined
                              : Icons.archive_outlined,
                          size: 18,
                        ),
                        label: Text(
                          isArchived
                              ? l10n.tripRestoreAction
                              : l10n.tripArchiveAction,
                        ),
                      ),
                    if (onDelete != null)
                      OutlinedButton.icon(
                        onPressed: onDelete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          side: BorderSide(color: theme.colorScheme.error),
                        ),
                        icon: const Icon(Icons.delete_forever_outlined, size: 18),
                        label: Text(l10n.tripDeleteAction),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bg = active
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest;
    final fg = active
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        active ? l10n.tripStatusActive : l10n.tripStatusArchived,
        style: theme.textTheme.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
