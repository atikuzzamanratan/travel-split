import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/time/time_of_day_minutes.dart';

/// Human-readable date helpers for UI (e.g. `31/12/2000`).
abstract final class DateDisplay {
  /// `DD/MM/YYYY`
  static String format(DateOnly date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  /// e.g. `31/12/2000 11:59 PM`
  static String formatWithTime(DateOnly date, int timeMinutes) {
    return '${format(date)} ${TimeOfDayMinutes.format(timeMinutes)}';
  }

  static String? range(DateOnly? start, DateOnly? end) {
    if (start == null && end == null) return null;
    if (start != null && end != null) {
      return '${format(start)} - ${format(end)}';
    }
    return format(start ?? end!);
  }

  /// Dates with optional inclusive day count label,
  /// e.g. `16/12/2026 - 19/12/2026 (4 days)`.
  static String? rangeWithDayCount(
    DateOnly? start,
    DateOnly? end, {
    required String Function(int days) daysLabel,
  }) {
    final base = range(start, end);
    if (base == null) return null;
    final days = inclusiveDays(start, end);
    if (days == null) return base;
    return '$base (${daysLabel(days)})';
  }

  /// Inclusive day count when both dates exist; otherwise null.
  static int? inclusiveDays(DateOnly? start, DateOnly? end) {
    if (start == null || end == null) return null;
    final startUtc = start.toUtcDateTime();
    final endUtc = end.toUtcDateTime();
    if (endUtc.isBefore(startUtc)) return null;
    return endUtc.difference(startUtc).inDays + 1;
  }

  /// Formats a [DateTime] in local time as `DD/MM/YYYY h:mm AM/PM`.
  static String formatDateTime(DateTime value) {
    final local = value.toLocal();
    final date = DateOnly.fromDateTime(local);
    final minutes = TimeOfDayMinutes.fromDateTime(local);
    return formatWithTime(date, minutes);
  }
}
