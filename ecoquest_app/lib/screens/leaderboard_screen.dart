import 'package:flutter/material.dart';
import '../models/services/leaderboard_service.dart';
import '../models/services/achievement_service.dart';
import '../widgets/user_onboarding.dart'; 

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final LeaderboardService _service = LeaderboardService();
  LeaderboardType _currentType = LeaderboardType.global;
  bool _isLoading = true;
  List<LeaderboardEntry> _entries = [];
  int? _userGlobalRank;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);

    try {
      List<LeaderboardEntry> entries;

      if (_currentType == LeaderboardType.global) {
        entries = await _service.getGlobalLeaderboard(limit: 100);
        _userGlobalRank = await _service.getCurrentUserGlobalRank();

        if (_userGlobalRank != null && _service.currentUserId != null) {
          final newAchievements = await AchievementService()
              .checkLeaderboardAchievements(
                  _service.currentUserId!, _userGlobalRank!);

          if (mounted && newAchievements.isNotEmpty) {
            for (final achievement in newAchievements) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('🏆 Achievement unlocked: ${achievement.title}!'),
                  backgroundColor: const Color(0xFF58ED62),
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          }
        }
      } else {
        entries = await _service.getFriendsLeaderboard();
        _userGlobalRank = null;
      }

      if (mounted) {
        setState(() {
          _entries = entries;
          _isLoading = false;
        });
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          UserOnboarding().continueLeaderboardTutorial(context);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading leaderboard: $e')),
        );
      }
    }
  }

  void _switchType(LeaderboardType type) {
    if (type != _currentType) {
      setState(() => _currentType = type);
      _loadLeaderboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        centerTitle: true,
        backgroundColor: const Color(0xFF58ED62),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildTypeSelector(),
          if (_userGlobalRank != null && _currentType == LeaderboardType.global)
            _buildUserRankBanner(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? Center(
                        child: Text(
                          _currentType == LeaderboardType.friends
                              ? 'No friends yet. Add friends to compete!'
                              : 'No users found',
                          style:
                              const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadLeaderboard,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _entries.length,
                          itemBuilder: (context, index) {
                            return _buildLeaderboardTile(_entries[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      key: UserOnboarding().leaderboardSelectorKey,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTypeButton(
              'Global',
              LeaderboardType.global,
              Icons.public,
            ),
          ),
          Expanded(
            child: _buildTypeButton(
              'Friends',
              LeaderboardType.friends,
              Icons.people,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String label, LeaderboardType type, IconData icon) {
    final isSelected = _currentType == type;
    return GestureDetector(
      onTap: () => _switchType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF58ED62) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey.shade700,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserRankBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 24),
          const SizedBox(width: 8),
          Text(
            'Your Global Rank: #$_userGlobalRank',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTile(LeaderboardEntry entry) {
    final isTopThree = entry.rank <= 3;
    final medalColor = entry.rank == 1
        ? Colors.amber
        : entry.rank == 2
            ? Colors.grey.shade400
            : Colors.orange.shade300;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: entry.isCurrentUser ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: entry.isCurrentUser
              ? const Color(0xFF58ED62)
              : Colors.grey.shade300,
          width: entry.isCurrentUser ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: _buildRankBadge(entry.rank, isTopThree, medalColor),
        title: Row(
          children: [
            Expanded(
              child: Text(
                entry.fullName,
                style: TextStyle(
                  fontWeight:
                      entry.isCurrentUser ? FontWeight.bold : FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            if (entry.isCurrentUser)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF58ED62),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'YOU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        trailing: _buildPointsBadge(entry.points),
      ),
    );
  }

  Widget _buildRankBadge(int rank, bool isTopThree, Color medalColor) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isTopThree ? medalColor : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isTopThree
            ? const Icon(
                Icons.emoji_events,
                color: Colors.white,
                size: 28,
              )
            : Text(
                '#$rank',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
      ),
    );
  }

  Widget _buildPointsBadge(int points) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF58ED62),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$points',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
