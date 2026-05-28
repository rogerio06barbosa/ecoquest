import 'package:flutter/material.dart';
import 'quiz_dialog.dart';

class QuizInviteCard extends StatelessWidget {
  final bool isLocked;
  final String timeRemaining;
  final bool hasProgress;

  const QuizInviteCard({
    super.key,
    required this.isLocked,
    required this.timeRemaining,
    required this.hasProgress,
  });

  void showQuiz(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const QuizDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isLocked ? Colors.grey.shade100 : Colors.green.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
            color: isLocked ? Colors.grey.shade300 : Colors.green.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              isLocked ? Icons.lock_clock : Icons.lightbulb,
              color: isLocked ? Colors.grey : Colors.orange,
              size: 40,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLocked ? 'Quiz Locked' : 'Available Quiz',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    isLocked
                        ? 'Back in $timeRemaining'
                        : (hasProgress
                            ? 'Continue your progress!'
                            : 'Earn extra points now.'),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: isLocked ? null : () => showQuiz(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLocked ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
              ),
              child: Text(
                  isLocked ? 'Locked' : (hasProgress ? 'Continue' : 'Play')),
            ),
          ],
        ),
      ),
    );
  }
}
