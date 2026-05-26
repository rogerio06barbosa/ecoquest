import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../achievement_model.dart';

class AchievementService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const _autoTrackedTypes = {
    AchievementType.ecoTasks,
    AchievementType.points,
  };

  static const _typeOrder = {
    AchievementType.ecoTasks: 0,
    AchievementType.points: 1,
    AchievementType.friends: 2,
    AchievementType.clan: 3,
    AchievementType.leaderboard: 4,
    AchievementType.streak: 5,
    AchievementType.other: 6,
  };

  Future<List<AchievementModel>> checkOnStartup() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];
    return _checkAllTypes(user.uid);
  }

  Future<List<AchievementModel>> checkAfterClaim(String userId) async {
    return _checkAllTypes(userId);
  }

  Future<List<AchievementModel>> _checkAllTypes(String userId) async {
    final newlyUnlocked = <AchievementModel>[];

    final ecoCount = await _getEcoTasksCount(userId);
    final points = await _getPoints(userId);

    final achievementsSnap = await _db
        .collection('achievements')
        .orderBy('requiredCount')
        .get();

    for (final doc in achievementsSnap.docs) {
      final achievement = AchievementModel.fromFirestore(doc);

      final currentProgress = _getProgressForType(
        achievement.type,
        ecoCount: ecoCount,
        points: points,
      );

      final userAchRef = _db
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .doc(achievement.id);

      final userAchSnap = await userAchRef.get();
      final alreadyUnlocked = userAchSnap.data()?['unlocked'] ?? false;

      if (_autoTrackedTypes.contains(achievement.type)) {
        await userAchRef.set({
          'progress': currentProgress,
          'unlocked': alreadyUnlocked,
        }, SetOptions(merge: true));
      }

      if (!alreadyUnlocked && currentProgress >= achievement.requiredCount) {
        await userAchRef.set({
          'unlocked': true,
          'unlockedAt': FieldValue.serverTimestamp(),
          'progress': currentProgress,
        }, SetOptions(merge: true));
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  Future<List<AchievementModel>> checkExternalAchievement(
      String userId, String achievementId) async {
    final newlyUnlocked = <AchievementModel>[];

    final userAchRef = _db
        .collection('users')
        .doc(userId)
        .collection('achievements')
        .doc(achievementId);

    final userAchSnap = await userAchRef.get();
    final alreadyUnlocked = userAchSnap.data()?['unlocked'] ?? false;
    if (alreadyUnlocked) return [];

    final currentProgress = (userAchSnap.data()?['progress'] ?? 0) as int;
    final newProgress = currentProgress + 1;

    final achDoc =
        await _db.collection('achievements').doc(achievementId).get();
    final achievement = AchievementModel.fromFirestore(achDoc);

    await userAchRef.set({
      'progress': newProgress,
      'unlocked': newProgress >= achievement.requiredCount,
      if (newProgress >= achievement.requiredCount)
        'unlockedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (newProgress >= achievement.requiredCount) {
      newlyUnlocked.add(achievement);
    }

    return newlyUnlocked;
  }

  int _getProgressForType(
    AchievementType type, {
    required int ecoCount,
    required int points,
  }) {
    switch (type) {
      case AchievementType.ecoTasks:
        return ecoCount;
      case AchievementType.points:
        return points;
      default:
        return 0;
    }
  }

  Future<int> _getEcoTasksCount(String userId) async {
    final snap = await _db
        .collection('claimed_points')
        .where('user_id', isEqualTo: userId)
        .get();
    return snap.docs.length;
  }

  Future<int> _getPoints(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    return (doc.data()?['points'] ?? 0) as int;
  }

  Future<List<AchievementModel>> checkLeaderboardAchievements(
      String userId,
      int globalRank,
      ) async {
    final newlyUnlocked = <AchievementModel>[];

    try {
      // Get all leaderboard achievements
      final achievementsSnap = await _db
          .collection('achievements')
          .where('type', isEqualTo: 'leaderboard')
          .orderBy('requiredCount')
          .get();

      for (final doc in achievementsSnap.docs) {
        final achievement = AchievementModel.fromFirestore(doc);

        final userAchRef = _db
            .collection('users')
            .doc(userId)
            .collection('achievements')
            .doc(achievement.id);

        final userAchSnap = await userAchRef.get();
        final alreadyUnlocked = userAchSnap.data()?['unlocked'] ?? false;

        // For leaderboard achievements, requiredCount is the rank threshold
        // e.g., requiredCount: 1 means "Reach #1"
        final hasReachedRank = globalRank <= achievement.requiredCount;

        // Update progress (use rank as progress)
        await userAchRef.set({
          'progress': globalRank,
          'unlocked': alreadyUnlocked || hasReachedRank,
        }, SetOptions(merge: true));

        // If newly unlocked
        if (!alreadyUnlocked && hasReachedRank) {
          await userAchRef.set({
            'unlocked': true,
            'unlockedAt': FieldValue.serverTimestamp(),
            'progress': globalRank,
          }, SetOptions(merge: true));
          newlyUnlocked.add(achievement);
        }
      }
    } catch (e) {
      print('Error checking leaderboard achievements: $e');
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
      final allAchievements =
          await _db.collection('achievements').get();

      final userDataMap = {
        for (final d in userSnap.docs) d.id: d.data(),
      };

      final items = allAchievements.docs.map((doc) {
        final a = AchievementModel.fromFirestore(doc);
        final userData = userDataMap[a.id];
        return {
          'achievement': a,
          'unlocked': userData?['unlocked'] ?? false,
          'progress': (userData?['progress'] ?? 0) as int,
        };
      }).toList();

      items.sort((a, b) {
        final aType = (a['achievement'] as AchievementModel).type;
        final bType = (b['achievement'] as AchievementModel).type;
        final typeCompare =
            (_typeOrder[aType] ?? 99).compareTo(_typeOrder[bType] ?? 99);
        if (typeCompare != 0) return typeCompare;
        final aCount = (a['achievement'] as AchievementModel).requiredCount;
        final bCount = (b['achievement'] as AchievementModel).requiredCount;
        return aCount.compareTo(bCount);
      });

      return items;
    });
  }
}
