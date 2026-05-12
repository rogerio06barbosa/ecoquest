import 'package:flutter/material.dart';
import '../models/friend_model.dart';
import '../models/friend_request_model.dart';
import '../models/services/friends_service.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _service = FriendsService();
  final _searchController = TextEditingController();

  Set<String> _friendUids = {};

  static const _green = Color(0xFF58ED62);

  @override
  void initState() {
    super.initState();
    _service.getFriendUids().then((uids) {
      if (mounted) setState(() => _friendUids = uids);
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
                              color: Colors.grey.shade500)),
                      const SizedBox(height: 8),
                      Text('Tap "Add Friend" to get started!',
                          style: TextStyle(color: Colors.grey.shade400)),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pendingCount > 0)
                    InkWell(
                      onTap: () => _openIncomingRequestsSheet(pendingRequests),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        color: Colors.green.shade50,
                        child: Row(
                          children: [
                            const Icon(Icons.mail, color: _green, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'You have $pendingCount pending friend ${pendingCount == 1 ? 'request' : 'requests'}',
                              style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.w500),
                            ),
                            const Spacer(),
                            Text('View',
                                style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      'Your Friends (${friends.length})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      itemCount: friends.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (_, i) {
                        final f = friends[i];
                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _green,
                              child: Text(
                                f.firstName.isNotEmpty
                                    ? f.firstName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(f.fullName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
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
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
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
  final Future<void> Function(FriendModel) onSendRequest;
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
  static const _green = Color(0xFF58ED62);

  List<FriendModel> _results = [];
  bool _isSearching = false;
  bool _searched = false;
  final _localController = TextEditingController();
  final Set<String> _requestedUids = {};
  late Set<String> _localFriendUids;

  @override
  void initState() {
    super.initState();
    _localFriendUids = Set.from(widget.friendUids);
  }

  @override
  void dispose() {
    _localController.dispose();
    super.dispose();
  }

  Future<void> _doSearch() async {
    final q = _localController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _isSearching = true;
      _searched = true;
    });
    final results = await widget.service.searchUsers(q);
    if (mounted) {
      setState(() {
        _results = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _doSend(FriendModel friend) async {
    await widget.onSendRequest(friend);
    if (mounted) setState(() => _requestedUids.add(friend.uid));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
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
          const Text('Add a Friend',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            key: const Key('friends_search_field'),
            controller: _localController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _doSearch(),
            decoration: InputDecoration(
              hintText: 'Search by name or email…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _localController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _localController.clear();
                        setState(() {
                          _results = [];
                          _searched = false;
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('friends_search_button'),
              onPressed: _doSearch,
              icon: const Icon(Icons.person_search),
              label: const Text('Search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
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
              child:
                  Text('No users found.', style: TextStyle(color: Colors.grey)),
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
                    leading: CircleAvatar(
                      backgroundColor: _green,
                      child: Text(
                        user.firstName.isNotEmpty
                            ? user.firstName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(user.fullName),
                    subtitle:
                        Text(user.email, style: const TextStyle(fontSize: 12)),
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
    );
  }
}

class _IncomingRequestsSheet extends StatefulWidget {
  final List<FriendRequestModel> requests;
  final FriendsService service;
  final void Function(String fromUid) onAccepted;
  final void Function(String msg, {bool isError, Color? color}) onSnack;

  const _IncomingRequestsSheet({
    required this.requests,
    required this.service,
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
                    leading: CircleAvatar(
                      backgroundColor: _green,
                      child: Text(
                        req.fromFirstName.isNotEmpty
                            ? req.fromFirstName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(req.fromFullName,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(req.fromEmail,
                        style: const TextStyle(fontSize: 12)),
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
