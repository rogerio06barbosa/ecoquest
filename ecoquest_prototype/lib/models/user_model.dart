class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String ? phoneNumber;
  final bool hasSeenGuide;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.hasSeenGuide = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'has_seen_guide': hasSeenGuide,
    };
  }

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      uid: id,
      firstName: data['first_name'] ?? '',
      lastName: data['last_name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phone_number'] ?? '',
      hasSeenGuide: data['hasSeenGuide'] ?? false,
    );
  }
}