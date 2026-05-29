import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/services/ai_service.dart';

AIService _makeService(
  FakeFirebaseFirestore firestore, {
  String? response,
  bool throws = false,
}) =>
    AIService(
      db: firestore,
      generate: (_) async {
        if (throws) throw Exception('AI error');
        return response;
      },
    );

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('generateTasks', () {
    test('returns model response text when successful', () async {
      const text =
          '[{"title": "Save water", "description": "Take shorter showers"}]';
      final service = _makeService(fakeFirestore, response: text);

      expect(await service.generateTasks(), text);
    });

    test('returns "[]" when model returns null', () async {
      final service = _makeService(fakeFirestore, response: null);

      expect(await service.generateTasks(), '[]');
    });

    test('returns "[]" when model throws', () async {
      final service = _makeService(fakeFirestore, throws: true);

      expect(await service.generateTasks(), '[]');
    });

    test('calls generate once per invocation', () async {
      int calls = 0;
      final service = AIService(
        db: fakeFirestore,
        generate: (_) async {
          calls++;
          return '[]';
        },
      );

      await service.generateTasks(count: 5);

      expect(calls, 1);
    });
  });

  group('generateQuestions', () {
    test('returns model response text when successful', () async {
      const text =
          '[{"question": "Why recycle?", "options": ["a","b","c","d"], "answer": "a"}]';
      final service = _makeService(fakeFirestore, response: text);

      expect(await service.generateQuestions(), text);
    });

    test('returns "[]" when model returns null', () async {
      final service = _makeService(fakeFirestore, response: null);

      expect(await service.generateQuestions(), '[]');
    });

    test('returns "[]" when model throws', () async {
      final service = _makeService(fakeFirestore, throws: true);

      expect(await service.generateQuestions(), '[]');
    });
  });

  group('refreshGlobalTaskPool', () {
    test('returns true and writes tasks to Firestore for valid JSON', () async {
      const json = '[{"title": "Recycle", "description": "Sort your waste"}]';
      final service = _makeService(fakeFirestore, response: json);

      final result = await service.refreshGlobalTaskPool(1);

      expect(result, true);
      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 1);
      expect(snapshot.docs.first.data()['title'], 'Recycle');
      expect(snapshot.docs.first.data()['description'], 'Sort your waste');
    });

    test('writes multiple tasks in one call', () async {
      final json = jsonEncode([
        {'title': 'Task A', 'description': 'Desc A'},
        {'title': 'Task B', 'description': 'Desc B'},
        {'title': 'Task C', 'description': 'Desc C'},
      ]);
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalTaskPool(3);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 3);
    });

    test('strips markdown code fences before parsing', () async {
      const json =
          '```json\n[{"title": "Use a bike", "description": "Ride to work"}]\n```';
      final service = _makeService(fakeFirestore, response: json);

      final result = await service.refreshGlobalTaskPool(1);

      expect(result, true);
      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 1);
    });

    test('skips tasks missing title', () async {
      const json = '[{"description": "No title here"}]';
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalTaskPool(1);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 0);
    });

    test('skips tasks missing description', () async {
      const json = '[{"title": "No description"}]';
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalTaskPool(1);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 0);
    });

    test('writes topic and randomToken fields', () async {
      const json =
          '[{"title": "Compost", "description": "Start a compost bin"}]';
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalTaskPool(1);

      final data = (await fakeFirestore.collection('tasks_pool').get())
          .docs
          .first
          .data();
      expect(data.containsKey('topic'), true);
      expect(data.containsKey('randomToken'), true);
    });

    test('returns false when model returns null', () async {
      final service = _makeService(fakeFirestore, response: null);

      expect(await service.refreshGlobalTaskPool(1), false);
    });

    test('returns false when model throws', () async {
      final service = _makeService(fakeFirestore, throws: true);

      expect(await service.refreshGlobalTaskPool(1), false);
    });
  });

  group('refreshGlobalQuestionPool', () {
    test('returns true and writes questions to Firestore for valid JSON',
        () async {
      const json =
          '[{"question": "Why recycle?", "options": ["a","b","c","d"], "answer": "a"}]';
      final service = _makeService(fakeFirestore, response: json);

      final result = await service.refreshGlobalQuestionPool(1);

      expect(result, true);
      final snapshot = await fakeFirestore.collection('questions_pool').get();
      expect(snapshot.docs.length, 1);
      expect(snapshot.docs.first.data()['question'], 'Why recycle?');
    });

    test('skips questions missing required fields', () async {
      const json = '[{"question": "Missing answer and options"}]';
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalQuestionPool(1);

      final snapshot = await fakeFirestore.collection('questions_pool').get();
      expect(snapshot.docs.length, 0);
    });

    test('writes topic and randomToken fields', () async {
      const json =
          '[{"question": "What is composting?", "options": ["a","b","c","d"], "answer": "b"}]';
      final service = _makeService(fakeFirestore, response: json);

      await service.refreshGlobalQuestionPool(1);

      final data = (await fakeFirestore.collection('questions_pool').get())
          .docs
          .first
          .data();
      expect(data.containsKey('topic'), true);
      expect(data.containsKey('randomToken'), true);
    });

    test('returns false when model returns null', () async {
      final service = _makeService(fakeFirestore, response: null);

      expect(await service.refreshGlobalQuestionPool(1), false);
    });

    test('returns false when model throws', () async {
      final service = _makeService(fakeFirestore, throws: true);

      expect(await service.refreshGlobalQuestionPool(1), false);
    });
  });

  group('checkStatus', () {
    test('returns connected: true with model name when model responds',
        () async {
      final service = _makeService(fakeFirestore, response: 'pong');

      final result = await service.checkStatus();

      expect(result['connected'], true);
      expect(result['model'], 'Gemini-3-Flash');
      expect(result['latency'], isA<int>());
    });

    test('returns connected: false with error when model throws', () async {
      final service = _makeService(fakeFirestore, throws: true);

      final result = await service.checkStatus();

      expect(result['connected'], false);
      expect(result['latency'], 0);
      expect(result.containsKey('error'), true);
    });
  });
}
