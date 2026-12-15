import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/features/trips/presentation/trip_list_tile.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class ArchivedTripsScreen extends ConsumerWidget {
  const ArchivedTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripsAsync = ref.watch(archivedTripsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tripsArchivedTitle)),
      body: tripsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(failureMessage(error), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(archivedTripsProvider),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
        data: (trips) {
          if (trips.isEmpty) {
            return Center(child: Text(l10n.tripsArchivedEmpty));
          }
          return ListView.separated(
            itemCount: trips.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final trip = trips[index];
              return TripListTile(
                trip: trip,
                onTap: () => context.push(AppRoutes.tripDetail(trip.id)),
              );
            },
          );
        },
      ),
    );
  }
}
