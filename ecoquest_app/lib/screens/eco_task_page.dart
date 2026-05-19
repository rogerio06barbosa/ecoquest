import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:workmanager/workmanager.dart';
import '../models/eco_task.dart';
import '../widgets/task_tile.dart';
import '../models/services/achievement_service.dart';
import '../models/services/ai_service.dart';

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
  bool isRefillButtonLocked = true; 
  int tasksLimit = 10;
  Timer? _countdownTimer;
  String remainingTime = "";
  bool isUndo = false;

  final Set<String> selectedTaskIds = {};
  List<EcoTask> allTasks = [];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void startTimer(DateTime lastRefill) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final nextAllowed = lastRefill.add(const Duration(hours: 24));
      final difference = nextAllowed.difference(now);

      if (difference.isNegative) {
        timer.cancel();
        if (mounted) {
          setState(() {
            remainingTime = "";
            int activeTasksCount = allTasks.where((t) => !t.isClaimed).length;
            isRefillButtonLocked = activeTasksCount >= 10;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            isRefillButtonLocked = true; 
            remainingTime = 
                "${difference.inHours.toString().padLeft(2, '0')}h"
                "${(difference.inMinutes % 60).toString().padLeft(2, '0')}m";
          });
        }
      }
    });
  }

  Future<void> undoTaskCompletion() async {
    if (selectedTaskIds.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    int removedPoints = 0;

    try {
      final batch = firestore.batch();

      for (final task in allTasks) {
        if (!selectedTaskIds.contains(task.id)) continue;

        final claimId = '${user.uid}_${task.id}';
        final claimRef = firestore.collection('claimed_points').doc(claimId);

        batch.delete(claimRef);
        removedPoints += task.points;
      }

      final userRef = firestore.collection('users').doc(user.uid);
      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        final currentPoints = (userSnap.data()?['points'] ?? 0) as int;
        transaction.update(userRef, {'points': currentPoints - removedPoints});
      });

      await batch.commit();

      if (mounted) {
        setState(() {
          totalPoints -= removedPoints;
          lastMessage = 'Tasks unclaimed. -$removedPoints points removed.';
          showMessage = true;

          for (final task in allTasks) {
            if (selectedTaskIds.contains(task.id)) {
              task.isClaimed = false;
            }
          }
          selectedTaskIds.clear();
        });
        await checkRefillStatus();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          lastMessage = 'Error to undo task completion';
          showMessage = true;
        });
      }
    }
  }

  Future<void> checkRefillStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final firestore = FirebaseFirestore.instance;

    int activeTasksCount = allTasks.where((t) => !t.isClaimed).length;

    final statusDoc = await firestore.collection('metadata').doc('tasks_status').get();

    if (statusDoc.exists) {
      final data = statusDoc.data();
      if (data != null && data['last_refill'] != null) {
        final lastUpdate = (data['last_refill'] as Timestamp).toDate();
        final difference = DateTime.now().difference(lastUpdate);

        if (difference.inHours < 24) {
          startTimer(lastUpdate); 
          return;
        }
      }
    }

    if (mounted) {
      setState(() {
        remainingTime = "";
        isRefillButtonLocked = activeTasksCount >= 10;
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _refillTasksIfNeeded(int currentCount, {int target = 3, bool isManualRefill = false}) async {
    if (currentCount >= 10) return;

    final firestore = FirebaseFirestore.instance;
    final metadataRef = firestore.collection('metadata').doc('tasks_status');

    try {
      int spaceToTarget = target - currentCount;
      int spaceToMax = 10 - currentCount;
      
      int toAdd = spaceToTarget > spaceToMax ? spaceToMax : spaceToTarget;

      if (toAdd <= 0) return;

      final poolSnap = await firestore.collection('tasks_pool').limit(toAdd).get();
      final batch = firestore.batch();

      if (poolSnap.docs.isNotEmpty) {
        for (var doc in poolSnap.docs) {
          final data = doc.data();
          final newDocRef = firestore.collection('eco_tasks').doc();
          batch.set(newDocRef, {
            'title': data['title'],
            'description': data['description'],
            'points': 50,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        String response = await aiService.generateTasks(count: toAdd);
        List<dynamic> aiTasks = jsonDecode(response);
        for (var taskData in aiTasks) {
          final docRef = firestore.collection('eco_tasks').doc();
          batch.set(docRef, {
            'title': taskData['title'],
            'description': taskData['description'],
            'points': 50,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      if (isManualRefill) { 
        batch.set(metadataRef, {
          'last_refill': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      await batch.commit();

      debugPrint("Refill of $toAdd tasks completed.");
    } catch (e) {
      debugPrint("Error refilling tasks: $e");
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

    final claimedIds = claimedSnapshot.docs.map((doc) => doc['task_id'] as String).toSet();

    final tasksSnapshot = await firestore
        .collection('eco_tasks')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();

    return tasksSnapshot.docs.map((doc) {
      final task = EcoTask.fromFirestore(doc.id, doc.data());
      task.isClaimed = claimedIds.contains(task.id);
      return task;
    }).toList();
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      
      List<EcoTask> loadedTasks = await loadTasks();

      if (loadedTasks.isEmpty) {
        await _refillTasksIfNeeded(0, target: 3);
        loadedTasks = await loadTasks();
      }

      final userDoc = await firestore.collection('users').doc(user.uid).get();
      
      if (mounted) {
        setState(() {
          allTasks = loadedTasks;
          totalPoints = (userDoc.data()?['points'] ?? 0) as int;
          isLoading = false;
        });
      }

      await checkRefillStatus();
    } catch (e) {
      if (mounted) {
        setState(() {
          lastMessage = 'Error loading data';
          showMessage = true;
          isLoading = false;
        });
      }
    }
  }

  bool get _isUndoMode {
    if (selectedTaskIds.isEmpty) return false;
    final firstSelectedId = selectedTaskIds.first;
    final task = allTasks.firstWhere((t) => t.id == firstSelectedId, orElse: () => allTasks.first);
    return task.isClaimed;
  }

  void toggleTaskSelection(EcoTask task) {
    setState(() {
      bool targetsClaimed = task.isClaimed;
      
      bool hasMixed = allTasks.any((t) => selectedTaskIds.contains(t.id) && t.isClaimed != targetsClaimed);
      if (hasMixed) {
        selectedTaskIds.clear();
      }

      if (selectedTaskIds.contains(task.id)) {
        selectedTaskIds.remove(task.id);
      } else {
        selectedTaskIds.add(task.id);
      }
    });
  }

  Future<void> claimPoints() async {
    if (selectedTaskIds.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    int earnedPoints = 0;

    try {
      final batch = firestore.batch();

      for (final task in allTasks) {
        if (!selectedTaskIds.contains(task.id)) continue;

        final claimId = '${user.uid}_${task.id}';
        final claimRef = firestore.collection('claimed_points').doc(claimId);

        batch.set(claimRef, {
          'user_id': user.uid,
          'task_id': task.id,
          'claimed_at': FieldValue.serverTimestamp(),
        });

        earnedPoints += task.points;
      }

      final userRef = firestore.collection('users').doc(user.uid);
      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        final currentPoints = (userSnap.data()?['points'] ?? 0) as int;
        transaction.update(userRef, {'points': currentPoints + earnedPoints});
      });

      await batch.commit();

      final newAchievements = await AchievementService().checkAfterClaim(user.uid);

      if (mounted) {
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

        if (newAchievements.isNotEmpty) {
          for (final a in newAchievements) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('🏆 Achievement unlocked: ${a.title}!'),
                backgroundColor: const Color(0xFF58ED62),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          lastMessage = 'Error claiming tasks';
          showMessage = true;
        });
      }
    }

    await checkRefillStatus();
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
          _buildPointsHeader(),
          _buildRefillButton(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : allTasks.isEmpty
                    ? const Center(child: Text('No tasks available'))
                    : ListView.builder(
                        itemCount: allTasks.length > 3 ? 3 : allTasks.length,
                        itemBuilder: (context, index) {
                          final task = allTasks[index];
                          return TaskTile(
                            task: task,
                            isSelected: selectedTaskIds.contains(task.id),
                            isClaimed: task.isClaimed,
                            onTap: () => toggleTaskSelection(task)
                          );
                        },
                      ),
          ),
          _buildClaimButton(),
          if (showMessage && lastMessage != null) _buildStatusMessage(),
        ],
      ),
    );
  }

  Widget _buildPointsHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.green.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.eco, color: Color(0xFF58ED62)),
          const SizedBox(width: 8),
          Text(
            'Total Points: $totalPoints',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF58ED62)),
          ),
        ],
      ),
    );
  }

  Widget _buildRefillButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isRefillButtonLocked
                ? null
                : () async {
                    int currentActiveCount = allTasks.where((t) => !t.isClaimed).length;

                    if (currentActiveCount < 10) {
                      setState(() => isLoading = true);

                      try {
                        final firestore = FirebaseFirestore.instance;

                        int newLimit = (currentActiveCount + 3).clamp(0, 10);
                        await _refillTasksIfNeeded(currentActiveCount, target: newLimit, isManualRefill: true);

                        final now = DateTime.now();
                        await firestore.collection('metadata').doc('tasks_status').set({
                          'last_refill': Timestamp.fromDate(now),
                        }, SetOptions(merge: true));

                        await loadUserData(); 
                        startTimer(now); 
                        
                        if (mounted) {
                          setState(() {
                            isRefillButtonLocked = true;
                            isLoading = false;
                          });
                        }
                      } catch (e) {
                        debugPrint("Error: $e");
                        if (mounted) setState(() => isLoading = false);
                      }
                    }
                  },
              icon: Icon(isRefillButtonLocked && remainingTime.isNotEmpty 
                  ? Icons.timer_outlined 
                  : Icons.add,
                  size: 25),
              label: Text(
                isRefillButtonLocked
                    ? (remainingTime.isNotEmpty
                        ? "NEXT REFILL IN: $remainingTime"
                        : "LIMIT REACHED (10/10)") 
                    : "GET MORE TASKS",
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF58ED62),
                side: BorderSide(
                  color: isRefillButtonLocked ? Colors.grey : const Color(0xFF58ED62),
                ),
                disabledForegroundColor: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimButton() {
    final isUndo = _isUndoMode;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: selectedTaskIds.isNotEmpty 
            ? (isUndo ? undoTaskCompletion : claimPoints)
            : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isUndo ? Colors.orange.shade600 : const Color(0xFF58ED62),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
          ),
          child: Text(
            isUndo ? 'UNDO TASK' : 'CLAIM POINTS', 
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: widget.isOnline ? Colors.green.shade100 : Colors.orange.shade100,
      child: Text(
        lastMessage!,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: widget.isOnline ? Colors.green.shade800 : Colors.orange.shade800,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
