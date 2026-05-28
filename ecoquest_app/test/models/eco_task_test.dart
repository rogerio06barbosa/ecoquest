import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/eco_task.dart';

void main() {
  group('EcoTask constructor', () {
    test('sets all required fields correctly', () {
      final task = EcoTask(
        id: 'task-1',
        title: 'Plant a tree',
        description: 'Go plant a tree outside',
        points: 50,
      );

      expect(task.id, 'task-1');
      expect(task.title, 'Plant a tree');
      expect(task.description, 'Go plant a tree outside');
      expect(task.points, 50);
      expect(task.isClaimed, false);
    });

    test('isClaimed defaults to false', () {
      final task = EcoTask(
        id: 'task-2',
        title: 'Recycle',
        description: 'Recycle your trash',
        points: 10,
      );

      expect(task.isClaimed, false);
    });

    test('isClaimed can be set to true', () {
      final task = EcoTask(
        id: 'task-3',
        title: 'Use public transport',
        description: 'Take the bus instead of driving',
        points: 20,
        isClaimed: true,
      );

      expect(task.isClaimed, true);
    });

    test('isClaimed is mutable', () {
      final task = EcoTask(
        id: 'task-4',
        title: 'Save water',
        description: 'Take a shorter shower',
        points: 15,
      );

      expect(task.isClaimed, false);
      task.isClaimed = true;
      expect(task.isClaimed, true);
    });
  });

  group('EcoTask.fromFirestore', () {
    test('parses all fields correctly', () {
      final data = {
        'title': 'Compost food waste',
        'description': 'Start a compost bin at home',
        'points': 30,
      };

      final task = EcoTask.fromFirestore('doc-123', data);

      expect(task.id, 'doc-123');
      expect(task.title, 'Compost food waste');
      expect(task.description, 'Start a compost bin at home');
      expect(task.points, 30);
      expect(task.isClaimed, false);
    });

    test('uses defaults when fields are missing', () {
      final task = EcoTask.fromFirestore('doc-456', {});

      expect(task.id, 'doc-456');
      expect(task.title, '');
      expect(task.description, '');
      expect(task.points, 0);
      expect(task.isClaimed, false);
    });

    test('uses default title when title is null', () {
      final task = EcoTask.fromFirestore('doc-1', {'title': null});
      expect(task.title, '');
    });

    test('uses default description when description is null', () {
      final task = EcoTask.fromFirestore('doc-2', {'description': null});
      expect(task.description, '');
    });

    test('uses default points when points is null', () {
      final task = EcoTask.fromFirestore('doc-3', {'points': null});
      expect(task.points, 0);
    });

    test('preserves points value of 0 explicitly', () {
      final task = EcoTask.fromFirestore('doc-7', {'points': 0});
      expect(task.points, 0);
    });

    test('handles large points value', () {
      final task = EcoTask.fromFirestore('doc-8', {'points': 999999});
      expect(task.points, 999999);
    });

    test('fromFirestore always creates task with isClaimed false', () {
      final task = EcoTask.fromFirestore('doc-9', {
        'title': 'Test',
        'description': 'Test',
        'points': 10,
      });
      expect(task.isClaimed, false);
    });

    test('requiresVerification defaults to false when missing', () {
      final task = EcoTask.fromFirestore('doc-10', {});
      expect(task.requiresVerification, false);
    });

    test('requiresVerification is true when set in data', () {
      final task = EcoTask.fromFirestore('doc-11', {
        'requiresVerification': true,
      });
      expect(task.requiresVerification, true);
    });

    test('proofUrl is null when missing from data', () {
      final task = EcoTask.fromFirestore('doc-12', {});
      expect(task.proofUrl, isNull);
    });

    test('proofUrl is parsed correctly when present', () {
      final task = EcoTask.fromFirestore('doc-13', {
        'proofUrl': 'proof_stored',
      });
      expect(task.proofUrl, 'proof_stored');
    });

    test('proofUrl is mutable', () {
      final task = EcoTask.fromFirestore('doc-14', {});
      expect(task.proofUrl, isNull);
      task.proofUrl = 'proof_stored';
      expect(task.proofUrl, 'proof_stored');
    });
  });

  group('EcoTask constructor - verification fields', () {
    test('requiresVerification defaults to false', () {
      final task = EcoTask(
        id: 'v-1',
        title: 'Verify me',
        description: 'desc',
        points: 30,
      );
      expect(task.requiresVerification, false);
    });

    test('requiresVerification can be set to true', () {
      final task = EcoTask(
        id: 'v-2',
        title: 'Photo task',
        description: 'Take a photo',
        points: 50,
        requiresVerification: true,
      );
      expect(task.requiresVerification, true);
    });

    test('proofUrl can be set at construction', () {
      final task = EcoTask(
        id: 'v-3',
        title: 'Photo task',
        description: 'Take a photo',
        points: 50,
        proofUrl: 'proof_stored',
      );
      expect(task.proofUrl, 'proof_stored');
    });
  });
}
