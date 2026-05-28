import 'package:cloud_firestore/cloud_firestore.dart';

enum AchievementType {
  ecoTasks,
  points,
  friends,
  leaderboard,
  clan,
  streak,
  other
}

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final int requiredCount;
  final AchievementType type;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredCount,
    required this.type,
  });

  factory AchievementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AchievementModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      requiredCount: (data['requiredCount'] ?? 0) as int,
      type: _parseType(data['type'] ?? 'eco_tasks'),
    );
  }

  static AchievementType _parseType(String type) {
    switch (type) {
      case 'points':
        return AchievementType.points;
      case 'eco_tasks':
        return AchievementType.ecoTasks;
      case 'friends':
        return AchievementType.friends;
      case 'leaderboard':
        return AchievementType.leaderboard;
      case 'clan':
        return AchievementType.clan;
      case 'streak':
        return AchievementType.streak;
      default:
        return AchievementType.other;
    }
  }

  String get progressLabel {
    switch (type) {
      case AchievementType.ecoTasks:
        return 'eco actions';
      case AchievementType.points:
        return 'points';
      case AchievementType.friends:
        return 'friends';
      case AchievementType.leaderboard:
        return 'rank';
      case AchievementType.clan:
        return 'FIXME';
      case AchievementType.streak:
        return 'days';
      case AchievementType.other:
        return requiredCount == 1 ? '' : 'social actions';
    }
  }

  bool get isBinary => type == AchievementType.other && requiredCount == 1;
}
