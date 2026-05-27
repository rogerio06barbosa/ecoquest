import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  Timer? _countdownTimer;
  String remainingTime = "";

  int dailyEarnedPoints = 0;
  static const int dailyGoalPoints = 100;

  int weeklyEarnedPoints = 0;
  static const int weeklyTotalPoints = 350;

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

    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime startOfWeek =
        startOfToday.subtract(Duration(days: now.weekday - 1));

    int thisWeekPoints = 0;
    int todayPoints = 0;

    final claimedIds = <String>{};
    for (var doc in claimedSnapshot.docs) {
      final data = doc.data();
      claimedIds.add(data['task_id'] as String);

      if (data.containsKey('claimed_at') && data['claimed_at'] != null) {
        final DateTime claimedAt = (data['claimed_at'] as Timestamp).toDate();
        if (!claimedAt.isBefore(startOfWeek)) {
          thisWeekPoints += 50;
        }
        if (!claimedAt.isBefore(startOfToday)) {
          todayPoints += 50;
        }
      }
    }

    if (mounted) {
      setState(() {
        weeklyEarnedPoints = thisWeekPoints;
        dailyEarnedPoints = todayPoints;
      });
    }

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

      final lastRefillDate = (userDoc.data()?['lastRefillDate'] as Timestamp?)?.toDate().toUtc();

      final now = DateTime.now().toUtc();
      final todayUtc = DateTime.utc(now.year, now.month, now.day);

      bool isNewDay = true;
      if (lastRefillDate != null) {
        final lastRefillUtc = DateTime.utc(lastRefillDate.year, lastRefillDate.month, lastRefillDate.day);
        isNewDay = todayUtc.difference(lastRefillUtc).inDays >= 1;
      }
      if (mounted) {
        setState(() {
          allTasks = loadedTasks;
          totalPoints = (userDoc.data()?['points'] ?? 0) as int;
          isLoading = false;
          if (isNewDay) {
            isRefillButtonLocked = false;
            remainingTime = "Ready to refill!";
          }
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

  Future<void> claimPoints() async {
    if (selectedTaskIds.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final tasksToClaim = allTasks
        .where((t) => selectedTaskIds.contains(t.id) && !t.isClaimed)
        .toList();

    if (tasksToClaim.isEmpty) return;
    final int earnedPoints = tasksToClaim.fold(0, (sum, t) => sum + t.points);

    try {
      final userRef = firestore.collection('users').doc(user.uid);
      int bonusEarned = 0;

      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        if (!userSnap.exists) return;

        final data = userSnap.data()!;
        final currentPoints = (data['points'] ?? 0) as int;
        final int currentStreak = data['currentStreak'] ?? 0;
        final List<String> history = List<String>.from(data['completedDates'] ?? []);

        final now = DateTime.now().toUtc();
        final todayStr = "${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}";
        final Timestamp? lastTaskTimestamp = data['lastTaskDate'];

        int newStreak = currentStreak;

        if (lastTaskTimestamp == null) {
          newStreak = 1;
        } else {
          final lastDate = lastTaskTimestamp.toDate().toUtc();
          final lastTaskDateOnly = DateTime.utc(lastDate.year, lastDate.month, lastDate.day);
          final todayDateOnly = DateTime.utc(now.year, now.month, now.day);
          final int dayDifference = todayDateOnly.difference(lastTaskDateOnly).inDays;

          if (dayDifference == 1) {
            newStreak += 1;
          } else if (dayDifference > 1) {
            newStreak = 1;
          }
        }

        if (newStreak > 0 && newStreak % 10 == 0 && !history.contains(todayStr)) {
          bonusEarned = 50;
        }

        if (!history.contains(todayStr)) {
          history.add(todayStr);
        }

        transaction.update(userRef, {
          'points': currentPoints + earnedPoints + bonusEarned,
          'currentStreak': newStreak,
          'lastTaskDate': FieldValue.serverTimestamp(),
          'completedDates': history,
        });
      });

      final batch = firestore.batch();
      for (final task in tasksToClaim) {
        final claimId = '${user.uid}_${task.id}';
        final claimRef = firestore.collection('claimed_points').doc(claimId);
        batch.set(claimRef, {
          'user_id': user.uid,
          'task_id': task.id,
          'claimed_at': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      final newAchievements = await AchievementService().checkAfterClaim(user.uid);

      if (mounted) {
        setState(() {
          totalPoints += (earnedPoints + bonusEarned);
          dailyEarnedPoints += earnedPoints;
          lastMessage = bonusEarned > 0
              ? 'Epic! +$earnedPoints points & a +50 Streak Bonus! 🔥'
              : 'Well done! +$earnedPoints eco-points earned 🌱';
          showMessage = true;
          for (final task in tasksToClaim) { task.isClaimed = true; }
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
          _buildDailyProgressBar(),
          _buildWeeklyProgressBar(),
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
                            onTap: () => toggleTaskSelection(task),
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

  Widget _buildDailyProgressBar() {
    final double percent = (dailyEarnedPoints / dailyGoalPoints).clamp(0.0, 1.0);
    final int percentInt = (percent * 100).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      color: Colors.green.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's progress",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "$dailyEarnedPoints / $dailyGoalPoints pts ($percentInt%)",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: Colors.green.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(
                percentInt == 100
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFF58ED62),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyProgressBar() {
    final double percent = (weeklyEarnedPoints / weeklyTotalPoints).clamp(0.0, 1.0);
    final int percentInt = (percent * 100).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      color: Colors.green.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "This week's progress",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "$weeklyEarnedPoints / $weeklyTotalPoints pts ($percentInt%)",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: Colors.green.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(
                percentInt == 100
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFF58ED62),
              ),
            ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: selectedTaskIds.isNotEmpty ? claimPoints : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF58ED62),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
          ),
          child: const Text('CLAIM POINTS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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