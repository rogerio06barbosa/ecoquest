import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/eco_task.dart';

void main() {
  group('EcoTask model', () {
    test('Default isClaimed is false', () {
      final task =
          EcoTask(id: '1', title: 'Test', description: 'Desc', points: 10);
      expect(task.isClaimed, isFalse);
    });

    test('Can set isClaimed to true', () {
      final task =
          EcoTask(id: '1', title: 'Test', description: 'Desc', points: 10);
      task.isClaimed = true;
      expect(task.isClaimed, isTrue);
    });

    test('fromFirestore creates correct task', () {
      final task = EcoTask.fromFirestore('abc', {
        'title': 'Use a reusable cup',
        'description': 'Bring your own cup',
        'points': 20,
      });

      expect(task.id, 'abc');
      expect(task.title, 'Use a reusable cup');
      expect(task.description, 'Bring your own cup');
      expect(task.points, 20);
      expect(task.isClaimed, isFalse);
    });

    test('fromFirestore handles missing fields with defaults', () {
      final task = EcoTask.fromFirestore('x', {});
      expect(task.title, '');
      expect(task.description, '');
      expect(task.points, 0);
    });

    test('fromFirestore handles null title', () {
      final task = EcoTask.fromFirestore('x', {'title': null, 'points': 5});
      expect(task.title, '');
      expect(task.points, 5);
    });

    test('points field stores correct value', () {
      final task = EcoTask(
          id: '2', title: 'Walk', description: 'Walk to work', points: 50);
      expect(task.points, 50);
    });
  });
}
