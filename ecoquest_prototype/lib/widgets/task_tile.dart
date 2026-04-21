import 'package:flutter/material.dart';
import '../models/eco_task.dart';

class TaskTile extends StatelessWidget {
  final EcoTask task;
  final bool isSelected;
  final bool isClaimed;
  final VoidCallback onTap; 

  const TaskTile({
    super.key,
    required this.task,
    required this.isSelected,
    required this.isClaimed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
          trailing: Text(
            '+${task.points} pts',
            style: TextStyle(
              color: isClaimed ? Colors.grey : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}