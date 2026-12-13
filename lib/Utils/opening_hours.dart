// Reads opening hours written like "Generally 7:00 AM – 4:00 PM" or
// "Sun, Mon: 9:00 AM – 6:00 PM\nWed & Sat: 9:00 AM – 9:00 PM".

const _days = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"];
final _range = RegExp(
  r"(\d{1,2}):(\d{2})\s*(AM|PM)\s*[–-]\s*(\d{1,2}):(\d{2})\s*(AM|PM)",
  caseSensitive: false,
);

int _minutes(String h, String m, String ampm) {
  var hour = int.parse(h) % 12;
  if (ampm.toUpperCase() == "PM") hour += 12;
  return hour * 60 + int.parse(m);
}

/// Current time in Egypt (UTC+2, UTC+3 in summer time: late April to late
/// October).
DateTime egyptNow([DateTime? utc]) {
  final u = (utc ?? DateTime.now()).toUtc();
  final summer =
      (u.month > 4 && u.month < 10) ||
      (u.month == 4 && u.day >= 25) ||
      (u.month == 10 && u.day <= 29);
  return u.add(Duration(hours: summer ? 3 : 2));
}

/// true / false when the hours say; null when they are missing or unclear.
bool? isOpenAt(String? hours, DateTime egyptTime) {
  if (hours == null) return null;
  final today = _days[egyptTime.weekday - 1];
  final now = egyptTime.hour * 60 + egyptTime.minute;
  String? line;
  for (final l in hours.split("\n")) {
    final lower = l.toLowerCase();
    final namesDays = _days.any(lower.contains);
    if (!namesDays || lower.contains(today)) {
      line = l;
      if (namesDays) break; // a line for exactly today wins
    }
  }
  final m = line == null ? null : _range.firstMatch(line);
  if (m == null) return null;
  final open = _minutes(m[1]!, m[2]!, m[3]!);
  final close = _minutes(m[4]!, m[5]!, m[6]!);
  return now >= open && now < close;
}
