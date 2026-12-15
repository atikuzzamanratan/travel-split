/// RFC 4180-style CSV helpers (UTF-8 friendly).
abstract final class CsvCodec {
  static String escape(Object? value) {
    final text = value?.toString() ?? '';
    final needsQuotes =
        text.contains(',') ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r');
    if (!needsQuotes) {
      return text;
    }
    return '"${text.replaceAll('"', '""')}"';
  }

  static String row(Iterable<Object?> cells) => cells.map(escape).join(',');

  /// UTF-8 BOM + newline-terminated rows for Excel-friendly imports.
  static String document(Iterable<Iterable<Object?>> rows) {
    final body = rows.map(row).join('\n');
    return '\uFEFF$body\n';
  }
}
