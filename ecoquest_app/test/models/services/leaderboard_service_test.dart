import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/services/leaderboard_service.dart';

MockFirebaseAuth _makeAuth({String? uid}) {
  if (uid == null) return MockFirebaseAuth(signedIn: false);
  return MockFirebaseAuth(
    signedIn: true,
    mockUser: MockUser(uid: uid, email: '$uid@test.com'),
  );
}

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('LeaderboardEntry', () {
    test('fromFirestore maps all fields correctly', () {
      final data = {
        'first_name': 'Ana',
        'last_name': 'Silva',
        'email': 'ana@example.com',
        'points': 120,
      };

      final entry = LeaderboardEntry.fromFirestore(data, 'uid1', 1, 'uid1');

      expect(entry.uid, 'uid1');
      expect(entry.firstName, 'Ana');
      expect(entry.lastName, 'Silva');
      expect(entry.email, 'ana@example.com');
      expect(entry.points, 120);
      expect(entry.rank, 1);
      expect(entry.isCurrentUser, true);
    });

    test('fromFirestore sets isCurrentUser false for other users', () {
      final data = {
        'first_name': 'João',
        'last_name': 'Costa',
        'email': 'joao@example.com',
        'points': 50,
      };

      final entry = LeaderboardEntry.fromFirestore(data, 'uid2', 2, 'uid1');

      expect(entry.isCurrentUser, false);
    });

    test('fromFirestore uses defaults for missing fields', () {
      final entry = LeaderboardEntry.fromFirestore({}, 'uid1', 1, 'uid1');

      expect(entry.firstName, '');
      expect(entry.lastName, '');
      expect(entry.email, '');
      expect(entry.points, 0);
    });

    test('fullName concatenates first and last name', () {
      final entry = LeaderboardEntry(
        uid: 'uid1',
        firstName: 'Maria',
        lastName: 'Santos',
        email: 'maria@example.com',
        points: 100,
        rank: 1,
        isCurrentUser: false,
      );

      expect(entry.fullName, 'Maria Santos');
    });
  });

  group('getGlobalLeaderboard', () {
    test('returns empty list when user is not authenticated', () async {
      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      final result = await service.getGlobalLeaderboard();

      expect(result, isEmpty);
    });

    test('returns entries ordered by points descending', () async {
      await fakeFirestore.collection('users').doc('uid1').set({
        'first_name': 'A',
        'last_name': 'A',
        'email': 'a@a.com',
        'points': 50
      });
      await fakeFirestore.collection('users').doc('uid2').set({
        'first_name': 'B',
        'last_name': 'B',
        'email': 'b@b.com',
        'points': 200
      });
      await fakeFirestore.collection('users').doc('uid3').set({
        'first_name': 'C',
        'last_name': 'C',
        'email': 'c@c.com',
        'points': 100
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid1'),
      );

      final result = await service.getGlobalLeaderboard();

      expect(result[0].points, 200);
      expect(result[1].points, 100);
      expect(result[2].points, 50);
    });

    test('assigns rank starting from 1', () async {
      await fakeFirestore.collection('users').doc('uid1').set({
        'first_name': 'A',
        'last_name': 'A',
        'email': 'a@a.com',
        'points': 300
      });
      await fakeFirestore.collection('users').doc('uid2').set({
        'first_name': 'B',
        'last_name': 'B',
        'email': 'b@b.com',
        'points': 100
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid1'),
      );

      final result = await service.getGlobalLeaderboard();

      expect(result[0].rank, 1);
      expect(result[1].rank, 2);
    });

    test('marks current user correctly', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({
        'first_name': 'Me',
        'last_name': 'User',
        'email': 'me@me.com',
        'points': 500
      });
      await fakeFirestore.collection('users').doc('uid_other').set({
        'first_name': 'Other',
        'last_name': 'User',
        'email': 'other@me.com',
        'points': 200
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final result = await service.getGlobalLeaderboard();

      final me = result.firstWhere((e) => e.uid == 'uid_me');
      final other = result.firstWhere((e) => e.uid == 'uid_other');

      expect(me.isCurrentUser, true);
      expect(other.isCurrentUser, false);
    });

    test('respects limit parameter', () async {
      for (int i = 0; i < 10; i++) {
        await fakeFirestore.collection('users').doc('uid$i').set({
          'first_name': 'User',
          'last_name': '$i',
          'email': 'u$i@u.com',
          'points': i * 10
        });
      }

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid0'),
      );

      final result = await service.getGlobalLeaderboard(limit: 3);

      expect(result.length, lessThanOrEqualTo(3));
    });
  });

  group('getFriendsLeaderboard', () {
    test('returns empty list when user is not authenticated', () async {
      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      final result = await service.getFriendsLeaderboard();

      expect(result, isEmpty);
    });

    test('includes current user and friends sorted by points', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({
        'first_name': 'Me',
        'last_name': 'X',
        'email': 'me@x.com',
        'points': 80
      });
      await fakeFirestore.collection('users').doc('friend1').set({
        'first_name': 'F1',
        'last_name': 'X',
        'email': 'f1@x.com',
        'points': 200
      });
      await fakeFirestore.collection('users').doc('friend2').set({
        'first_name': 'F2',
        'last_name': 'X',
        'email': 'f2@x.com',
        'points': 50
      });

      await fakeFirestore
          .collection('users')
          .doc('uid_me')
          .collection('friends')
          .doc('friend1')
          .set({});
      await fakeFirestore
          .collection('users')
          .doc('uid_me')
          .collection('friends')
          .doc('friend2')
          .set({});

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final result = await service.getFriendsLeaderboard();

      expect(result.length, 3);
      expect(result[0].points, 200);
      expect(result[1].points, 80);
      expect(result[2].points, 50);
    });

    test('assigns sequential ranks after sorting', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({
        'first_name': 'Me',
        'last_name': 'X',
        'email': 'me@x.com',
        'points': 10
      });
      await fakeFirestore.collection('users').doc('friend1').set({
        'first_name': 'F1',
        'last_name': 'X',
        'email': 'f1@x.com',
        'points': 90
      });

      await fakeFirestore
          .collection('users')
          .doc('uid_me')
          .collection('friends')
          .doc('friend1')
          .set({});

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final result = await service.getFriendsLeaderboard();

      expect(result[0].rank, 1);
      expect(result[1].rank, 2);
    });

    test('returns only current user when no friends exist', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({
        'first_name': 'Me',
        'last_name': 'X',
        'email': 'me@x.com',
        'points': 100
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final result = await service.getFriendsLeaderboard();

      expect(result.length, 1);
      expect(result[0].uid, 'uid_me');
      expect(result[0].isCurrentUser, true);
    });

    test('handles more than 10 friends using batching', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({
        'first_name': 'Me',
        'last_name': 'X',
        'email': 'me@x.com',
        'points': 500
      });

      for (int i = 1; i <= 12; i++) {
        await fakeFirestore.collection('users').doc('friend$i').set({
          'first_name': 'F$i',
          'last_name': 'X',
          'email': 'f$i@x.com',
          'points': i * 10
        });
        await fakeFirestore
            .collection('users')
            .doc('uid_me')
            .collection('friends')
            .doc('friend$i')
            .set({});
      }

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final result = await service.getFriendsLeaderboard();

      expect(result.length, 13);
      expect(result[0].uid, 'uid_me');
    });
  });

  group('getCurrentUserGlobalRank', () {
    test('returns null when user is not authenticated', () async {
      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      final rank = await service.getCurrentUserGlobalRank();

      expect(rank, isNull);
    });

    test('returns rank 1 when user has highest points', () async {
      await fakeFirestore
          .collection('users')
          .doc('uid_me')
          .set({'points': 500});
      await fakeFirestore
          .collection('users')
          .doc('uid_other')
          .set({'points': 100});

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final rank = await service.getCurrentUserGlobalRank();

      expect(rank, 1);
    });

    test('returns correct rank when others score higher', () async {
      await fakeFirestore
          .collection('users')
          .doc('uid_me')
          .set({'points': 100});
      await fakeFirestore.collection('users').doc('uid_a').set({'points': 300});
      await fakeFirestore.collection('users').doc('uid_b').set({'points': 200});

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final rank = await service.getCurrentUserGlobalRank();

      expect(rank, 3);
    });

    test('returns rank 1 for sole user in collection', () async {
      await fakeFirestore.collection('users').doc('uid_me').set({'points': 42});

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid_me'),
      );

      final rank = await service.getCurrentUserGlobalRank();

      expect(rank, 1);
    });
  });

  group('globalLeaderboardStream', () {
    test('returns empty stream when user is not authenticated', () async {
      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(),
      );

      final stream = service.globalLeaderboardStream();

      expect(stream, emitsDone);
    });

    test('emits entries ordered by points descending with correct ranks',
        () async {
      await fakeFirestore.collection('users').doc('uid1').set({
        'first_name': 'A',
        'last_name': 'A',
        'email': 'a@a.com',
        'points': 10
      });
      await fakeFirestore.collection('users').doc('uid2').set({
        'first_name': 'B',
        'last_name': 'B',
        'email': 'b@b.com',
        'points': 999
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid1'),
      );

      final entries = await service.globalLeaderboardStream().first;

      expect(entries.first.points, 999);
      expect(entries.first.rank, 1);
      expect(entries.last.rank, 2);
    });

    test('emits updated list when Firestore document changes', () async {
      await fakeFirestore.collection('users').doc('uid1').set({
        'first_name': 'A',
        'last_name': 'A',
        'email': 'a@a.com',
        'points': 50
      });

      final service = LeaderboardService(
        firestore: fakeFirestore,
        auth: _makeAuth(uid: 'uid1'),
      );

      final stream = service.globalLeaderboardStream();

      final first = await stream.first;
      expect(first[0].points, 50);

      await fakeFirestore
          .collection('users')
          .doc('uid1')
          .update({'points': 150});

      final second = await stream.first;
      expect(second[0].points, 150);
    });
  });
}
