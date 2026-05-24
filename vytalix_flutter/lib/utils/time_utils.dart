class TimeUtils {
  static String formatTo12Hour(String? time) {
    if (time == null || time.isEmpty) return 'Scheduled';
    try {
      final parts = time.split(':');
      if (parts.isEmpty) return time;
      int hour = int.parse(parts[0]);
      int minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      final period = hour >= 12 ? 'PM' : 'AM';
      if (hour > 12) hour -= 12;
      if (hour == 0) hour = 12;
      final minStr = minute.toString().padLeft(2, '0');
      return '$hour:$minStr $period';
    } catch (e) {
      return time;
    }
  }
}
