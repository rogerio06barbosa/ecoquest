class FriendModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final int points;
  final String profileImageUrl; 

  FriendModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.points = 0,
    this.profileImageUrl = '',
  });

  String get fullName => '$firstName $lastName';

  factory FriendModel.fromFirestore(Map<String, dynamic> data, String id) {
    return FriendModel(
      uid: id,
      firstName: data['first_name'] ?? '',
      lastName: data['last_name'] ?? '',
      email: data['email'] ?? '',
      points: (data['points'] ?? 0) as int,
      profileImageUrl: data['profileImageUrl'] ?? '', 
    );
  }
}
