import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travelsplit/features/export/data/trip_share_service.dart';
import 'package:travelsplit/features/export/domain/trip_export_builder.dart';

final tripExportBuilderProvider = Provider<TripExportBuilder>((ref) {
  return const TripExportBuilder();
});

final tripShareServiceProvider = Provider<TripShareService>((ref) {
  return const TripShareService();
});
