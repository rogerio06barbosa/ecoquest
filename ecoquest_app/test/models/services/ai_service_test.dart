import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/services/ai_service.dart';

class FakeAIModel implements AIModel {
  final String? fixedResponse;
  final bool shouldThrow;

  FakeAIModel({this.fixedResponse, this.shouldThrow = false});

  @override
  Future<String?> generate(String prompt) async {
    if (shouldThrow) throw Exception('Fake AI error');
    return fixedResponse;
  }
}

AIService _makeService(FakeFirebaseFirestore firestore, FakeAIModel model) =>
    AIService(db: firestore, model: model);

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
  });

  group('generateTasks', () {
    test('returns raw JSON string from model', () async {
      final json = '[{"title": "Task 1", "description": "Desc 1"}]';
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.generateTasks(count: 1);

      expect(result, json);
    });

    test('returns "[]" when model returns null', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: null),
      );

      expect(await service.generateTasks(), '[]');
    });

    test('returns "[]" when model throws', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(shouldThrow: true),
      );

      expect(await service.generateTasks(), '[]');
    });
  });

  group('generateQuestions', () {
    test('returns raw JSON string from model', () async {
      final json =
          '[{"question": "Q?", "options": ["A","B","C","D"], "answer": "A"}]';
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.generateQuestions(count: 1);

      expect(result, json);
    });

    test('returns "[]" when model returns null', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: null),
      );

      expect(await service.generateQuestions(), '[]');
    });

    test('returns "[]" when model throws', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(shouldThrow: true),
      );

      expect(await service.generateQuestions(), '[]');
    });
  });

  group('refreshGlobalTaskPool', () {
    test('returns false when model returns null', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: null),
      );

      expect(await service.refreshGlobalTaskPool(2), false);
    });

    test('returns false when model throws', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(shouldThrow: true),
      );

      expect(await service.refreshGlobalTaskPool(2), false);
    });

    test('returns true and writes valid tasks to Firestore', () async {
      final json =
          '[{"title": "Plant a tree", "description": "Go plant one today"},'
          ' {"title": "Recycle", "description": "Sort your waste"}]';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.refreshGlobalTaskPool(2);

      expect(result, true);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 2);
      expect(snapshot.docs.first.data()['title'], isNotNull);
      expect(snapshot.docs.first.data()['description'], isNotNull);
    });

    test('strips markdown fences before parsing JSON', () async {
      final json =
          '```json\n[{"title": "Save water", "description": "Take shorter showers"}]\n```';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.refreshGlobalTaskPool(1);

      expect(result, true);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 1);
    });

    test('skips tasks with missing title or description', () async {
      final json =
          '[{"title": "Valid Task", "description": "Valid desc"},'
          ' {"title": null, "description": "No title"},'
          ' {"description": "Also no title"}]';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      await service.refreshGlobalTaskPool(3);

      final snapshot = await fakeFirestore.collection('tasks_pool').get();
      expect(snapshot.docs.length, 1);
    });
  });

  group('refreshGlobalQuestionPool', () {
    test('returns false when model returns null', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: null),
      );

      expect(await service.refreshGlobalQuestionPool(2), false);
    });

    test('returns false when model throws', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(shouldThrow: true),
      );

      expect(await service.refreshGlobalQuestionPool(2), false);
    });

    test('returns true and writes valid questions to Firestore', () async {
      final json =
          '[{"question": "What is recycling?", "options": ["A","B","C","D"], "answer": "A"},'
          ' {"question": "Why compost?", "options": ["A","B","C","D"], "answer": "B"}]';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.refreshGlobalQuestionPool(2);

      expect(result, true);

      final snapshot = await fakeFirestore.collection('questions_pool').get();
      expect(snapshot.docs.length, 2);
      expect(snapshot.docs.first.data()['question'], isNotNull);
      expect(snapshot.docs.first.data()['answer'], isNotNull);
    });

    test('strips markdown fences before parsing JSON', () async {
      final json =
          '```json\n[{"question": "Q?", "options": ["A","B","C","D"], "answer": "A"}]\n```';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      final result = await service.refreshGlobalQuestionPool(1);

      expect(result, true);

      final snapshot = await fakeFirestore.collection('questions_pool').get();
      expect(snapshot.docs.length, 1);
    });

    test('skips questions with missing question or answer fields', () async {
      final json =
          '[{"question": "Valid?", "options": ["A","B","C","D"], "answer": "A"},'
          ' {"question": null, "answer": "B"},'
          ' {"options": ["A","B","C","D"]}]';

      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: json),
      );

      await service.refreshGlobalQuestionPool(3);

      final snapshot = await fakeFirestore.collection('questions_pool').get();
      expect(snapshot.docs.length, 1);
    });
  });

  group('checkStatus', () {
    test('returns connected true with latency when model responds', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(fixedResponse: 'pong'),
      );

      final result = await service.checkStatus();

      expect(result['connected'], true);
      expect(result['latency'], isA<int>());
      expect(result['model'], 'Gemini-3-Flash');
    });

    test('returns connected false when model throws', () async {
      final service = _makeService(
        fakeFirestore,
        FakeAIModel(shouldThrow: true),
      );

      final result = await service.checkStatus();

      expect(result['connected'], false);
      expect(result['latency'], 0);
      expect(result['model'], 'Error');
      expect(result['error'], isNotNull);
    });
  });
}