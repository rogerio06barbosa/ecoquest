import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/eco_task.dart';
import '../widgets/task_tile.dart';
import '../models/services/achievement_service.dart';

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
  bool isLoading = true;

  final Set<String> selectedTaskIds = {};
  List<EcoTask> allTasks = [];

  void toggleTaskSelection(EcoTask task) {
    if (!task.isClaimed) {
      setState(() {
        if (selectedTaskIds.contains(task.id)) {
          selectedTaskIds.remove(task.id);
        } else {
          selectedTaskIds.add(task.id);
        }
      });
    }
  }

  Future<List<EcoTask>> loadTasks() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final firestore = FirebaseFirestore.instance;

    final claimedSnapshot = await firestore
        .collection('claimed_points')
        .where('user_id', isEqualTo: user.uid)
        .get();

    final claimedIds =
        claimedSnapshot.docs.map((doc) => doc['task_id'] as String).toSet();

    final tasksSnapshot = await firestore.collection('eco_tasks').get();

    final tasks = tasksSnapshot.docs.map((doc) {
      final task = EcoTask.fromFirestore(doc.id, doc.data());
      task.isClaimed = claimedIds.contains(task.id);
      return task;
    }).toList();

    return tasks;
  }

  Future<void> claimPoints() async {
    if (selectedTaskIds.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    int earnedPoints = 0;

    try {
      final tasks = allTasks;
      final batch = firestore.batch();

      for (final task in tasks) {
        if (!selectedTaskIds.contains(task.id)) continue;

        final claimId = '${user.uid}_${task.id}';
        final claimRef = firestore.collection('claimed_points').doc(claimId);

        final existingClaim = await claimRef.get();
        if (existingClaim.exists) continue;

        batch.set(claimRef, {
          'user_id': user.uid,
          'task_id': task.id,
          'claimed_at': FieldValue.serverTimestamp(),
        });

        earnedPoints += task.points;
      }

      if (earnedPoints == 0) {
        setState(() {
          lastMessage = 'All selected tasks were already claimed';
          showMessage = true;
          selectedTaskIds.clear();
        });
        return;
      }

      final userRef = firestore.collection('users').doc(user.uid);

      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        final currentPoints = (userSnap.data()?['points'] ?? 0) as int;

        transaction.update(userRef, {
          'points': currentPoints + earnedPoints,
        });
      });

      await batch.commit();

      final claimedSnap = await firestore
          .collection('claimed_points')
          .where('user_id', isEqualTo: user.uid)
          .get();

      final totalClaimed = claimedSnap.docs.length;
      final newAchievements =
          await AchievementService().checkAndUnlock(user.uid, totalClaimed);

      setState(() {
        totalPoints += earnedPoints;
        lastMessage = 'Well done! +$earnedPoints eco-points earned 🌱';
        showMessage = true;

        for (final task in allTasks) {
          if (selectedTaskIds.contains(task.id)) {
            task.isClaimed = true;
          }
        }

        selectedTaskIds.clear();
      });

      if (mounted) {
        for (final a in newAchievements) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🏆 Achievement unlocked: ${a.title}!'),
              backgroundColor: const Color(0xFF58ED62),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }

    } catch (e) {
      setState(() {
        lastMessage = 'Error claiming tasks';
        showMessage = true;
      });
    }
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      final userDoc = await firestore.collection('users').doc(user.uid).get();
      final loadedTasks = await loadTasks();

      setState(() {
        allTasks = loadedTasks;
        totalPoints = (userDoc.data()?['points'] ?? 0) as int;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        lastMessage = 'Error loading data';
        showMessage = true;
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Goals"),
        centerTitle: true,
        backgroundColor: const Color(0xFF58ED62),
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
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : allTasks.isEmpty
                    ? const Center(child: Text('No tasks available'))
                    : ListView.builder(
                        itemCount: allTasks.length,
                        itemBuilder: (context, index) {
                          final task = allTasks[index];

                          return TaskTile(
                            task: task,
                            isSelected: selectedTaskIds.contains(task.id),
                            isClaimed: task.isClaimed,
                            onTap: () => toggleTaskSelection(task),
                          );
                        },
                      ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 60),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                key: const Key('claim_points_button'),
                onPressed: selectedTaskIds.isNotEmpty ? claimPoints : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF58ED62),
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
