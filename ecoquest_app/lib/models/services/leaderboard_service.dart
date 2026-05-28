import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum LeaderboardType { global, friends }

class LeaderboardEntry {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final int points;
  final int rank;
  final bool isCurrentUser;

  LeaderboardEntry({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.points,
    required this.rank,
    required this.isCurrentUser,
  });

  String get fullName => '$firstName $lastName';

  factory LeaderboardEntry.fromFirestore(
    Map<String, dynamic> data,
    String id,
    int rank,
    String currentUserId,
  ) {
    return LeaderboardEntry(
      uid: id,
      firstName: data['first_name'] ?? '',
      lastName: data['last_name'] ?? '',
      email: data['email'] ?? '',
      points: (data['points'] ?? 0) as int,
      rank: rank,
      isCurrentUser: id == currentUserId,
    );
  }
}

class LeaderboardService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  LeaderboardService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  Future<List<LeaderboardEntry>> getGlobalLeaderboard({int limit = 50}) async {
    final currentUid = currentUserId;
    if (currentUid == null) return [];

    try {
      final snapshot = await _db
          .collection('users')
          .orderBy('points', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .asMap()
          .entries
          .map((entry) => LeaderboardEntry.fromFirestore(
                entry.value.data(),
                entry.value.id,
                entry.key + 1,
                currentUid,
              ))
          .toList();
    } catch (e) {
      debugPrint('Error fetching global leaderboard: $e');
      return [];
    }
  }

  Future<List<LeaderboardEntry>> getFriendsLeaderboard() async {
    final currentUid = currentUserId;
    if (currentUid == null) return [];

    try {
      final friendsSnapshot = await _db
          .collection('users')
          .doc(currentUid)
          .collection('friends')
          .get();

      final friendUids = friendsSnapshot.docs.map((doc) => doc.id).toList();
      friendUids.add(currentUid);

      if (friendUids.isEmpty) return [];

      final List<LeaderboardEntry> entries = [];

      for (int i = 0; i < friendUids.length; i += 10) {
        final batch = friendUids.skip(i).take(10).toList();
        final usersSnapshot = await _db
            .collection('users')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        entries.addAll(
          usersSnapshot.docs.map((doc) => LeaderboardEntry.fromFirestore(
                doc.data(),
                doc.id,
                0,
                currentUid,
              )),
        );
      }

      entries.sort((a, b) => b.points.compareTo(a.points));
      for (int i = 0; i < entries.length; i++) {
        entries[i] = LeaderboardEntry(
          uid: entries[i].uid,
          firstName: entries[i].firstName,
          lastName: entries[i].lastName,
          email: entries[i].email,
          points: entries[i].points,
          rank: i + 1,
          isCurrentUser: entries[i].isCurrentUser,
        );
      }

      return entries;
    } catch (e) {
      debugPrint('Error fetching friends leaderboard: $e');
      return [];
    }
  }

  Future<int?> getCurrentUserGlobalRank() async {
    final currentUid = currentUserId;
    if (currentUid == null) return null;

    try {
      final userDoc = await _db.collection('users').doc(currentUid).get();
      final userPoints = (userDoc.data()?['points'] ?? 0) as int;

      final higherRankedCount = await _db
          .collection('users')
          .where('points', isGreaterThan: userPoints)
          .count()
          .get();

      return higherRankedCount.count! + 1;
    } catch (e) {
      debugPrint('Error getting user rank: $e');
      return null;
    }
  }

  Stream<List<LeaderboardEntry>> globalLeaderboardStream({int limit = 50}) {
    final currentUid = currentUserId;
    if (currentUid == null) return const Stream.empty();

    return _db
        .collection('users')
        .orderBy('points', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .asMap()
            .entries
            .map((entry) => LeaderboardEntry.fromFirestore(
                  entry.value.data(),
                  entry.value.id,
                  entry.key + 1,
                  currentUid,
                ))
            .toList());
  }
}
