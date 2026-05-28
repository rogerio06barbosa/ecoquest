import 'package:flutter/material.dart';
import '../models/eco_task.dart';

class TaskTile extends StatelessWidget {
  final EcoTask task;
  final bool isSelected;
  final bool isClaimed;
  final VoidCallback onTap;
  final VoidCallback? onUploadProof;

  const TaskTile({
    super.key,
    required this.task,
    required this.isSelected,
    required this.isClaimed,
    required this.onTap,
    this.onUploadProof,
  });

  @override
  Widget build(BuildContext context) {
    final hasProof = task.proofUrl != null && task.proofUrl!.isNotEmpty;
    final needsProof = task.requiresVerification && !isClaimed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isClaimed
              ? Colors.grey.shade100
              : isSelected
                  ? Colors.green.shade50
                  : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: task.isClaimed
              ? const Icon(Icons.check_circle, color: Colors.green)
              : Icon(
                  isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                  color: isSelected ? Colors.green : Colors.grey,
                ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: isClaimed ? TextDecoration.lineThrough : null,
              color: isClaimed ? Colors.grey : Colors.black87,
            ),
          ),
          subtitle: needsProof
              ? Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasProof
                            ? Icons.check_circle
                            : Icons.camera_alt_outlined,
                        size: 11,
                        color: hasProof
                            ? Colors.green.shade600
                            : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        hasProof ? 'Proof uploaded' : 'Proof required',
                        style: TextStyle(
                          fontSize: 11,
                          color: hasProof
                              ? Colors.green.shade600
                              : Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (task.requiresVerification && !isClaimed)
                GestureDetector(
                  onTap: onUploadProof,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: hasProof
                            ? Colors.green.shade50
                            : Colors.orange.shade50,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: hasProof
                              ? Colors.green.shade300
                              : Colors.orange.shade300,
                        ),
                      ),
                      child: Icon(
                        hasProof ? Icons.camera_alt : Icons.camera_alt_outlined,
                        size: 16,
                        color: hasProof
                            ? Colors.green.shade600
                            : Colors.orange.shade700,
                      ),
                    ),
                  ),
                ),
              Text(
                '+${task.points} pts',
                style: TextStyle(
                  color: isClaimed ? Colors.grey : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
