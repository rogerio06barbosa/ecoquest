import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/services/ai_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/services/quiz_service.dart';

class QuizDialog extends StatefulWidget {
  const QuizDialog({super.key});

  @override
  State<QuizDialog> createState() => _QuizDialogState();
}

class _QuizDialogState extends State<QuizDialog> {
  final QuizService _quizService = QuizService();
  List<dynamic>? _cachedQuestions;
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  bool _isAnswered = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initQuiz();
  }

  Future<void> _initQuiz() async {
    final userUid = FirebaseAuth.instance.currentUser?.uid;
    if (userUid == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userUid).get();
      final userData = userDoc.data();

      if (userData?['quizCache'] != null && (userData!['quizCache'] as List).isNotEmpty) {
        setState(() {
          _cachedQuestions = userData['quizCache'];
          _currentIndex = userData['quizCurrentIndex'] ?? 0;
          _isLoading = false;
        });
        return;
      }

      final poolSnapshot = await FirebaseFirestore.instance
          .collection('questions_pool')
          .limit(20) 
          .get();

      if (poolSnapshot.docs.isNotEmpty) {
        List<dynamic> poolQuestions = poolSnapshot.docs.map((doc) => doc.data()).toList();
        poolQuestions.shuffle();
        final selectedQuestions = poolQuestions.take(5).toList();

        setState(() {
          _cachedQuestions = selectedQuestions;
          _isLoading = false;
        });
        await _quizService.saveProgress(selectedQuestions, 0);
        return;
      }

      String rawJson = await aiService.generateQuestions();
      String cleanJson = rawJson.replaceAll('```json', '').replaceAll('```', '').trim();
      List<dynamic> newQuestions = jsonDecode(cleanJson);

      setState(() {
        _cachedQuestions = newQuestions;
        _isLoading = false;
      });
      await _quizService.saveProgress(newQuestions, 0);

    } catch (e) {
      debugPrint("Erro ao carregar quiz: $e");
      if (mounted) Navigator.pop(context);
    }
  }

  void _handleAnswer(int index, String selectedOption, String correctAnswer) async {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswerIndex = index;
      _isAnswered = true;
    });

    if (selectedOption == correctAnswer) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'points': FieldValue.increment(150)});
            
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✨ Correct! +150 points!'),
              backgroundColor: Colors.green,
              duration: Duration(milliseconds: 800),
            ),
          );
        }
      }
    }
  }

  void _onNextPressed() async {
    if (_cachedQuestions == null) return;

    if (_currentIndex < _cachedQuestions!.length - 1) {
      setState(() {
        _currentIndex++;
        _isAnswered = false;
        _selectedAnswerIndex = null;
      });
      await _quizService.saveProgress(_cachedQuestions!, _currentIndex);
    } else {
      await _quizService.completeQuiz();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = _cachedQuestions?[_currentIndex];
    final List? options = currentQuestion?['options'];
    final String? correctAnswer = currentQuestion?['answer'];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _isLoading
            ? const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Question ${_currentIndex + 1} of ${_cachedQuestions!.length}",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text(
                    currentQuestion['question'] ?? "No question text",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),
                  
                  ...List.generate(options?.length ?? 0, (index) {
                    final option = options![index];
                    Color buttonColor = Colors.grey.shade200;

                    if (_isAnswered) {
                      if (option == correctAnswer) {
                        buttonColor = Colors.green.shade200;
                      } else if (index == _selectedAnswerIndex) {
                        buttonColor = Colors.red.shade200;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            foregroundColor: Colors.black87,
                            elevation: 0,
                          ),
                          onPressed: () => _handleAnswer(index, option, correctAnswer!),
                          child: Text(option),
                        ),
                      ),
                    );
                  }),
                  
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                      if (_isAnswered)
                        ElevatedButton(
                          onPressed: _onNextPressed,
                          child: Text(_currentIndex == _cachedQuestions!.length - 1 ? "Finish" : "Next"),
                        ),
                    ],
                  )
                ],
              ),
      ),
    );
  }
}
