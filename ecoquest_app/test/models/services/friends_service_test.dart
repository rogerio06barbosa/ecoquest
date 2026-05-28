import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:ecoquest_app/models/services/friends_service.dart';

import 'friends_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late FriendsService service;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();

    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('current_user');

    service = FriendsService(db: fakeFirestore, auth: mockAuth);
  });

  group('searchUsers', () {
    test('returns matching user by first name', () async {
      await fakeFirestore.collection('users').doc('friend_999').set({
        'first_name': 'Carlos',
        'last_name': 'Cruz',
        'email': 'carlos@ecoquest.com',
      });

      final results = await service.searchUsers('Carlos');

      expect(results.length, 1);
      expect(results.first.email, 'carlos@ecoquest.com');
    });

    test('returns matching user by last name', () async {
      await fakeFirestore.collection('users').doc('friend_001').set({
        'first_name': 'Ana',
        'last_name': 'Silva',
        'email': 'ana@ecoquest.com',
      });

      final results = await service.searchUsers('Silva');

      expect(results.length, 1);
      expect(results.first.firstName, 'Ana');
    });

    test('does not match by email (email search removed for security)',
        () async {
      await fakeFirestore.collection('users').doc('friend_001').set({
        'first_name': 'Ana',
        'last_name': 'Silva',
        'email': 'ana@ecoquest.com',
      });

      final results = await service.searchUsers('ana@ecoquest');

      expect(results, isEmpty);
    });

    test('excludes the current user from results', () async {
      await fakeFirestore.collection('users').doc('current_user').set({
        'first_name': 'Carlos',
        'last_name': 'Me',
        'email': 'me@ecoquest.com',
      });

      final results = await service.searchUsers('Carlos');

      expect(results, isEmpty);
    });

    test('returns empty list for empty query', () async {
      final results = await service.searchUsers('');
      expect(results, isEmpty);
    });

    test('search is case-insensitive', () async {
      await fakeFirestore.collection('users').doc('friend_002').set({
        'first_name': 'Maria',
        'last_name': 'Gomes',
        'email': 'maria@ecoquest.com',
      });

      final results = await service.searchUsers('MARIA');

      expect(results.length, 1);
      expect(results.first.firstName, 'Maria');
    });
  });
}
