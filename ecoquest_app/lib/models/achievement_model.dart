import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final int requiredCount;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredCount,
  });

  factory AchievementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AchievementModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      requiredCount: (data['requiredCount'] ?? 0) as int,
    );
  }
}
