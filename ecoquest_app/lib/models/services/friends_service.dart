import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '/models/friend_model.dart';
import '/models/friend_request_model.dart';

enum AddFriendResult {
  success,
  alreadyFriend,
  notLoggedIn,
  requestAlreadySent,
  requestAlreadyReceived,
}

class FriendsService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FriendsService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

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

  Future<void> removeFriend(String friendUid) async {
    final uid = _uid;
    if (uid == null) return;
    final batch = _db.batch();
    batch.delete(
        _db.collection('users').doc(uid).collection('friends').doc(friendUid));
    batch.delete(
        _db.collection('users').doc(friendUid).collection('friends').doc(uid));
    await batch.commit();
  }

  Future<Set<String>> getFriendUids() async {
    final uid = _uid;
    if (uid == null) return {};
    final snap =
        await _db.collection('users').doc(uid).collection('friends').get();
    return snap.docs.map((d) => d.id).toSet();
  }

  Future<AddFriendResult> sendFriendRequest(FriendModel friend) async {
    final uid = _uid;
    if (uid == null) return AddFriendResult.notLoggedIn;

    final friendRef =
        _db.collection('users').doc(uid).collection('friends').doc(friend.uid);
    if ((await friendRef.get()).exists) return AddFriendResult.alreadyFriend;

    final existingOutgoing = await _db
        .collection('friend_requests')
        .where('from_uid', isEqualTo: uid)
        .where('to_uid', isEqualTo: friend.uid)
        .where('status', isEqualTo: 'pending')
        .get();
    if (existingOutgoing.docs.isNotEmpty) {
      return AddFriendResult.requestAlreadySent;
    }

    final existingIncoming = await _db
        .collection('friend_requests')
        .where('from_uid', isEqualTo: friend.uid)
        .where('to_uid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .get();
    if (existingIncoming.docs.isNotEmpty) {
      await acceptFriendRequest(existingIncoming.docs.first.id, friend.uid);
      return AddFriendResult.success;
    }

    final myDoc = await _db.collection('users').doc(uid).get();
    final myData = myDoc.data() ?? {};

    await _db.collection('friend_requests').add({
      'from_uid': uid,
      'from_first_name': myData['first_name'] ?? '',
      'from_last_name': myData['last_name'] ?? '',
      'from_email': myData['email'] ?? '',
      'to_uid': friend.uid,
      'status': 'pending',
      'created_at': FieldValue.serverTimestamp(),
    });

    return AddFriendResult.success;
  }

  Stream<List<FriendRequestModel>> incomingRequestsStream() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('friend_requests')
        .where('to_uid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => FriendRequestModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  Future<void> acceptFriendRequest(String requestId, String fromUid) async {
    final uid = _uid;
    if (uid == null) return;

    final batch = _db.batch();

    batch.update(_db.collection('friend_requests').doc(requestId),
        {'status': 'accepted'});

    batch.set(
        _db.collection('users').doc(uid).collection('friends').doc(fromUid),
        {'added_at': FieldValue.serverTimestamp()});

    batch.set(
        _db.collection('users').doc(fromUid).collection('friends').doc(uid),
        {'added_at': FieldValue.serverTimestamp()});

    await batch.commit();
  }

  Future<void> declineFriendRequest(String requestId) async {
    await _db
        .collection('friend_requests')
        .doc(requestId)
        .update({'status': 'declined'});
  }
}
