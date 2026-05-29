import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/friend_model.dart';
import '../models/friend_request_model.dart';
import '../models/services/friends_service.dart';
import '../widgets/profile_avatar.dart';
import '../models/services/achievement_service.dart';
import '../widgets/user_onboarding.dart'; 

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _service = FriendsService();
  final _searchController = TextEditingController();
  final _achievementService = AchievementService();

  Set<String> _friendUids = {};

  static const _green = Color(0xFF58ED62);

  @override
  void initState() {
    super.initState();
    _service.getFriendUids().then((uids) {
      if (mounted) setState(() => _friendUids = uids);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserOnboarding().continueFriendsTutorial(context);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest(FriendModel friend) async {
    final result = await _service.sendFriendRequest(friend);
    if (!mounted) return;
    switch (result) {
      case AddFriendResult.success:
        _snack('Friend request sent to ${friend.fullName} 📨',
            color: Colors.green.shade600);
        break;
      case AddFriendResult.alreadyFriend:
        _snack('${friend.fullName} is already your friend.');
        break;
      case AddFriendResult.requestAlreadySent:
        _snack('You already sent a request to ${friend.fullName}.');
        break;
      case AddFriendResult.requestAlreadyReceived:
        _snack(
            '${friend.fullName} already sent you a request — check your inbox!');
        break;
      case AddFriendResult.notLoggedIn:
        _snack('You must be logged in.', isError: true);
        break;
    }
  }

  Future<void> _remove(FriendModel friend) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Friend'),
        content: Text('Remove ${friend.fullName} from your friends?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await _service.removeFriend(friend.uid);
      if (mounted) {
        setState(() => _friendUids.remove(friend.uid));
        _snack('${friend.fullName} removed.');
      }
    }
  }

  void _snack(String msg, {bool isError = false, Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          color ?? (isError ? Colors.redAccent : Colors.grey.shade700),
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _openAddFriendSheet() {
    setState(() {
      _searchController.clear();
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddFriendSheet(
        friendUids: _friendUids,
        onSendRequest: _sendRequest,
        service: _service,
      ),
    ).then((_) {
      _searchController.clear();
      if (mounted) setState(() {});
    });
  }

  void _openIncomingRequestsSheet(List<FriendRequestModel> requests) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _IncomingRequestsSheet(
        requests: requests,
        service: _service,
        achievementService: _achievementService,
        onAccepted: (fromUid) {
          if (mounted) setState(() => _friendUids.add(fromUid));
        },
        onSnack: _snack,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FriendRequestModel>>(
      stream: _service.incomingRequestsStream(),
      builder: (context, requestSnapshot) {
        final pendingRequests = requestSnapshot.data ?? [];
        final pendingCount = pendingRequests.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Friends'),
            backgroundColor: _green,
            foregroundColor: Colors.white,
            centerTitle: true,
            actions: [
              Stack(
                key: UserOnboarding().friendsRequestsKey, 
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.mail_outline),
                    tooltip: 'Friend Requests',
                    onPressed: pendingRequests.isNotEmpty
                        ? () => _openIncomingRequestsSheet(pendingRequests)
                        : () => _snack('No pending friend requests.'),
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints:
                            const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Text(
                          '$pendingCount',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: UserOnboarding().friendsAddButtonKey, 
            onPressed: _openAddFriendSheet,
            backgroundColor: _green,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add),
            label: const Text('Add Friend'),
          ),
          body: StreamBuilder<List<FriendModel>>(
            stream: _service.friendsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final friends = snapshot.data ?? [];

              if (friends.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline,
                          size: 72, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No friends yet',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Text('Add friends to get started!',
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey.shade500)),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: friends.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final f = friends[i];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    leading: ProfileAvatar(
                      imageUrl: f.profileImageUrl,
                      radius: 24,
                    ),
                    title: Text(f.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Row(
                      children: [
                        const Icon(Icons.eco, size: 13, color: _green),
                        const SizedBox(width: 4),
                        Text('${f.points} eco-points',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.person_remove_outlined,
                          color: Colors.red),
                      tooltip: 'Remove',
                      onPressed: () => _remove(f),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _AddFriendSheet extends StatefulWidget {
  final Set<String> friendUids;
  final Future<void> Function(FriendModel friend) onSendRequest;
  final FriendsService service;

  const _AddFriendSheet({
    required this.friendUids,
    required this.onSendRequest,
    required this.service,
  });

  @override
  State<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends State<_AddFriendSheet> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  bool _searched = false;
  final List<FriendModel> _results = [];
  final Set<String> _requestedUids = {};
  late Set<String> _localFriendUids;

  static const _green = Color(0xFF58ED62);

  @override
  void initState() {
    super.initState();
    _localFriendUids = Set.from(widget.friendUids);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      if (mounted) setState(() => _searched = false);
      return;
    }

    if (mounted) setState(() => _isSearching = true);

    try {
      final results = await widget.service.searchUsers(q);
      if (mounted) {
        setState(() {
          _results.clear();
          _results.addAll(results);
          _isSearching = false;
          _searched = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _doSend(FriendModel user) async {
    if (mounted) setState(() => _requestedUids.add(user.uid));
    await widget.onSendRequest(user);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text('Add Friend',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Search by name',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_isSearching)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator()))
            else if (_searched && _results.isEmpty)
              const Center(
                  child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No users found.',
                    style: TextStyle(color: Colors.grey)),
              ))
            else if (_results.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _results.length,
                  itemBuilder: (_, i) {
                    final user = _results[i];
                    final isFriend = _localFriendUids.contains(user.uid);
                    final isRequested = _requestedUids.contains(user.uid);

                    return ListTile(
                      leading: ProfileAvatar(
                        imageUrl: user.profileImageUrl,
                        radius: 22,
                      ),
                      title: Text(user.fullName),
                      subtitle: Row(
                        children: [
                          const Icon(Icons.eco, size: 13, color: _green),
                          const SizedBox(width: 4),
                          Text('${user.points} eco-points',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      trailing: isFriend
                          ? Chip(
                              label: const Text('Friend',
                                  style: TextStyle(fontSize: 11)),
                              backgroundColor: Colors.green.shade50,
                              padding: EdgeInsets.zero,
                            )
                          : isRequested
                              ? Chip(
                                  label: const Text('Requested',
                                      style: TextStyle(fontSize: 11)),
                                  backgroundColor: Colors.orange.shade50,
                                  avatar: const Icon(Icons.schedule,
                                      size: 14, color: Colors.orange),
                                  padding: EdgeInsets.zero,
                                )
                              : ElevatedButton(
                                  key: Key('send_request_${user.uid}'),
                                  onPressed: () => _doSend(user),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    minimumSize: const Size(0, 32),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6)),
                                  ),
                                  child: const Text('Add',
                                      style: TextStyle(fontSize: 12)),
                                ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IncomingRequestsSheet extends StatefulWidget {
  final List<FriendRequestModel> requests;
  final FriendsService service;
  final AchievementService achievementService;
  final void Function(String fromUid) onAccepted;
  final void Function(String msg, {bool isError, Color? color}) onSnack;

  const _IncomingRequestsSheet({
    required this.requests,
    required this.service,
    required this.achievementService,
    required this.onAccepted,
    required this.onSnack,
  });

  @override
  State<_IncomingRequestsSheet> createState() => _IncomingRequestsSheetState();
}

class _IncomingRequestsSheetState extends State<_IncomingRequestsSheet> {
  static const _green = Color(0xFF58ED62);
  final Set<String> _actedIds = {};

  Future<void> _accept(FriendRequestModel req) async {
    await widget.service.acceptFriendRequest(req.id, req.fromUid);

    await Future.delayed(const Duration(milliseconds: 500));

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final newAchievements =
          await widget.achievementService.checkAfterClaim(userId);
      if (newAchievements.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 Achievement unlocked: ${newAchievements.first.title}!',
            ),
            backgroundColor: const Color(0xFF58ED62),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
    if (mounted) setState(() => _actedIds.add(req.id));
    widget.onAccepted(req.fromUid);
    widget.onSnack('${req.fromFullName} is now your friend! 🎉',
        color: Colors.green.shade600);
  }

  Future<void> _decline(FriendRequestModel req) async {
    await widget.service.declineFriendRequest(req.id);
    if (mounted) setState(() => _actedIds.add(req.id));
    widget.onSnack('Request from ${req.fromFullName} declined.');
  }

  @override
  Widget build(BuildContext context) {
    final active =
        widget.requests.where((r) => !_actedIds.contains(r.id)).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text('Friend Requests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (active.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child: Text('All caught up! No pending requests.',
                      style: TextStyle(color: Colors.grey))),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: active.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final req = active[i];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: ProfileAvatar(
                      imageUrl: req.fromProfileImageUrl,
                      radius: 22,
                    ),
                    title: Text(req.fromFullName,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          tooltip: 'Decline',
                          onPressed: () => _decline(req),
                        ),
                        ElevatedButton(
                          key: Key('accept_request_${req.id}'),
                          onPressed: () => _accept(req),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6)),
                          ),
                          child: const Text('Accept',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
