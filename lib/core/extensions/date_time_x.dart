extension DateTimeX on DateTime {
  DateTime get startOfLocalDay {
    return DateTime(year, month, day);
  }

  DateTime get nextLocalMidnight {
    return startOfLocalDay.add(const Duration(days: 1));
  }

  ({DateTime start, DateTime end}) localDayUtcRange() {
    final start = startOfLocalDay.toUtc();
    final end = nextLocalMidnight.toUtc();
    return (start: start, end: end);
  }
}
