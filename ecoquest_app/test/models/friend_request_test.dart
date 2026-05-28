import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';


import 'package:ecoquest_app/models/friend_request_model.dart'; // adjust import path as needed

void main() {
  group('FriendRequestModel constructor', () {
    test('sets all fields correctly', () {
      final now = DateTime(2024, 6, 1, 12, 0);
      final model = FriendRequestModel(
        id: 'req-1',
        fromUid: 'uid-a',
        fromFirstName: 'João',
        fromLastName: 'Silva',
        fromEmail: 'joao@example.com',
        fromProfileImageUrl: 'https://example.com/pic.jpg',
        toUid: 'uid-b',
        status: 'pending',
        createdAt: now,
      );

      expect(model.id, 'req-1');
      expect(model.fromUid, 'uid-a');
      expect(model.fromFirstName, 'João');
      expect(model.fromLastName, 'Silva');
      expect(model.fromEmail, 'joao@example.com');
      expect(model.fromProfileImageUrl, 'https://example.com/pic.jpg');
      expect(model.toUid, 'uid-b');
      expect(model.status, 'pending');
      expect(model.createdAt, now);
    });

    test('createdAt defaults to null', () {
      final model = FriendRequestModel(
        id: 'req-2',
        fromUid: 'uid-a',
        fromFirstName: 'Ana',
        fromLastName: 'Costa',
        fromEmail: 'ana@example.com',
        fromProfileImageUrl: '',
        toUid: 'uid-b',
        status: 'pending',
      );

      expect(model.createdAt, isNull);
    });
  });

  group('FriendRequestModel.fromFullName', () {
    FriendRequestModel makeModel({
      String firstName = '',
      String lastName = '',
    }) =>
        FriendRequestModel(
          id: 'req-1',
          fromUid: 'uid-a',
          fromFirstName: firstName,
          fromLastName: lastName,
          fromEmail: 'test@example.com',
          fromProfileImageUrl: '',
          toUid: 'uid-b',
          status: 'pending',
        );

    test('concatenates first and last name with a space', () {
      expect(makeModel(firstName: 'João', lastName: 'Silva').fromFullName, 'João Silva');
    });

    test('works when firstName is empty', () {
      expect(makeModel(firstName: '', lastName: 'Silva').fromFullName, ' Silva');
    });

    test('works when lastName is empty', () {
      expect(makeModel(firstName: 'João', lastName: '').fromFullName, 'João ');
    });

    test('works when both names are empty', () {
      expect(makeModel(firstName: '', lastName: '').fromFullName, ' ');
    });
  });

  group('FriendRequestModel.fromFirestore', () {
    final DateTime testDate = DateTime(2024, 3, 15, 10, 30);
    final Timestamp testTimestamp = Timestamp.fromDate(testDate);

    test('parses all fields correctly', () {
      final data = {
        'from_uid': 'uid-a',
        'from_first_name': 'Maria',
        'from_last_name': 'Ferreira',
        'from_email': 'maria@example.com',
        'from_profile_image_url': 'https://example.com/maria.jpg',
        'to_uid': 'uid-b',
        'status': 'accepted',
        'created_at': testTimestamp,
      };

      final model = FriendRequestModel.fromFirestore(data, 'req-abc');

      expect(model.id, 'req-abc');
      expect(model.fromUid, 'uid-a');
      expect(model.fromFirstName, 'Maria');
      expect(model.fromLastName, 'Ferreira');
      expect(model.fromEmail, 'maria@example.com');
      expect(model.fromProfileImageUrl, 'https://example.com/maria.jpg');
      expect(model.toUid, 'uid-b');
      expect(model.status, 'accepted');
      expect(model.createdAt, testDate);
    });

    test('uses defaults when map is empty', () {
      final model = FriendRequestModel.fromFirestore({}, 'req-empty');

      expect(model.id, 'req-empty');
      expect(model.fromUid, '');
      expect(model.fromFirstName, '');
      expect(model.fromLastName, '');
      expect(model.fromEmail, '');
      expect(model.fromProfileImageUrl, '');
      expect(model.toUid, '');
      expect(model.status, 'pending');
      expect(model.createdAt, isNull);
    });

    test('status defaults to "pending" when null', () {
      final model = FriendRequestModel.fromFirestore({'status': null}, 'req-1');
      expect(model.status, 'pending');
    });

    test('createdAt is null when created_at is missing', () {
      final model = FriendRequestModel.fromFirestore({}, 'req-2');
      expect(model.createdAt, isNull);
    });

    test('createdAt is null when created_at is null', () {
      final model = FriendRequestModel.fromFirestore({'created_at': null}, 'req-3');
      expect(model.createdAt, isNull);
    });

    test('createdAt converts Timestamp to DateTime correctly', () {
      final model = FriendRequestModel.fromFirestore(
        {'created_at': testTimestamp},
        'req-4',
      );
      expect(model.createdAt, testDate);
    });

    for (final field in [
      'from_uid',
      'from_first_name',
      'from_last_name',
      'from_email',
      'from_profile_image_url',
      'to_uid',
    ]) {
      test('uses empty string when $field is null', () {
        final model = FriendRequestModel.fromFirestore({field: null}, 'req-x');
        switch (field) {
          case 'from_uid':
            expect(model.fromUid, '');
          case 'from_first_name':
            expect(model.fromFirstName, '');
          case 'from_last_name':
            expect(model.fromLastName, '');
          case 'from_email':
            expect(model.fromEmail, '');
          case 'from_profile_image_url':
            expect(model.fromProfileImageUrl, '');
          case 'to_uid':
            expect(model.toUid, '');
        }
      });
    }
  });

  group('FriendRequestModel.toMap', () {
    test('contains all expected keys', () {
      final model = FriendRequestModel(
        id: 'req-1',
        fromUid: 'uid-a',
        fromFirstName: 'João',
        fromLastName: 'Silva',
        fromEmail: 'joao@example.com',
        fromProfileImageUrl: 'https://example.com/pic.jpg',
        toUid: 'uid-b',
        status: 'pending',
      );

      final map = model.toMap();

      expect(map.keys, containsAll([
        'from_uid',
        'from_first_name',
        'from_last_name',
        'from_email',
        'from_profile_image_url',
        'to_uid',
        'status',
        'created_at',
      ]));
    });

    test('maps field values correctly', () {
      final model = FriendRequestModel(
        id: 'req-1',
        fromUid: 'uid-a',
        fromFirstName: 'João',
        fromLastName: 'Silva',
        fromEmail: 'joao@example.com',
        fromProfileImageUrl: 'https://example.com/pic.jpg',
        toUid: 'uid-b',
        status: 'accepted',
      );

      final map = model.toMap();

      expect(map['from_uid'], 'uid-a');
      expect(map['from_first_name'], 'João');
      expect(map['from_last_name'], 'Silva');
      expect(map['from_email'], 'joao@example.com');
      expect(map['from_profile_image_url'], 'https://example.com/pic.jpg');
      expect(map['to_uid'], 'uid-b');
      expect(map['status'], 'accepted');
    });

    test('created_at uses FieldValue.serverTimestamp()', () {
      final model = FriendRequestModel(
        id: 'req-1',
        fromUid: 'uid-a',
        fromFirstName: 'João',
        fromLastName: 'Silva',
        fromEmail: 'joao@example.com',
        fromProfileImageUrl: '',
        toUid: 'uid-b',
        status: 'pending',
      );

      final map = model.toMap();

      // FieldValue.serverTimestamp() always returns a new sentinel instance;
      // verify it is a FieldValue (not a DateTime or null)
      expect(map['created_at'], isA<FieldValue>());
    });

    test('id is not included in toMap output', () {
      final model = FriendRequestModel(
        id: 'req-99',
        fromUid: 'uid-a',
        fromFirstName: 'Test',
        fromLastName: 'User',
        fromEmail: 'test@example.com',
        fromProfileImageUrl: '',
        toUid: 'uid-b',
        status: 'pending',
      );

      expect(model.toMap().containsKey('id'), isFalse);
    });

    test('roundtrip: toMap values match fromFirestore input', () {
      final originalData = {
        'from_uid': 'uid-a',
        'from_first_name': 'Maria',
        'from_last_name': 'Ferreira',
        'from_email': 'maria@example.com',
        'from_profile_image_url': 'https://example.com/maria.jpg',
        'to_uid': 'uid-b',
        'status': 'pending',
        'created_at': null,
      };

      final model = FriendRequestModel.fromFirestore(originalData, 'req-rt');
      final map = model.toMap();

      expect(map['from_uid'], originalData['from_uid']);
      expect(map['from_first_name'], originalData['from_first_name']);
      expect(map['from_last_name'], originalData['from_last_name']);
      expect(map['from_email'], originalData['from_email']);
      expect(map['from_profile_image_url'], originalData['from_profile_image_url']);
      expect(map['to_uid'], originalData['to_uid']);
      expect(map['status'], originalData['status']);
    });
  });
}