import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../achievement_model.dart';
import 'package:flutter/foundation.dart';

class AchievementService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  AchievementService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const _autoTrackedTypes = {
    AchievementType.ecoTasks,
    AchievementType.points,
    AchievementType.streak,
    AchievementType.friends,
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
    final user = _auth.currentUser;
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
    final streak = await _getStreak(userId);
    final friendsCount = await _getFriendsCount(userId);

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
        streak: streak,
        friendsCount: friendsCount,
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
        required int streak,
        required int friendsCount,
      }) {
    switch (type) {
      case AchievementType.ecoTasks:
        return ecoCount;
      case AchievementType.points:
        return points;
      case AchievementType.streak:
        return streak;
      case AchievementType.friends:
        return friendsCount;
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

  Future<int> _getStreak(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    return (doc.data()?['currentStreak'] ?? 0) as int;
  }

  Future<int> _getFriendsCount(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('friends')
        .get();
    return snap.docs.length;
  }

  Future<List<AchievementModel>> checkLeaderboardAchievements(
      String userId, int currentRank) async {
    final newlyUnlocked = <AchievementModel>[];

    try {
      final achievementsSnap = await _db
          .collection('achievements')
          .where('type', isEqualTo: 'leaderboard')
          .get();

      final userAchvSnap = await _db
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .get();

      final userAchvMap = {for (var d in userAchvSnap.docs) d.id: d.data()};

      for (var doc in achievementsSnap.docs) {
        final a = AchievementModel.fromFirestore(doc);
        final userData = userAchvMap[a.id];
        final bool alreadyUnlocked = userData?['unlocked'] ?? false;

        if (!alreadyUnlocked) {
          if (currentRank <= a.requiredCount) {
            await _unlockAchievement(userId, a, currentRank);
            newlyUnlocked.add(a);
          }
        } else {
          await _db
              .collection('users')
              .doc(userId)
              .collection('achievements')
              .doc(a.id)
              .update({'progress': currentRank});
        }
      }
    } catch (e) {
      debugPrint('Error checking leaderboard achievements: $e');
    }

    return newlyUnlocked;
  }

  Future<void> _unlockAchievement(
      String userId, AchievementModel a, int progress) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('achievements')
        .doc(a.id)
        .set({
      'unlocked': true,
      'unlockedAt': FieldValue.serverTimestamp(),
      'progress': progress,
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> userAchievementsStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('achievements')
        .snapshots()
        .asyncMap((userSnap) async {
      final allAchievements = await _db.collection('achievements').get();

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