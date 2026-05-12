import 'package:flutter/material.dart';
import '../models/achievement_model.dart';

class AchievementCard extends StatelessWidget {
  final AchievementModel achievement;
  final bool isUnlocked;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isUnlocked ? Colors.green.shade50 : Colors.grey.shade100,
      child: ListTile(
        leading: Icon(
          isUnlocked ? Icons.lock_open : Icons.lock,
          color: isUnlocked ? const Color(0xFF58ED62) : Colors.grey,
          size: 32,
        ),
        title: Text(
          achievement.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isUnlocked ? Colors.green.shade800 : Colors.grey.shade600,
          ),
        ),
        subtitle: Text(
          achievement.description,
          style: TextStyle(
            color: isUnlocked ? Colors.green.shade700 : Colors.grey.shade500,
          ),
        ),
        trailing: isUnlocked
            ? const Icon(Icons.check_circle, color: Color(0xFF58ED62))
            : null,
      ),
    );
  }
}
