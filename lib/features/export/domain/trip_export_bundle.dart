/// In-memory export payload for one trip (text + CSV files).
final class TripExportBundle {
  const TripExportBundle({
    required this.tripName,
    required this.exportedAtUtc,
    required this.textSummary,
    required this.files,
  });

  final String tripName;
  final DateTime exportedAtUtc;
  final String textSummary;
  final List<TripExportFile> files;
}

final class TripExportFile {
  const TripExportFile({required this.fileName, required this.contents});

  final String fileName;
  final String contents;
}
