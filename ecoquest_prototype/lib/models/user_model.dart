class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String ? phoneNumber;
  final bool hasSeenGuide;

  final int daysWithoutGoal;
  final bool reachedWeeklyGoal;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.hasSeenGuide = false,
    this.daysWithoutGoal = 0, 
    this.reachedWeeklyGoal = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'has_seen_guide': hasSeenGuide,
      'days_without_goal': daysWithoutGoal,
      'reached_weekly_goal': reachedWeeklyGoal,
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
      daysWithoutGoal: data['days_without_goal'] ?? 0,
      reachedWeeklyGoal: data['reached_weekly_goal'] ?? false,
    );
  }
}