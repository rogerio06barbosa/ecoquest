import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:ecoquest_app/models/achievement_model.dart'; // adjust import path as needed

void main() {
  group('AchievementModel.fromFirestore', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    Future<AchievementModel> createModel(Map<String, dynamic> data) async {
      final ref = await fakeFirestore.collection('achievements').add(data);
      final doc = await ref.get();
      return AchievementModel.fromFirestore(doc);
    }

    test('parses all fields correctly', () async {
      final model = await createModel({
        'title': 'Green Hero',
        'description': 'Complete 10 eco actions',
        'requiredCount': 10,
        'type': 'eco_tasks',
      });

      expect(model.title, 'Green Hero');
      expect(model.description, 'Complete 10 eco actions');
      expect(model.requiredCount, 10);
      expect(model.type, AchievementType.ecoTasks);
      expect(model.id, isNotEmpty);
    });

    test('uses defaults when fields are missing', () async {
      final model = await createModel({});

      expect(model.title, '');
      expect(model.description, '');
      expect(model.requiredCount, 0);
      expect(model.type, AchievementType.ecoTasks); // default: 'eco_tasks'
    });

    group('_parseType', () {
      final typeMap = {
        'eco_tasks': AchievementType.ecoTasks,
        'points': AchievementType.points,
        'friends': AchievementType.friends,
        'leaderboard': AchievementType.leaderboard,
        'clan': AchievementType.clan,
        'streak': AchievementType.streak,
        'unknown_value': AchievementType.other,
        '': AchievementType.other,
      };

      typeMap.forEach((typeString, expectedEnum) {
        test('parses "$typeString" → $expectedEnum', () async {
          final model = await createModel({
            'title': '',
            'description': '',
            'requiredCount': 1,
            'type': typeString,
          });
          expect(model.type, expectedEnum);
        });
      });
    });
  });

  group('AchievementModel.progressLabel', () {
    AchievementModel makeModel({
      required AchievementType type,
      int requiredCount = 5,
    }) {
      return AchievementModel(
        id: 'test-id',
        title: 'Test',
        description: 'Test description',
        requiredCount: requiredCount,
        type: type,
      );
    }

    test('ecoTasks → "eco actions"', () {
      expect(makeModel(type: AchievementType.ecoTasks).progressLabel, 'eco actions');
    });

    test('points → "points"', () {
      expect(makeModel(type: AchievementType.points).progressLabel, 'points');
    });

    test('friends → "friends"', () {
      expect(makeModel(type: AchievementType.friends).progressLabel, 'friends');
    });

    test('leaderboard → "rank"', () {
      expect(makeModel(type: AchievementType.leaderboard).progressLabel, 'rank');
    });

    test('clan → "FIXME"', () {
      expect(makeModel(type: AchievementType.clan).progressLabel, 'FIXME');
    });

    test('streak → "days"', () {
      expect(makeModel(type: AchievementType.streak).progressLabel, 'days');
    });

    test('other with requiredCount == 1 → "" (binary)', () {
      expect(makeModel(type: AchievementType.other, requiredCount: 1).progressLabel, '');
    });

    test('other with requiredCount > 1 → "social actions"', () {
      expect(makeModel(type: AchievementType.other, requiredCount: 5).progressLabel, 'social actions');
    });
  });

  group('AchievementModel.isBinary', () {
    AchievementModel makeModel({
      required AchievementType type,
      required int requiredCount,
    }) {
      return AchievementModel(
        id: 'test-id',
        title: 'Test',
        description: '',
        requiredCount: requiredCount,
        type: type,
      );
    }

    test('true when type is other and requiredCount is 1', () {
      expect(
        makeModel(type: AchievementType.other, requiredCount: 1).isBinary,
        isTrue,
      );
    });

    test('false when type is other and requiredCount > 1', () {
      expect(
        makeModel(type: AchievementType.other, requiredCount: 2).isBinary,
        isFalse,
      );
    });

    test('false when type is not other, even with requiredCount == 1', () {
      for (final type in AchievementType.values.where((t) => t != AchievementType.other)) {
        expect(
          makeModel(type: type, requiredCount: 1).isBinary,
          isFalse,
          reason: '$type with requiredCount=1 should not be binary',
        );
      }
    });
  });
}