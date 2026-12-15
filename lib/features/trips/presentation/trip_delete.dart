import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/trips/data/trip_cover_store.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

/// Confirms, then permanently deletes [trip] and its cover image.
///
/// Returns `true` when the trip was deleted.
Future<bool> confirmAndDeleteTrip({
  required BuildContext context,
  required WidgetRef ref,
  required Trip trip,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        title: Text(l10n.tripDeleteTitle),
        content: Text(l10n.tripDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.tripDeleteConfirm),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return false;

  final result = await ref.read(tripRepositoryProvider).delete(trip.id);
  if (!context.mounted) return false;

  if (result.isFailure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(failureMessage(result.failureOrNull!))),
    );
    return false;
  }

  await TripCoverStore.deleteCover(trip.coverImagePath);
  refreshTripLists(ref);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.tripDeletedMessage)),
    );
  }
  return true;
}
