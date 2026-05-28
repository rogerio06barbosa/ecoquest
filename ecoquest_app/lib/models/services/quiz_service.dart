import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class QuizService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  QuizService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<bool> isQuizLocked() async {
    if (_userId == null) return false;

    try {
      final doc = await _db.collection('users').doc(_userId).get();
      if (!doc.exists) return false;

      final lastDate = doc.data()?['lastQuizDate'] as Timestamp?;
      if (lastDate == null) return false;

      final difference = DateTime.now().difference(lastDate.toDate());

      return difference.inHours < 3;
    } catch (e) {
      debugPrint("Error verifying quiz lock: $e");
      return false;
    }
  }

  Future<void> saveProgress(List<dynamic> questions, int currentIndex) async {
    if (_userId == null) return;

    try {
      await _db.collection('users').doc(_userId).update({
        'quizCache': questions,
        'quizCurrentIndex': currentIndex,
      });
    } catch (e) {
      debugPrint("Error saving quiz progress: $e");
    }
  }

  Future<void> completeQuiz() async {
    if (_userId == null) return;

    try {
      await _db.collection('users').doc(_userId).update({
        'lastQuizDate': FieldValue.serverTimestamp(),
        'quizCache': null,
        'quizCurrentIndex': 0,
      });
    } catch (e) {
      debugPrint("Error ending quiz: $e");
    }
  }

  Future<String> getTimeRemaining() async {
    if (_userId == null) return "";

    try {
      final doc = await _db.collection('users').doc(_userId).get();
      final lastDate = doc.data()?['lastQuizDate'] as Timestamp?;

      if (lastDate == null) return "";

      final nextAvailable = lastDate.toDate().add(const Duration(hours: 3));
      final remaining = nextAvailable.difference(DateTime.now());

      if (remaining.isNegative) return "";

      if (remaining.inHours > 0) {
        return "${remaining.inHours}h ${remaining.inMinutes.remainder(60)}m";
      } else {
        return "${remaining.inMinutes}m";
      }
    } catch (e) {
      debugPrint("Error getting time remaining: $e");
      return "";
    }
  }
}
