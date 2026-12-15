/// Minutes since local midnight (0–1439) for expense timestamps.
abstract final class TimeOfDayMinutes {
  static const midnight = 0;

  static int clamp(int minutes) {
    if (minutes < 0) return 0;
    if (minutes > 1439) return 1439;
    return minutes;
  }

  static int fromHourMinute(int hour, int minute) =>
      clamp(hour * 60 + minute);

  static int fromDateTime(DateTime value) =>
      fromHourMinute(value.hour, value.minute);

  static int now() => fromDateTime(DateTime.now());

  static int hourOf(int minutes) => clamp(minutes) ~/ 60;

  static int minuteOf(int minutes) => clamp(minutes) % 60;

  /// `h:mm AM/PM` (e.g. `11:59 PM`).
  static String format(int minutes) {
    final hour24 = hourOf(minutes);
    final minute = minuteOf(minutes).toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }
}
