import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final aiService = AIService();

class AIService {
  GenerativeModel get _model => FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3-flash-preview',
      );

  Future<String> generateTasks() async {
    try {
      const msg = "Generate 3 eco-friendly daily tasks. Return the response strictly in JSON format as a list of objects with 'title' and 'description'. Example: [{'title': '...', 'description': '...'}]. No conversational text.";
      final prompt = [Content.text(msg)];
      final response = await _model.generateContent(prompt);
      return response.text ?? "[]";
    } catch (e) {
      debugPrint("Error generating tasks: $e");
      return "[]";
    }
  }

  Future<String> generateQuestions() async {
    try {
      const msg = "Generate 5 multiple-choice questions about sustainability. Return strictly raw JSON: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. No markdown.";
      final prompt = [Content.text(msg)];
      final response = await _model.generateContent(prompt);
      return response.text ?? "[]";
    } catch (e) {
      debugPrint("Error generating questions: $e");
      return "[]";
    }
  }

  Future<void> populateMassivePool(int totalToGenerate) async {
    int generated = 0;
    const stepSize = 10; 

    while (generated < totalToGenerate) {
      int remaining = totalToGenerate - generated;
      int currentRequestCount = (remaining > stepSize) ? stepSize : remaining;

      bool success = await refreshGlobalQuestionPool(currentRequestCount);
      if (success) {
        generated += currentRequestCount;
        debugPrint("Progress: $generated/$totalToGenerate questions added.");
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<bool> refreshGlobalQuestionPool(int count) async {
    try {
      final msg = "Generate $count unique multiple-choice questions about sustainability and ecology. "
          "Return strictly raw JSON format: [{'question': '...', 'options': ['...', '...', '...', '...'], 'answer': '...'}]. "
          "Do not use markdown code blocks.";

      final prompt = [Content.text(msg)];
      final response = await _model.generateContent(prompt);

      if (response.text != null) {
        String cleanJson = response.text!
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        
        List<dynamic> newQuestions = jsonDecode(cleanJson);

        final batch = FirebaseFirestore.instance.batch();
        final collection = FirebaseFirestore.instance.collection('questions_pool');

        for (var q in newQuestions) {
          if (q['question'] != null && q['answer'] != null) {
            final docRef = collection.doc(); 
            batch.set(docRef, {
              ...q,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }
        
        await batch.commit();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Detailed Error Refreshing Pool: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> checkStatus() async {
    final stopwatch = Stopwatch()..start();
    try {
      final content = [Content.text('ping')];
      await _model.generateContent(content);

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
