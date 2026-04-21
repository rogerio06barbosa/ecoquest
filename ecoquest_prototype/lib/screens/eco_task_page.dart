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
        backgroundColor: Color(0xFF58ED62),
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
                const Icon(Icons.eco, color: Color(0xFF58ED62)),
                const SizedBox(width: 8),
                Text(
                  'Total Points: $totalPoints',
                  key: const Key('total_points_text'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF58ED62),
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
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 60),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                key: const Key('claim_points_button'),
                onPressed: selectedTasks.isNotEmpty ? claimPoints : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF58ED62),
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
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 60),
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
}    