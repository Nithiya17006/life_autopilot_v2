class WorkingHours {
  static const int startHour = 7;
  static const int endHour = 22;

  static DateTime clamp(DateTime time) {
    DateTime result = time;

    if (result.hour < startHour) {
      result = DateTime(
        result.year,
        result.month,
        result.day,
        startHour,
      );
    }

    if (result.hour >= endHour) {
      result = DateTime(
        result.year,
        result.month,
        result.day + 1,
        startHour,
      );
    }

    return result;
  }

  static bool isInsideWorkingHours(DateTime time) {
    return time.hour >= startHour &&
        time.hour < endHour;
  }
}