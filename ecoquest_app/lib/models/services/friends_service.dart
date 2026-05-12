import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '/models/friend_model.dart';

enum AddFriendResult { success, alreadyFriend, notLoggedIn }

class FriendsService {
  final _db = FirebaseFirestore.instance;
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<List<FriendModel>> friendsStream() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('users')
        .doc(uid)
        .collection('friends')
        .snapshots()
        .asyncMap((snap) async {
      final friends = <FriendModel>[];
      for (final doc in snap.docs) {
        final userDoc = await _db.collection('users').doc(doc.id).get();
        if (userDoc.exists) {
          friends.add(FriendModel.fromFirestore(userDoc.data()!, userDoc.id));
        }
      }
      friends.sort((a, b) => a.fullName.compareTo(b.fullName));
      return friends;
    });
  }

  Future<List<FriendModel>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    final snap = await _db.collection('users').get();
    return snap.docs
        .where((d) => d.id != _uid)
        .map((d) => FriendModel.fromFirestore(d.data(), d.id))
        .where((u) =>
            u.fullName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q))
        .toList();
  }

  Future<AddFriendResult> addFriend(FriendModel friend) async {
    final uid = _uid;
    if (uid == null) return AddFriendResult.notLoggedIn;

    final ref =
        _db.collection('users').doc(uid).collection('friends').doc(friend.uid);

    if ((await ref.get()).exists) return AddFriendResult.alreadyFriend;

    await ref.set({'added_at': FieldValue.serverTimestamp()});
    return AddFriendResult.success;
  }

  Future<void> removeFriend(String friendUid) async {
    final uid = _uid;
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('friends')
        .doc(friendUid)
        .delete();
  }

  Future<Set<String>> getFriendUids() async {
    final uid = _uid;
    if (uid == null) return {};
    final snap =
        await _db.collection('users').doc(uid).collection('friends').get();
    return snap.docs.map((d) => d.id).toSet();
  }
}
