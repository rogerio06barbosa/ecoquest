import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/services/quiz_service.dart';

MockFirebaseAuth _makeAuth({String uid = 'uid_test'}) => MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: uid, email: '$uid@test.com'),
    );

MockFirebaseAuth _makeUnauthenticated() => MockFirebaseAuth(signedIn: false);

QuizService _makeService(
        FakeFirebaseFirestore firestore, MockFirebaseAuth auth) =>
    QuizService(firestore: firestore, auth: auth);

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('isQuizLocked', () {
    test('returns false when user is not authenticated', () async {
      final service = _makeService(fakeFirestore, _makeUnauthenticated());

      expect(await service.isQuizLocked(), false);
    });

    test('returns false when user document does not exist', () async {
      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.isQuizLocked(), false);
    });

    test('returns false when lastQuizDate is null', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.isQuizLocked(), false);
    });

    test('returns true when lastQuizDate was less than 24h ago', () async {
      final recentDate = DateTime.now().subtract(const Duration(hours: 10));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(recentDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.isQuizLocked(), true);
    });

    test('returns false when lastQuizDate was more than 24h ago', () async {
      final oldDate = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(oldDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.isQuizLocked(), false);
    });

    test('returns false when lastQuizDate was exactly 24h ago', () async {
      final exactDate = DateTime.now().subtract(const Duration(hours: 24));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(exactDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.isQuizLocked(), false);
    });
  });

  group('saveProgress', () {
    test('does nothing when user is not authenticated', () async {
      final service = _makeService(fakeFirestore, _makeUnauthenticated());

      await expectLater(
        service.saveProgress(['q1', 'q2'], 1),
        completes,
      );
    });

    test('saves quizCache and quizCurrentIndex to Firestore', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());
      final questions = ['q1', 'q2', 'q3'];

      await service.saveProgress(questions, 2);

      final doc = await fakeFirestore.collection('users').doc('uid_test').get();
      expect(doc.data()?['quizCache'], questions);
      expect(doc.data()?['quizCurrentIndex'], 2);
    });

    test('saves index 0 correctly', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());

      await service.saveProgress(['q1'], 0);

      final doc = await fakeFirestore.collection('users').doc('uid_test').get();
      expect(doc.data()?['quizCurrentIndex'], 0);
    });

    test('saves empty questions list', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());

      await service.saveProgress([], 0);

      final doc = await fakeFirestore.collection('users').doc('uid_test').get();
      expect(doc.data()?['quizCache'], []);
    });
  });

  group('completeQuiz', () {
    test('does nothing when user is not authenticated', () async {
      final service = _makeService(fakeFirestore, _makeUnauthenticated());

      await expectLater(service.completeQuiz(), completes);
    });

    test('clears quizCache and resets quizCurrentIndex to 0', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({
        'quizCache': ['q1', 'q2'],
        'quizCurrentIndex': 2,
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      await service.completeQuiz();

      final doc = await fakeFirestore.collection('users').doc('uid_test').get();
      expect(doc.data()?['quizCache'], isNull);
      expect(doc.data()?['quizCurrentIndex'], 0);
    });

    test('sets lastQuizDate on completion', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());

      await service.completeQuiz();

      final doc = await fakeFirestore.collection('users').doc('uid_test').get();
      expect(doc.data()?['lastQuizDate'], isNotNull);
    });
  });

  group('getTimeRemaining', () {
    test('returns empty string when user is not authenticated', () async {
      final service = _makeService(fakeFirestore, _makeUnauthenticated());

      expect(await service.getTimeRemaining(), '');
    });

    test('returns "0h" when lastQuizDate is null', () async {
      await fakeFirestore.collection('users').doc('uid_test').set({});

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.getTimeRemaining(), '0h');
    });

    test('returns "0h" when 24h have already passed', () async {
      final oldDate = DateTime.now().subtract(const Duration(hours: 25));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(oldDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      expect(await service.getTimeRemaining(), '0h');
    });

    test('returns remaining hours when quiz was taken 10h ago', () async {
      final recentDate =
          DateTime.now().subtract(const Duration(hours: 10, minutes: 0));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(recentDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      final result = await service.getTimeRemaining();
      final hours = int.parse(result.replaceAll('h', ''));

      expect(hours, greaterThanOrEqualTo(13));
      expect(hours, lessThanOrEqualTo(14));
    });

    test('returns remaining hours when quiz was taken 23h ago', () async {
      final recentDate =
          DateTime.now().subtract(const Duration(hours: 23, minutes: 0));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(recentDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      final result = await service.getTimeRemaining();
      final hours = int.parse(result.replaceAll('h', ''));

      expect(hours, greaterThanOrEqualTo(0));
      expect(hours, lessThanOrEqualTo(1));
    });

    test('result ends with "h"', () async {
      final recentDate = DateTime.now().subtract(const Duration(hours: 5));

      await fakeFirestore.collection('users').doc('uid_test').set({
        'lastQuizDate': Timestamp.fromDate(recentDate),
      });

      final service = _makeService(fakeFirestore, _makeAuth());

      final result = await service.getTimeRemaining();

      expect(result.endsWith('h'), true);
    });
  });
}
