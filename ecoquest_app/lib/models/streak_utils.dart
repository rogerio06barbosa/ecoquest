bool shouldResetStreak({
  required DateTime? lastTaskDate,
  required DateTime now,
}) {
  if (lastTaskDate == null) return false;
  final lastDateOnly =
      DateTime.utc(lastTaskDate.year, lastTaskDate.month, lastTaskDate.day);
  final todayDateOnly = DateTime.utc(now.year, now.month, now.day);
  return todayDateOnly.difference(lastDateOnly).inDays > 1;
}

int calculateNewStreak({
  required int currentStreak,
  required DateTime? lastTaskDate,
  required DateTime now,
}) {
  if (lastTaskDate == null) return 1;

  final lastDateOnly =
      DateTime.utc(lastTaskDate.year, lastTaskDate.month, lastTaskDate.day);
  final todayDateOnly = DateTime.utc(now.year, now.month, now.day);
  final int dayDifference = todayDateOnly.difference(lastDateOnly).inDays;

  if (dayDifference == 1) return currentStreak + 1;
  if (dayDifference > 1) return 1;
  return currentStreak;
}

int calculateStreakBonus({
  required int newStreak,
  required List<String> completedDates,
  required String todayStr,
}) {
  if (newStreak > 0 &&
      newStreak % 10 == 0 &&
      !completedDates.contains(todayStr)) {
    return 25;
  }
  return 0;
}
