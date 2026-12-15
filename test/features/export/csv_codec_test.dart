import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/export/domain/csv_codec.dart';

void main() {
  test('escapes commas quotes and newlines', () {
    expect(CsvCodec.escape('plain'), 'plain');
    expect(CsvCodec.escape('a,b'), '"a,b"');
    expect(CsvCodec.escape('say "hi"'), '"say ""hi"""');
    expect(CsvCodec.escape('line1\nline2'), '"line1\nline2"');
  });

  test('builds utf-8 bom document', () {
    final doc = CsvCodec.document([
      ['name', 'amount'],
      ['Alice', '10.00'],
      ['Bob, Jr.', '5.50'],
    ]);
    expect(doc.startsWith('\uFEFF'), isTrue);
    expect(doc, contains('name,amount'));
    expect(doc, contains('"Bob, Jr.",5.50'));
    expect(doc.endsWith('\n'), isTrue);
  });
}
