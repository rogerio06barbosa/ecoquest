import 'package:flutter/material.dart';
import '../models/friend_model.dart';
import '../models/services/friends_service.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _service = FriendsService();
  final _searchController = TextEditingController();

  List<FriendModel> _results = [];
  Set<String> _friendUids = {};
  bool _isSearching = false;
  bool _searched = false;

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

  Future<void> _search() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _isSearching = true;
      _searched = true;
    });
    final results = await _service.searchUsers(q);
    if (mounted) {
      setState(() {
        _results = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _add(FriendModel friend) async {
    final result = await _service.addFriend(friend);
    if (!mounted) return;
    switch (result) {
      case AddFriendResult.success:
        setState(() => _friendUids.add(friend.uid));
        _snack('${friend.fullName} added! 🎉', color: Colors.green.shade600);
        break;
      case AddFriendResult.alreadyFriend:
        _snack('${friend.fullName} is already your friend.');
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
      _results = [];
      _searched = false;
      _searchController.clear();
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddFriendSheet(
        controller: _searchController,
        results: _results,
        friendUids: _friendUids,
        isSearching: _isSearching,
        searched: _searched,
        onSearch: () async {
          await _search();
          if (mounted) setState(() {});
        },
        onAdd: _add,
      ),
    ).then((_) {
      _searchController.clear();
      if (mounted) {
        setState(() {
          _results = [];
          _searched = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        centerTitle: true,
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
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
  }
}

class _AddFriendSheet extends StatefulWidget {
  final TextEditingController controller;
  final List<FriendModel> results;
  final Set<String> friendUids;
  final bool isSearching;
  final bool searched;
  final VoidCallback onSearch;
  final Future<void> Function(FriendModel) onAdd;

  const _AddFriendSheet({
    required this.controller,
    required this.results,
    required this.friendUids,
    required this.isSearching,
    required this.searched,
    required this.onSearch,
    required this.onAdd,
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
  Set<String> _localFriendUids = {};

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
    final service = FriendsService();
    final results = await service.searchUsers(q);
    if (mounted) {
      setState(() {
        _results = results;
        _isSearching = false;
      });
    }
  }

  Future<void> _doAdd(FriendModel friend) async {
    await widget.onAdd(friend);
    if (mounted) setState(() => _localFriendUids.add(friend.uid));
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
                        : ElevatedButton(
                            key: Key('add_friend_${user.uid}'),
                            onPressed: () => _doAdd(user),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _green,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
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
