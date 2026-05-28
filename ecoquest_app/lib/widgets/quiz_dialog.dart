import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/services/ai_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/services/quiz_service.dart';
import 'dart:math';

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
      final randomTarget = Random().nextDouble();

      final allResults = await Future.wait([
        FirebaseFirestore.instance.collection('users').doc(userUid).get(),
        FirebaseFirestore.instance
            .collection('questions_pool')
            .where('randomToken', isGreaterThanOrEqualTo: randomTarget)
            .limit(10)
            .get(),
        FirebaseFirestore.instance
            .collection('questions_pool')
            .where('randomToken', isLessThan: randomTarget)
            .limit(10)
            .get(),
      ]);

      final userSnap = allResults[0] as DocumentSnapshot;
      final userData = userSnap.data() as Map<String, dynamic>?;

      if (userData?['quizCache'] != null &&
          (userData!['quizCache'] as List).isNotEmpty) {
        setState(() {
          _cachedQuestions =
              List<Map<String, dynamic>>.from(userData['quizCache']);
          _currentIndex = userData['quizCurrentIndex'] ?? 0;
          _isLoading = false;
        });
        return;
      }

      final primaryDocs = (allResults[1] as QuerySnapshot).docs;
      final fallbackDocs = (allResults[2] as QuerySnapshot).docs;

      List<Map<String, dynamic>> selectedQuestions =
          primaryDocs.map((doc) => doc.data() as Map<String, dynamic>).toList();

      if (selectedQuestions.length < 10) {
        final needed = 10 - selectedQuestions.length;
        selectedQuestions.addAll(
          fallbackDocs
              .take(needed)
              .map((doc) => doc.data() as Map<String, dynamic>),
        );
      }

      if (selectedQuestions.isEmpty) {
        final aiService = AIService();
        String response = await aiService.generateQuestions(count: 10);
        List<dynamic> aiQuestions = jsonDecode(response);

        selectedQuestions = aiQuestions
            .map((q) => {
                  'question': q['question'],
                  'options': q['options'],
                  'answer': q['answer'],
                })
            .toList();

        aiService.refreshGlobalQuestionPool(100);
      }

      selectedQuestions.shuffle();

      setState(() {
        _cachedQuestions = selectedQuestions;
        _isLoading = false;
      });

      unawaited(_quizService.saveProgress(selectedQuestions, 0));
    } catch (e) {
      debugPrint("Error uploading the quiz: $e");
      if (mounted) Navigator.pop(context);
    }
  }

  void _handleAnswer(int index, String selectedOption, String correctAnswer) {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswerIndex = index;
      _isAnswered = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDocRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    if (selectedOption == correctAnswer) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Correct! +50 points!'),
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 800),
          ),
        );
      }
      unawaited(userDocRef.update({'points': FieldValue.increment(50)}));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Incorrect! -25 points!'),
            backgroundColor: Colors.red,
            duration: Duration(milliseconds: 800),
          ),
        );
      }

      unawaited(FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(userDocRef);
        if (!snapshot.exists) return;
        final currentPoints = (snapshot.data()?['points'] ?? 0) as int;
        transaction.update(userDocRef,
            {'points': (currentPoints - 25).clamp(0, currentPoints)});
      }));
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
            ? const SizedBox(
                height: 200, child: Center(child: CircularProgressIndicator()))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Question ${_currentIndex + 1} of ${_cachedQuestions!.length}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text(
                    currentQuestion['question'] ?? "No question text",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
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
                          onPressed: () =>
                              _handleAnswer(index, option, correctAnswer!),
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
                          child: Text(
                              _currentIndex == _cachedQuestions!.length - 1
                                  ? "Finish"
                                  : "Next"),
                        ),
                    ],
                  )
                ],
              ),
      ),
    );
  }
}
