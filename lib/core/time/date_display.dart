import 'package:travelsplit/core/time/date_only.dart';

/// Human-readable date helpers for UI (e.g. `02 Jan 2026`).
abstract final class DateDisplay {
  static const _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String format(DateOnly date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${_months[date.month - 1]} ${date.year}';
  }

  static String? range(DateOnly? start, DateOnly? end) {
    if (start == null && end == null) return null;
    if (start != null && end != null) {
      return '${format(start)} - ${format(end)}';
    }
    return format(start ?? end!);
  }

  /// Inclusive day count when both dates exist; otherwise null.
  static int? inclusiveDays(DateOnly? start, DateOnly? end) {
    if (start == null || end == null) return null;
    final startUtc = start.toUtcDateTime();
    final endUtc = end.toUtcDateTime();
    if (endUtc.isBefore(startUtc)) return null;
    return endUtc.difference(startUtc).inDays + 1;
  }
}
