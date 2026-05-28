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
  final String bio;
  final String profileImageUrl;
  final int dailyGoal;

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
    this.bio = '',
    this.profileImageUrl = '',
    this.dailyGoal = 100,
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
      'lastQuizDate':
          lastQuizDate != null ? Timestamp.fromDate(lastQuizDate!) : null,
      'quizCache': quizCache,
      'quizCurrentIndex': quizCurrentIndex,
      'currentStreak': currentStreak,
      'lastTaskDate':
          lastTaskDate != null ? Timestamp.fromDate(lastTaskDate!) : null,
      'completedDates': completedDates,
      'bio': bio,
      'profileImageUrl': profileImageUrl,
      'dailyGoal': dailyGoal,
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
      bio: data['bio'] ?? '',
      profileImageUrl: data['profileImageUrl'] ?? '',
      dailyGoal: data['dailyGoal'] ?? 100,
    );
  }

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    bool? hasSeenGuide,
    int? points,
    int? daysWithoutGoal,
    bool? reachedWeeklyGoal,
    DateTime? lastQuizDate,
    List<dynamic>? quizCache,
    int? quizCurrentIndex,
    String? bio,
    String? profileImageUrl,
    int? dailyGoal,
  }) {
    return UserModel(
      uid: uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      hasSeenGuide: hasSeenGuide ?? this.hasSeenGuide,
      points: points ?? this.points,
      daysWithoutGoal: daysWithoutGoal ?? this.daysWithoutGoal,
      reachedWeeklyGoal: reachedWeeklyGoal ?? this.reachedWeeklyGoal,
      lastQuizDate: lastQuizDate ?? this.lastQuizDate,
      quizCache: quizCache ?? this.quizCache,
      quizCurrentIndex: quizCurrentIndex ?? this.quizCurrentIndex,
      bio: bio ?? this.bio,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}
