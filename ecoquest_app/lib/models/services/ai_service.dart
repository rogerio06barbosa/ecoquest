import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

abstract class AIModel {
  Future<String?> generate(String prompt);
}

class FirebaseAIModel implements AIModel {
  final GenerativeModel _model;

  FirebaseAIModel(this._model);

  @override
  Future<String?> generate(String prompt) async {
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text;
  }
}

final aiService = AIService();

class AIService {
  final FirebaseFirestore _db;
  final AIModel _model;

  AIService({FirebaseFirestore? db, AIModel? model})
      : _db = db ?? FirebaseFirestore.instance,
        _model = model ??
            FirebaseAIModel(
              FirebaseAI.googleAI().generativeModel(
                model: 'gemini-3-flash-preview',
              ),
            );

  Future<String> generateTasks({int count = 3}) async {
    try {
      final msg =
          "Generate $count eco-friendly daily tasks. Return strictly raw JSON: [{'title': '...', 'description': '...'}]. No markdown, no conversational text.";
      return await _model.generate(msg) ?? '[]';
    } catch (e) {
      debugPrint("Error generating tasks: $e");
      return '[]';
    }
  }

  Future<void> populateTasksPool(int totalToGenerate) async {
    int generated = 0;
    const stepSize = 15;

    while (generated < totalToGenerate) {
      int remaining = totalToGenerate - generated;
      int currentRequestCount = (remaining > stepSize) ? stepSize : remaining;

      bool success = await refreshGlobalTaskPool(currentRequestCount);
      if (success) {
        generated += currentRequestCount;
        debugPrint("🚀 Tasks Progress: $generated/$totalToGenerate added.");
      }

      await Future.delayed(const Duration(seconds: 4));
    }
    debugPrint("✅ Tasks Pool populated successfully!");
  }

  Future<bool> refreshGlobalTaskPool(int count) async {
    try {
      final msg =
          "Generate $count unique eco-friendly daily tasks for sustainability. "
          "Return strictly raw JSON format without markdown: [{'title': '...', 'description': '...'}].";

      final text = await _model.generate(msg);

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
              ...t,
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
      final msg =
          "Generate $count multiple-choice questions about sustainability. Return strictly raw JSON: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. No markdown.";
      return await _model.generate(msg) ?? '[]';
    } catch (e) {
      debugPrint("Error generating questions: $e");
      return '[]';
    }
  }

  Future<void> populateQuestionsPool(int totalToGenerate) async {
    int generated = 0;
    const stepSize = 15;

    while (generated < totalToGenerate) {
      int remaining = totalToGenerate - generated;
      int currentRequestCount = (remaining > stepSize) ? stepSize : remaining;

      bool success = await refreshGlobalQuestionPool(currentRequestCount);
      if (success) {
        generated += currentRequestCount;
        debugPrint("🚀 Questions Progress: $generated/$totalToGenerate added.");
      }
      await Future.delayed(const Duration(seconds: 4));
    }
    debugPrint("✅ Questions Pool populated successfully!");
  }

  Future<bool> refreshGlobalQuestionPool(int count) async {
    try {
      final msg =
          "Generate $count unique multiple-choice questions about sustainability and ecology. "
          "Return strictly raw JSON format: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. "
          "No markdown.";

      final text = await _model.generate(msg);

      if (text != null) {
        String cleanJson =
            text.replaceAll('```json', '').replaceAll('```', '').trim();

        List<dynamic> newQuestions = jsonDecode(cleanJson);
        final collection = _db.collection('questions_pool');

        WriteBatch batch = _db.batch();
        int operationCount = 0;

        for (var q in newQuestions) {
          if (q['question'] != null && q['answer'] != null) {
            batch.set(collection.doc(), {
              ...q,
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
      await _model.generate('ping');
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