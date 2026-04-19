import 'package:flutter/material.dart';
import '../models/eco_task.dart';
import '../widgets/task_tile.dart';

class EcoTaskPage extends StatefulWidget {
  final bool isOnline;

  const EcoTaskPage({super.key, this.isOnline = true});

  @override
  State<EcoTaskPage> createState() => EcoTaskPageState();
}

class EcoTaskPageState extends State<EcoTaskPage> {
  int totalPoints = 0;
  String? lastMessage;
  bool showMessage = false;

  final List<EcoTask> tasks = [
    EcoTask(id: 'task_reusable_cup', title: 'Use a reusable cup', points: 20),
    EcoTask(id: 'task_walk_to_work', title: 'Walk to work', points: 50),
  ];

  final Set<EcoTask> selectedTasks = {};

  void toggleTaskSelection(EcoTask task) {
    if (!task.isCompleted) {
      setState(() {
        if (selectedTasks.contains(task)) {
          selectedTasks.remove(task); // Se já estava selecionada, desmarca
        } else {
          selectedTasks.add(task);    // Se não estava, marca
        }
      });
    }
  }

  Future<void> claimPoints() async {
    if (selectedTasks.isEmpty) return;

    if (!widget.isOnline) {
      setState(() {
        lastMessage =
            'Offline mode: Tasks saved. Points will sync when connection is restored';
        showMessage = true;
      });

      await Future.delayed(const Duration(milliseconds: 100));
      return;
    }

    setState(() {
      int earnedPoints = 0;

      for (var task in selectedTasks) {
        task.isCompleted = true;
        earnedPoints += task.points;
      }

      totalPoints += earnedPoints; 
      lastMessage = 'Well done! +$earnedPoints eco-points earned 🌱';
      showMessage = true;
      selectedTasks.clear(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Goals"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            key: const Key('points_display'),
            padding: const EdgeInsets.all(16),
            color: Colors.green.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.eco, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Total Points: $totalPoints',
                  key: const Key('total_points_text'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  isSelected: selectedTasks.contains(task),
                  onTap: () => toggleTaskSelection(task),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                key: const Key('claim_points_button'),
                onPressed: selectedTasks.isNotEmpty ? claimPoints : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: const Text(
                  'CLAIM POINTS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),

          if (showMessage && lastMessage != null)
            Container(
              key: const Key('status_message'),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: widget.isOnline
                  ? Colors.green.shade100
                  : Colors.orange.shade100,
              child: Text(
                lastMessage!,
                key: const Key('status_message_text'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: widget.isOnline
                      ? Colors.green.shade800
                      : Colors.orange.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(EcoTask task, bool isSelected) {
    return GestureDetector(
      onTap: () => toggleTaskSelection(task),
      child: Container(
        key: Key('task_${task.id}'),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: task.isCompleted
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
          leading: task.isCompleted
              ? const Icon(Icons.check_circle, color: Colors.green, key: Key('completed_icon'))
              : Icon(
                  isSelected
                      ? Icons.check_box   
                      : Icons.check_box_outline_blank,
                  color: isSelected ? Colors.green : Colors.grey,
                ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? Colors.grey : Colors.black87,
            ),
          ),
          trailing: Text(
            '+${task.points} pts',
            style: TextStyle(
              color: task.isCompleted ? Colors.grey : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
