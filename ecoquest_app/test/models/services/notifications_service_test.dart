import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/services/notification_service.dart';

MockFirebaseAuth _makeAuth({String uid = 'uid_test'}) => MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid, email: '$uid@test.com'),
    );

MockFirebaseAuth _makeUnauthenticated() => MockFirebaseAuth(signedIn: false);

class TestableNotificationService extends NotificationService {
  final List<Map<String, dynamic>> shownNotifications = [];

  TestableNotificationService({
    required FakeFirebaseFirestore firestore,
    required MockFirebaseAuth auth,
  }) : super.forTesting(firestore: firestore, auth: auth);

  @override
  Future<void> showNotificationInternal({
    required int id,
    required String title,
    required String body,
  }) async {
    shownNotifications.add({'id': id, 'title': title, 'body': body});
  }
}

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('checkGoalsAndNotify', () {
    test('does nothing when user is not authenticated', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeUnauthenticated(),
      );

      await service.checkGoalsAndNotify();

      expect(service.shownNotifications, isEmpty);
    });

    test('does nothing when user document does not exist', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkGoalsAndNotify();

      expect(service.shownNotifications, isEmpty);
    });

    test('shows incentive notification when daysWithoutGoal >= 3', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({
        'days_without_goal': 3,
        'reached_weekly_goal': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkGoalsAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 1), true);
    });

    test('does not show incentive notification when daysWithoutGoal < 3',
        () async {
      await fakeFirestore.collection('users').doc('uid_test').set({
        'days_without_goal': 2,
        'reached_weekly_goal': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkGoalsAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 1), false);
    });

    test('does not show congratulation notification when not Sunday', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({
        'days_without_goal': 0,
        'reached_weekly_goal': true,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkGoalsAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 2), false);
    });

    test('handles missing fields without throwing', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await expectLater(service.checkGoalsAndNotify(), completes);
      expect(service.shownNotifications, isEmpty);
    });
  });

  group('checkStreakAndNotify', () {
    test('does nothing when user is not authenticated', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeUnauthenticated(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications, isEmpty);
    });

    test('does nothing when user document does not exist', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications, isEmpty);
    });

    test('shows streak lost notification when streak is 0 and 24h+ passed',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 0,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'lastTaskDate': null,
        'streakLostNotified': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 4), true);
    });

    test('does not show streak lost notification when already notified',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 0,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'lastTaskDate': null,
        'streakLostNotified': true,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 4), false);
    });

    test('does not show streak lost notification when less than 24h passed',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 20));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 0,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'streakLostNotified': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 4), false);
    });

    test('shows streak at risk notification when 20-23h since last activity',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 21));
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 5,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'lastTaskDate': null,
        'streakRiskNotifiedDate': 'never',
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 3), true);

      final updatedDoc =
          await fakeFirestore.collection('users').doc('uid_test').get();
      expect(updatedDoc.data()?['streakRiskNotifiedDate'], todayStr);
    });

    test(
        'does not show streak at risk notification when already notified today',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 21));
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 5,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'streakRiskNotifiedDate': todayStr,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 3), false);
    });

    test('does not show streak at risk when less than 20h since last activity',
        () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 10));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 3,
        'lastQuizDate': Timestamp.fromDate(lastActivity),
        'streakRiskNotifiedDate': 'never',
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 3), false);
    });

    test('resets streakLostNotified flag when streak becomes active again',
        () async {
      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 2,
        'lastQuizDate': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 1))),
        'streakLostNotified': true,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      final updatedDoc =
          await fakeFirestore.collection('users').doc('uid_test').get();
      expect(updatedDoc.data()?['streakLostNotified'], false);
    });

    test('uses lastTaskDate when lastQuizDate is null', () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 0,
        'lastQuizDate': null,
        'lastTaskDate': Timestamp.fromDate(lastActivity),
        'streakLostNotified': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 4), true);
    });

    test('uses most recent date when both quiz and task dates are present',
        () async {
      final olderDate = DateTime.now().subtract(const Duration(hours: 30));
      final recentDate = DateTime.now().subtract(const Duration(hours: 21));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 4,
        'lastQuizDate': Timestamp.fromDate(olderDate),
        'lastTaskDate': Timestamp.fromDate(recentDate),
        'streakRiskNotifiedDate': 'never',
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 3), true);
    });

    test('parses lastQuizDate as ISO 8601 String correctly', () async {
      final lastActivity = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'currentStreak': 0,
        'lastQuizDate': lastActivity.toIso8601String(),
        'lastTaskDate': null,
        'streakLostNotified': false,
      });

      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.checkStreakAndNotify();

      expect(service.shownNotifications.any((n) => n['id'] == 4), true);
    });
  });

  group('notification content', () {
    test('showIncentiveNotification uses id 1 and EcoQuest title', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.showIncentiveNotification();

      expect(service.shownNotifications[0]['id'], 1);
      expect(service.shownNotifications[0]['title'], 'EcoQuest');
    });

    test('showCongratulationNotification uses id 2', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.showCongratulationNotification();

      expect(service.shownNotifications[0]['id'], 2);
    });

    test('showStreakAtRiskNotification uses id 3 and includes streak count',
        () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.showStreakAtRiskNotification(7);

      expect(service.shownNotifications[0]['id'], 3);
      expect((service.shownNotifications[0]['body'] as String).contains('7'),
          true);
    });

    test('showStreakLostNotification uses id 4', () async {
      final service = TestableNotificationService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      await service.showStreakLostNotification();

      expect(service.shownNotifications[0]['id'], 4);
    });
  });
}
