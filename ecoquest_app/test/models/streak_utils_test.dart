import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/streak_utils.dart';

void main() {
  final today = DateTime.utc(2025, 5, 29);
  final yesterday = DateTime.utc(2025, 5, 28);
  final twoDaysAgo = DateTime.utc(2025, 5, 27);

  group('shouldResetStreak', () {
    test('returns false when lastTaskDate is null', () {
      expect(shouldResetStreak(lastTaskDate: null, now: today), false);
    });

    test('returns false when last task was today', () {
      expect(shouldResetStreak(lastTaskDate: today, now: today), false);
    });

    test('returns false when last task was yesterday', () {
      expect(shouldResetStreak(lastTaskDate: yesterday, now: today), false);
    });

    test('returns true when last task was 2 days ago', () {
      expect(shouldResetStreak(lastTaskDate: twoDaysAgo, now: today), true);
    });

    test('returns true when gap is larger than 2 days', () {
      final longAgo = DateTime.utc(2025, 5, 1);
      expect(shouldResetStreak(lastTaskDate: longAgo, now: today), true);
    });
  });

  group('calculateNewStreak', () {
    test('returns 1 when there is no previous task date', () {
      expect(
        calculateNewStreak(currentStreak: 0, lastTaskDate: null, now: today),
        1,
      );
    });

    test(
        'returns 1 when there is no previous task date even with existing streak',
        () {
      expect(
        calculateNewStreak(currentStreak: 5, lastTaskDate: null, now: today),
        1,
      );
    });

    test('increments streak when last task was yesterday', () {
      expect(
        calculateNewStreak(
            currentStreak: 3, lastTaskDate: yesterday, now: today),
        4,
      );
    });

    test('resets streak to 1 when last task was 2 days ago', () {
      expect(
        calculateNewStreak(
            currentStreak: 7, lastTaskDate: twoDaysAgo, now: today),
        1,
      );
    });

    test('resets streak to 1 when gap is larger than 2 days', () {
      final longAgo = DateTime.utc(2025, 5, 1);
      expect(
        calculateNewStreak(
            currentStreak: 10, lastTaskDate: longAgo, now: today),
        1,
      );
    });

    test('keeps streak unchanged when last task was today', () {
      expect(
        calculateNewStreak(currentStreak: 5, lastTaskDate: today, now: today),
        5,
      );
    });

    test('streak starts at 1 from 0 when first task ever', () {
      expect(
        calculateNewStreak(currentStreak: 0, lastTaskDate: null, now: today),
        1,
      );
    });
  });

  group('calculateStreakBonus', () {
    final todayStr = '2025-05-29';

    test('returns 25 when streak is a multiple of 10 and today not claimed',
        () {
      expect(
        calculateStreakBonus(
            newStreak: 10, completedDates: [], todayStr: todayStr),
        25,
      );
    });

    test('returns 25 for streak 20', () {
      expect(
        calculateStreakBonus(
            newStreak: 20, completedDates: [], todayStr: todayStr),
        25,
      );
    });

    test('returns 0 when streak is not a multiple of 10', () {
      expect(
        calculateStreakBonus(
            newStreak: 7, completedDates: [], todayStr: todayStr),
        0,
      );
    });

    test('returns 0 when streak is 0', () {
      expect(
        calculateStreakBonus(
            newStreak: 0, completedDates: [], todayStr: todayStr),
        0,
      );
    });

    test('returns 0 when bonus already claimed today', () {
      expect(
        calculateStreakBonus(
          newStreak: 10,
          completedDates: [todayStr],
          todayStr: todayStr,
        ),
        0,
      );
    });

    test(
        'returns 25 when streak is multiple of 10 and other dates exist but not today',
        () {
      expect(
        calculateStreakBonus(
          newStreak: 30,
          completedDates: ['2025-05-28', '2025-05-27'],
          todayStr: todayStr,
        ),
        25,
      );
    });
  });
}
