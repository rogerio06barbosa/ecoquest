import 'package:flutter_test/flutter_test.dart';


import 'package:ecoquest_app/models/friend_model.dart'; // adjust import path as needed

void main() {
  group('FriendModel constructor', () {
    test('sets all required fields correctly', () {
      final friend = FriendModel(
        uid: 'uid-1',
        firstName: 'João',
        lastName: 'Silva',
        email: 'joao@example.com',
        points: 100,
        profileImageUrl: 'https://example.com/pic.jpg',
      );

      expect(friend.uid, 'uid-1');
      expect(friend.firstName, 'João');
      expect(friend.lastName, 'Silva');
      expect(friend.email, 'joao@example.com');
      expect(friend.points, 100);
      expect(friend.profileImageUrl, 'https://example.com/pic.jpg');
    });

    test('points defaults to 0', () {
      final friend = FriendModel(
        uid: 'uid-2',
        firstName: 'Ana',
        lastName: 'Costa',
        email: 'ana@example.com',
      );

      expect(friend.points, 0);
    });

    test('profileImageUrl defaults to empty string', () {
      final friend = FriendModel(
        uid: 'uid-3',
        firstName: 'Ana',
        lastName: 'Costa',
        email: 'ana@example.com',
      );

      expect(friend.profileImageUrl, '');
    });
  });

  group('FriendModel.fullName', () {
    test('concatenates firstName and lastName with a space', () {
      final friend = FriendModel(
        uid: 'uid-1',
        firstName: 'João',
        lastName: 'Silva',
        email: 'joao@example.com',
      );

      expect(friend.fullName, 'João Silva');
    });

    test('works when firstName is empty', () {
      final friend = FriendModel(
        uid: 'uid-2',
        firstName: '',
        lastName: 'Silva',
        email: 'test@example.com',
      );

      expect(friend.fullName, ' Silva');
    });

    test('works when lastName is empty', () {
      final friend = FriendModel(
        uid: 'uid-3',
        firstName: 'João',
        lastName: '',
        email: 'test@example.com',
      );

      expect(friend.fullName, 'João ');
    });

    test('works when both names are empty', () {
      final friend = FriendModel(
        uid: 'uid-4',
        firstName: '',
        lastName: '',
        email: 'test@example.com',
      );

      expect(friend.fullName, ' ');
    });
  });

  group('FriendModel.fromFirestore', () {
    test('parses all fields correctly', () {
      final data = {
        'first_name': 'Maria',
        'last_name': 'Ferreira',
        'email': 'maria@example.com',
        'points': 250,
        'profileImageUrl': 'https://example.com/maria.jpg',
      };

      final friend = FriendModel.fromFirestore(data, 'uid-abc');

      expect(friend.uid, 'uid-abc');
      expect(friend.firstName, 'Maria');
      expect(friend.lastName, 'Ferreira');
      expect(friend.email, 'maria@example.com');
      expect(friend.points, 250);
      expect(friend.profileImageUrl, 'https://example.com/maria.jpg');
    });

    test('uses defaults when map is empty', () {
      final friend = FriendModel.fromFirestore({}, 'uid-empty');

      expect(friend.uid, 'uid-empty');
      expect(friend.firstName, '');
      expect(friend.lastName, '');
      expect(friend.email, '');
      expect(friend.points, 0);
      expect(friend.profileImageUrl, '');
    });

    test('uses default when first_name is null', () {
      final friend = FriendModel.fromFirestore({'first_name': null}, 'uid-1');
      expect(friend.firstName, '');
    });

    test('uses default when last_name is null', () {
      final friend = FriendModel.fromFirestore({'last_name': null}, 'uid-2');
      expect(friend.lastName, '');
    });

    test('uses default when email is null', () {
      final friend = FriendModel.fromFirestore({'email': null}, 'uid-3');
      expect(friend.email, '');
    });

    test('uses default when points is null', () {
      final friend = FriendModel.fromFirestore({'points': null}, 'uid-4');
      expect(friend.points, 0);
    });

    test('uses default when profileImageUrl is null', () {
      final friend = FriendModel.fromFirestore({'profileImageUrl': null}, 'uid-5');
      expect(friend.profileImageUrl, '');
    });

    test('preserves points value of 0 explicitly', () {
      final friend = FriendModel.fromFirestore({'points': 0}, 'uid-6');
      expect(friend.points, 0);
    });

    test('handles large points value', () {
      final friend = FriendModel.fromFirestore({'points': 999999}, 'uid-7');
      expect(friend.points, 999999);
    });

    test('fullName is correct after fromFirestore', () {
      final friend = FriendModel.fromFirestore({
        'first_name': 'Carlos',
        'last_name': 'Mendes',
        'email': 'carlos@example.com',
      }, 'uid-8');

      expect(friend.fullName, 'Carlos Mendes');
    });
  });
}