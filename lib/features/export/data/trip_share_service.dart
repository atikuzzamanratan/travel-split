import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:travelsplit/features/export/domain/trip_export_bundle.dart';

/// Platform share sheet for trip text and CSV files.
final class TripShareService {
  const TripShareService();

  Future<void> shareText(String text, {String? subject}) {
    return SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }

  Future<void> shareCsvFiles(TripExportBundle bundle, {String? subject}) async {
    final dir = await getTemporaryDirectory();
    final exportDir = Directory(
      p.join(
        dir.path,
        'travelsplit_export_${bundle.exportedAtUtc.millisecondsSinceEpoch}',
      ),
    );
    await exportDir.create(recursive: true);

    final files = <XFile>[];
    for (final file in bundle.files) {
      final path = p.join(exportDir.path, file.fileName);
      await File(path).writeAsString(file.contents);
      files.add(XFile(path, mimeType: 'text/csv', name: file.fileName));
    }

    await SharePlus.instance.share(
      ShareParams(files: files, subject: subject, text: subject),
    );
  }
}
