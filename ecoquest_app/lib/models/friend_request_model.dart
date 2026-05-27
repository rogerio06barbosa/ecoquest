import 'package:cloud_firestore/cloud_firestore.dart';

class FriendRequestModel {
  final String id;
  final String fromUid;
  final String fromFirstName;
  final String fromLastName;
  final String fromEmail;
  final String fromProfileImageUrl; 
  final String toUid;
  final String status;
  final DateTime? createdAt;

  FriendRequestModel({
    required this.id,
    required this.fromUid,
    required this.fromFirstName,
    required this.fromLastName,
    required this.fromEmail,
    required this.fromProfileImageUrl,
    required this.toUid,
    required this.status,
    this.createdAt,
  });

  String get fromFullName => '$fromFirstName $fromLastName';

  factory FriendRequestModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return FriendRequestModel(
      id: id,
      fromUid: data['from_uid'] ?? '',
      fromFirstName: data['from_first_name'] ?? '',
      fromLastName: data['from_last_name'] ?? '',
      fromEmail: data['from_email'] ?? '',
      fromProfileImageUrl: data['from_profile_image_url'] ?? '', 
      toUid: data['to_uid'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from_uid': fromUid,
      'from_first_name': fromFirstName,
      'from_last_name': fromLastName,
      'from_email': fromEmail,
      'from_profile_image_url': fromProfileImageUrl, 
      'to_uid': toUid,
      'status': status,
      'created_at': FieldValue.serverTimestamp(),
    };
  }
}
