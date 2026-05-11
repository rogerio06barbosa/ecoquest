import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('toMap returns correct keys', () {
      final user = UserModel(
        uid: 'u1',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        phoneNumber: '912345678',
      );

      final map = user.toMap();

      expect(map['uid'], 'u1');
      expect(map['first_name'], 'John');
      expect(map['last_name'], 'Doe');
      expect(map['email'], 'john@example.com');
      expect(map['phone_number'], '912345678');
      expect(map['has_seen_guide'], isFalse);
      expect(map['days_without_goal'], 0);
      expect(map['reached_weekly_goal'], isFalse);
    });

    test('fromFirestore creates correct user', () {
      final user = UserModel.fromFirestore({
        'first_name': 'Jane',
        'last_name': 'Smith',
        'email': 'jane@example.com',
        'phone_number': '911111111',
        'has_seen_guide': true,
        'days_without_goal': 3,
        'reached_weekly_goal': true,
      }, 'u2');

      expect(user.uid, 'u2');
      expect(user.firstName, 'Jane');
      expect(user.lastName, 'Smith');
      expect(user.email, 'jane@example.com');
      expect(user.phoneNumber, '911111111');
      expect(user.hasSeenGuide, isTrue);
      expect(user.daysWithoutGoal, 3);
      expect(user.reachedWeeklyGoal, isTrue);
    });

    test('fromFirestore handles missing fields with defaults', () {
      final user = UserModel.fromFirestore({}, 'u3');
      expect(user.firstName, '');
      expect(user.lastName, '');
      expect(user.email, '');
      expect(user.hasSeenGuide, isFalse);
      expect(user.daysWithoutGoal, 0);
      expect(user.reachedWeeklyGoal, isFalse);
    });

    test('default hasSeenGuide is false', () {
      final user =
          UserModel(uid: 'u', firstName: 'A', lastName: 'B', email: 'a@b.com');
      expect(user.hasSeenGuide, isFalse);
    });

    test('default daysWithoutGoal is 0', () {
      final user =
          UserModel(uid: 'u', firstName: 'A', lastName: 'B', email: 'a@b.com');
      expect(user.daysWithoutGoal, 0);
    });

    test('phoneNumber is optional and can be null', () {
      final user =
          UserModel(uid: 'u', firstName: 'A', lastName: 'B', email: 'a@b.com');
      expect(user.phoneNumber, isNull);
    });

    test('toMap includes reached_weekly_goal', () {
      final user = UserModel(
          uid: 'u',
          firstName: 'A',
          lastName: 'B',
          email: 'a@b.com',
          reachedWeeklyGoal: true);
      final map = user.toMap();
      expect(map['reached_weekly_goal'], isTrue);
    });
  });
}
