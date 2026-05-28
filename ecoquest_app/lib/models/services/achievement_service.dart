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

    // All independent reads fire in parallel
    final results = await Future.wait([
      _getEcoTasksCount(userId),
      _db.collection('users').doc(userId).get(),
      _getFriendsCount(userId),
      _db.collection('achievements').orderBy('requiredCount').get(),
      _db.collection('users').doc(userId).collection('achievements').get(),
    ]);

    final ecoCount = results[0] as int;
    final userSnap = results[1] as DocumentSnapshot;
    final friendsCount = results[2] as int;
    final achievementsSnap = results[3] as QuerySnapshot;
    final userAchSnap = results[4] as QuerySnapshot;

    final userData = userSnap.data() as Map<String, dynamic>?;
    final points = (userData?['points'] ?? 0) as int;
    final streak = (userData?['currentStreak'] ?? 0) as int;

    // Build map of existing user achievement docs to avoid per-doc reads in the loop
    final userAchMap = {
      for (final d in userAchSnap.docs) d.id: d.data() as Map<String, dynamic>,
    };

    // Collect all writes into a single batch instead of individual awaited writes
    final batch = _db.batch();

    for (final doc in achievementsSnap.docs) {
      final achievement = AchievementModel.fromFirestore(doc);

      final currentProgress = _getProgressForType(
        achievement.type,
        ecoCount: ecoCount,
        points: points,
        streak: streak,
        friendsCount: friendsCount,
      );

      final userAchData = userAchMap[achievement.id];
      final alreadyUnlocked = (userAchData?['unlocked'] ?? false) as bool;

      final userAchRef = _db
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .doc(achievement.id);

      if (!alreadyUnlocked && currentProgress >= achievement.requiredCount) {
        batch.set(userAchRef, {
          'unlocked': true,
          'unlockedAt': FieldValue.serverTimestamp(),
          'progress': currentProgress,
        }, SetOptions(merge: true));
        newlyUnlocked.add(achievement);
      } else if (_autoTrackedTypes.contains(achievement.type)) {
        batch.set(userAchRef, {
          'progress': currentProgress,
          'unlocked': alreadyUnlocked,
        }, SetOptions(merge: true));
      }
    }

    await batch.commit();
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