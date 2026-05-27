import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final bool hasSeenGuide;
  final int points;
  final int daysWithoutGoal;
  final bool reachedWeeklyGoal;
  final DateTime? lastQuizDate;
  final List<dynamic>? quizCache;
  final int quizCurrentIndex;
  final int currentStreak;
  final DateTime? lastTaskDate;
  final List<String> completedDates;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.hasSeenGuide = false,
    this.points = 0,
    this.daysWithoutGoal = 0,
    this.reachedWeeklyGoal = false,
    this.lastQuizDate,
    this.quizCache,
    this.quizCurrentIndex = 0,
    this.currentStreak = 0,
    this.lastTaskDate,
    this.completedDates = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'has_seen_guide': hasSeenGuide,
      'points': points,
      'days_without_goal': daysWithoutGoal,
      'reached_weekly_goal': reachedWeeklyGoal,
      'lastQuizDate': lastQuizDate != null ? Timestamp.fromDate(lastQuizDate!) : null,
      'quizCache': quizCache,
      'quizCurrentIndex': quizCurrentIndex,
      'currentStreak': currentStreak,
      'lastTaskDate': lastTaskDate != null ? Timestamp.fromDate(lastTaskDate!) : null,
      'completedDates': completedDates,
    };
  }

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      uid: id,
      firstName: data['first_name'] ?? '',
      lastName: data['last_name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phone_number'] ?? '',
      hasSeenGuide: data['has_seen_guide'] ?? false,
      points: data['points'] ?? 0,
      daysWithoutGoal: data['days_without_goal'] ?? 0,
      reachedWeeklyGoal: data['reached_weekly_goal'] ?? false,
      lastQuizDate: (data['lastQuizDate'] as Timestamp?)?.toDate(),
      quizCache: data['quizCache'] as List<dynamic>?,
      quizCurrentIndex: data['quizCurrentIndex'] ?? 0,
      currentStreak: data['currentStreak'] ?? 0,
      lastTaskDate: (data['lastTaskDate'] as Timestamp?)?.toDate(),
      completedDates: List<String>.from(data['completedDates'] ?? []),
    );
  }
}