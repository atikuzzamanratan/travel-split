import 'package:flutter/material.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

class TripListTile extends StatelessWidget {
  const TripListTile({super.key, required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (trip.destination != null && trip.destination!.trim().isNotEmpty)
        trip.destination!.trim(),
      if (trip.startDate != null || trip.endDate != null) _dateRangeLabel(trip),
      trip.currencyCode,
    ];

    return ListTile(
      leading: CircleAvatar(
        child: Text(trip.name.isEmpty ? '?' : trip.name.characters.first),
      ),
      title: Text(trip.name),
      subtitle: subtitleParts.isEmpty ? null : Text(subtitleParts.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  String _dateRangeLabel(Trip trip) {
    final start = trip.startDate?.toIso();
    final end = trip.endDate?.toIso();
    if (start != null && end != null) {
      return '$start – $end';
    }
    return start ?? end ?? '';
  }
}
