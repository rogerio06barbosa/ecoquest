import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

typedef GenerateContentFn = Future<String?> Function(String prompt);

GenerateContentFn _buildDefaultFn() {
  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3-flash-preview',
  );
  return (prompt) async {
    final response = await model.generateContent([Content.text(prompt)]);
    return response.text;
  };
}

class AIService {
  final FirebaseFirestore _db;
  final GenerateContentFn _generate;

  AIService({
    FirebaseFirestore? db,
    GenerateContentFn? generate,
  })  : _db = db ?? FirebaseFirestore.instance,
        _generate = generate ?? _buildDefaultFn();

  final List<String> _ecoTopics = [
    'water conservation',
    'energy efficiency',
    'recycling and waste sorting',
    'sustainable mobility and transport',
    'reducing single-use plastics',
    'sustainable food and zero waste',
    'composting and gardening',
    'sustainable fashion and second-hand clothing',
    'e-waste and batteries',
    'digital pollution and cloud storage',
    'biodiversity preservation'
  ];

  Future<String> generateTasks({int count = 3}) async {
    try {
      final random = Random();
      String randomTopic = _ecoTopics[random.nextInt(_ecoTopics.length)];

      final msg =
          "Generate $count unique eco-friendly daily tasks strictly focused on the topic of '$randomTopic'. "
          "Return strictly raw JSON: [{'title': '...', 'description': '...'}]. No markdown, no conversational text.";

      return await _generate(msg) ?? "[]";
    } catch (e) {
      debugPrint("Error generating tasks: $e");
      return '[]';
    }
  }

  Future<void> populateTasksPool(int totalToGenerate) async {
    int generated = 0;
    const stepSize = 10;

    while (generated < totalToGenerate) {
      int remaining = totalToGenerate - generated;
      int currentRequestCount = (remaining > stepSize) ? stepSize : remaining;

      bool success = await refreshGlobalTaskPool(currentRequestCount);
      if (success) {
        generated += currentRequestCount;
        debugPrint("🚀 Tasks Progress: $generated/$totalToGenerate added.");
      }

      await Future.delayed(const Duration(seconds: 12));
    }
    debugPrint("✅ Tasks Pool populated successfully!");
  }

  Future<bool> refreshGlobalTaskPool(int count) async {
    try {
      final random = Random();
      String randomTopic = _ecoTopics[random.nextInt(_ecoTopics.length)];

      final msg =
          "Generate $count unique eco-friendly daily tasks strictly focused on the topic of '$randomTopic'. "
          "Return strictly raw JSON format without markdown: [{'title': '...', 'description': '...'}].";

      final text = await _generate(msg);

      if (text != null) {
        String cleanJson =
            text.replaceAll('```json', '').replaceAll('```', '').trim();
        List<dynamic> newTasks = jsonDecode(cleanJson);
        final collection = _db.collection('tasks_pool');

        WriteBatch batch = _db.batch();
        int operationCount = 0;

        for (var t in newTasks) {
          if (t['title'] != null && t['description'] != null) {
            batch.set(collection.doc(), {
              'title': t['title'].toString(),
              'description': t['description'].toString(),
              'topic': randomTopic,
              'randomToken': random.nextDouble(),
              'createdAt': FieldValue.serverTimestamp(),
            });
            operationCount++;

            if (operationCount >= 450) {
              await batch.commit();
              batch = _db.batch();
              operationCount = 0;
            }
          }
        }

        if (operationCount > 0) await batch.commit();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Detailed Error Refreshing Tasks Pool: $e");
      return false;
    }
  }

  Future<String> generateQuestions({int count = 5}) async {
    try {
      final random = Random();
      String randomTopic = _ecoTopics[random.nextInt(_ecoTopics.length)];

      final msg =
          "Generate $count unique multiple-choice questions about sustainability, specifically focusing on '$randomTopic'. "
          "Return strictly raw JSON: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. No markdown.";

      return await _generate(msg) ?? "[]";
    } catch (e) {
      debugPrint("Error generating questions: $e");
      return '[]';
    }
  }

  Future<void> populateQuestionsPool(int totalToGenerate) async {
    int generated = 0;
    const stepSize = 10;

    while (generated < totalToGenerate) {
      int remaining = totalToGenerate - generated;
      int currentRequestCount = (remaining > stepSize) ? stepSize : remaining;

      bool success = await refreshGlobalQuestionPool(currentRequestCount);
      if (success) {
        generated += currentRequestCount;
        debugPrint("🚀 Questions Progress: $generated/$totalToGenerate added.");
      }

      await Future.delayed(const Duration(seconds: 12));
    }
    debugPrint("✅ Questions Pool populated successfully!");
  }

  Future<bool> refreshGlobalQuestionPool(int count) async {
    try {
      final random = Random();
      String randomTopic = _ecoTopics[random.nextInt(_ecoTopics.length)];

      final msg =
          "Generate $count unique multiple-choice questions about sustainability, specifically focusing on '$randomTopic'. "
          "Return strictly raw JSON format: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. No markdown.";

      final text = await _generate(msg);

      if (text != null) {
        String cleanJson =
            text.replaceAll('```json', '').replaceAll('```', '').trim();
        List<dynamic> newQuestions = jsonDecode(cleanJson);
        final collection = _db.collection('questions_pool');

        WriteBatch batch = _db.batch();
        int operationCount = 0;

        for (var q in newQuestions) {
          if (q['question'] != null &&
              q['answer'] != null &&
              q['options'] != null) {
            batch.set(collection.doc(), {
              'question': q['question'].toString(),
              'options': List<String>.from(q['options']),
              'answer': q['answer'].toString(),
              'topic': randomTopic,
              'randomToken': random.nextDouble(),
              'createdAt': FieldValue.serverTimestamp(),
            });
            operationCount++;

            if (operationCount >= 450) {
              await batch.commit();
              batch = _db.batch();
              operationCount = 0;
            }
          }
        }

        if (operationCount > 0) await batch.commit();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Detailed Error Refreshing Questions Pool: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> checkStatus() async {
    final stopwatch = Stopwatch()..start();
    try {
      await _generate('ping');
      stopwatch.stop();
      return {
        'connected': true,
        'latency': stopwatch.elapsedMilliseconds,
        'model': 'Gemini-3-Flash',
      };
    } catch (e) {
      stopwatch.stop();
      return {
        'connected': false,
        'latency': 0,
        'model': 'Error',
        'error': e.toString(),
      };
    }
  }
}
