import 'package:cloud_firestore/cloud_firestore.dart';
import '../achievement_model.dart';

class AchievementService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<AchievementModel>> checkAndUnlock(
      String userId, int totalClaimed) async {
    final newlyUnlocked = <AchievementModel>[];

    final achievementsSnap = await _db.collection('achievements').get();

    for (final doc in achievementsSnap.docs) {
      final achievement = AchievementModel.fromFirestore(doc);

      if (totalClaimed < achievement.requiredCount) continue;

      final userAchRef = _db
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .doc(achievement.id);

      final userAchSnap = await userAchRef.get();
      final alreadyUnlocked = userAchSnap.data()?['unlocked'] ?? false;

      if (!alreadyUnlocked) {
        await userAchRef.set({
          'unlocked': true,
          'unlockedAt': FieldValue.serverTimestamp(),
        });
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  Stream<List<Map<String, dynamic>>> userAchievementsStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('achievements')
        .snapshots()
        .asyncMap((userSnap) async {
          final allAchievements = await _db.collection('achievements').get();
          final unlockedIds = userSnap.docs.where((d) => d['unlocked'] == true).map((d) => d.id).toSet();

          return allAchievements.docs.map((doc) {
            final a = AchievementModel.fromFirestore(doc);
            return {
              'achievement': a,
              'unlocked': unlockedIds.contains(a.id),
            };
          }).toList();
    });
  }
}