import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

final aiService = AIService();

class AIService {
  GenerativeModel get _model => FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3-flash-preview',
  );

  Future<String> AIChat(String msg) async {
    try {
      final prompt = [Content.text(msg)];
      final response = await _model.generateContent(prompt);
      return response.text ?? "No answer from AI.";
    } catch (e) {
      return "Communication error: $e";
    }
  }

  Future<Map<String, dynamic>> checkStatus() async {
    final stopwatch = Stopwatch()..start();
    try {
      // Teste de conectividade real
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
      debugPrint("Detailed AI Error: $e"); 
      
      return {
        'connected': false,
        'latency': 0,
        'model': 'Error',
        'error': e.toString(),
      };
    }
  }
}
