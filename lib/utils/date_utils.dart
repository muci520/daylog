String todayStr() => DateTime.now().toIso8601String().split('T')[0];

String formatDate(DateTime dt) => dt.toIso8601String().split('T')[0];

String isoNow() => DateTime.now().toIso8601String();

String friendlyDate(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(target).inDays;
  if (diff == 0) return '今天';
  if (diff == 1) return '昨天';
  if (diff == 2) return '前天';
  return '${dt.month}月${dt.day}日';
}

String weekDayName(DateTime dt) {
  const names = ['一', '二', '三', '四', '五', '六', '日'];
  return names[dt.weekday - 1];
}

DateTime startOfWeek(DateTime dt) {
  return dt.subtract(Duration(days: dt.weekday - 1));
}

DateTime endOfWeek(DateTime dt) {
  return startOfWeek(dt).add(const Duration(days: 6));
}

DateTime startOfMonth(DateTime dt) {
  return DateTime(dt.year, dt.month, 1);
}

DateTime endOfMonth(DateTime dt) {
  return DateTime(dt.year, dt.month + 1, 0);
}

int daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

String monthYearLabel(int year, int month) {
  return '$year年${month}月';
}
