/// Calendar date without time-of-day or timezone offset.
final class DateOnly implements Comparable<DateOnly> {
  const DateOnly(this.year, this.month, this.day)
    : assert(year > 0),
      assert(month >= 1 && month <= 12),
      assert(day >= 1 && day <= 31);

  final int year;
  final int month;
  final int day;

  factory DateOnly.fromDateTime(DateTime dateTime) {
    final local = DateTime(dateTime.year, dateTime.month, dateTime.day);
    return DateOnly(local.year, local.month, local.day);
  }

  factory DateOnly.today() => DateOnly.fromDateTime(DateTime.now());

  /// Parses `YYYY-MM-DD`.
  factory DateOnly.parseIso(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid DateOnly: $value');
    }
    return DateOnly(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  String toIso() {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$year-$m-$d';
  }

  DateTime toUtcDateTime() => DateTime.utc(year, month, day);

  @override
  int compareTo(DateOnly other) {
    final byYear = year.compareTo(other.year);
    if (byYear != 0) return byYear;
    final byMonth = month.compareTo(other.month);
    if (byMonth != 0) return byMonth;
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is DateOnly &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
