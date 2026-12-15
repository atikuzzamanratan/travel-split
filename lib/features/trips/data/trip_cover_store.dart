import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copies a picked image into app documents for a trip cover.
abstract final class TripCoverStore {
  static Future<String> saveCover({
    required String tripId,
    required String sourcePath,
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'trip_covers'));
    await dir.create(recursive: true);
    final ext = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final dest = p.join(dir.path, '$tripId$ext');
    final existing = Directory(dir.path)
        .listSync()
        .whereType<File>()
        .where((f) => p.basenameWithoutExtension(f.path) == tripId);
    for (final file in existing) {
      await file.delete();
    }
    await File(sourcePath).copy(dest);
    return dest;
  }

  static Future<void> deleteCover(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
