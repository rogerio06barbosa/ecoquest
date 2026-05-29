import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/services/achievement_service.dart';
import '../models/achievement_model.dart';
import '../widgets/achievement_card.dart';
import '../widgets/user_onboarding.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No user connected.')),
      );
    }

    final service = AchievementService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        centerTitle: true,
        backgroundColor: const Color(0xFF58ED62),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: service.userAchievementsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading achievements.'));
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text('No achievements available yet.'));
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            UserOnboarding().continueAchievementsTutorial(context);
          });

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final achievement =
                  items[index]['achievement'] as AchievementModel;
              final isUnlocked = items[index]['unlocked'] as bool;
              final progress = items[index]['progress'] as int;

              return Container(
                key: index == 0
                    ? UserOnboarding().achievementFirstCardKey
                    : null,
                child: AchievementCard(
                  achievement: achievement,
                  isUnlocked: isUnlocked,
                  currentProgress: progress,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
