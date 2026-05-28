import 'package:flutter/material.dart';
import '../models/achievement_model.dart';

class AchievementCard extends StatefulWidget {
  final AchievementModel achievement;
  final bool isUnlocked;
  final int currentProgress;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isUnlocked,
    required this.currentProgress,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard> {
  final ExpansibleController _controller = ExpansibleController();

  @override
  Widget build(BuildContext context) {
    final color = widget.isUnlocked ? const Color(0xFF58ED62) : Colors.grey;
    final progress = widget.achievement.type == AchievementType.leaderboard
        ? (widget.isUnlocked ? 1.0 : 0.0)
        : (widget.currentProgress / widget.achievement.requiredCount)
            .clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: widget.isUnlocked ? Colors.green.shade50 : Colors.grey.shade100,
      child: ExpansionTile(
        controller: _controller,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(
          widget.isUnlocked ? Icons.lock_open : Icons.lock,
          color: color,
          size: 28,
        ),
        title: Text(
          widget.achievement.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: widget.isUnlocked
                ? Colors.green.shade800
                : Colors.grey.shade700,
          ),
        ),
        subtitle: Text(
          widget.achievement.description,
          style: TextStyle(
            fontSize: 12,
            color: widget.isUnlocked
                ? Colors.green.shade600
                : Colors.grey.shade500,
          ),
        ),
        trailing: widget.isUnlocked
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF58ED62)),
                  SizedBox(width: 8),
                  Icon(Icons.expand_more, color: Colors.grey),
                ],
              )
            : null,
        children: [
          GestureDetector(
            onTap: () => _controller.collapse(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: widget.achievement.isBinary
                  ? _buildBinaryProgress(widget.isUnlocked)
                  : widget.achievement.type == AchievementType.leaderboard
                      ? _buildLeaderboardProgress(color)
                      : _buildCountProgress(progress, color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountProgress(double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${widget.currentProgress} / ${widget.achievement.requiredCount} ${widget.achievement.progressLabel}',
          style: TextStyle(
            fontSize: 12,
            color: widget.isUnlocked
                ? Colors.green.shade700
                : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildBinaryProgress(bool isUnlocked) {
    return Row(
      children: [
        Icon(
          isUnlocked ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isUnlocked ? const Color(0xFF58ED62) : Colors.grey,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          isUnlocked ? 'Completed!' : 'Not completed yet',
          style: TextStyle(
            fontSize: 12,
            color: isUnlocked ? Colors.green.shade700 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardProgress(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: widget.isUnlocked ? 1.0 : 0.0,
            minHeight: 10,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 6),
        widget.isUnlocked
            ? Text(
                'You reached rank #${widget.currentProgress}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Text(
                'Reach rank #${widget.achievement.requiredCount} or better to unlock',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
      ],
    );
  }
}
