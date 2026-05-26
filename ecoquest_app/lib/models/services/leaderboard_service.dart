import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../friend_model.dart';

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
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Get global leaderboard (top N users)
  Future<List<LeaderboardEntry>> getGlobalLeaderboard({int limit = 50}) async {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return [];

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
        entry.key + 1, // rank starts at 1
        currentUserId,
      ))
          .toList();
    } catch (e) {
      print('Error fetching global leaderboard: $e');
      return [];
    }
  }

  // Get friends-only leaderboard
  Future<List<LeaderboardEntry>> getFriendsLeaderboard() async {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return [];

    try {
      // Get friend UIDs
      final friendsSnapshot = await _db
          .collection('users')
          .doc(currentUserId)
          .collection('friends')
          .get();

      final friendUids = friendsSnapshot.docs.map((doc) => doc.id).toList();

      // Include current user
      friendUids.add(currentUserId);

      if (friendUids.isEmpty) return [];

      // Fetch all friends' data
      final List<LeaderboardEntry> entries = [];

      // Firestore 'in' query supports max 10 items, so batch if needed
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
            0, // Will assign rank after sorting
            currentUserId,
          )),
        );
      }

      // Sort by points and assign ranks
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
      print('Error fetching friends leaderboard: $e');
      return [];
    }
  }

  // Get current user's rank in global leaderboard
  Future<int?> getCurrentUserGlobalRank() async {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return null;

    try {
      final userDoc = await _db.collection('users').doc(currentUserId).get();
      final userPoints = (userDoc.data()?['points'] ?? 0) as int;

      final higherRankedCount = await _db
          .collection('users')
          .where('points', isGreaterThan: userPoints)
          .count()
          .get();

      return higherRankedCount.count! + 1;
    } catch (e) {
      print('Error getting user rank: $e');
      return null;
    }
  }

  // Stream for real-time updates (global)
  Stream<List<LeaderboardEntry>> globalLeaderboardStream({int limit = 50}) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return const Stream.empty();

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
      currentUserId,
    ))
        .toList());
  }
}