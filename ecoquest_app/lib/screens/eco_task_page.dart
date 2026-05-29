import 'dart:convert';
import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/eco_task.dart';
import '../widgets/task_tile.dart';
import '../models/services/achievement_service.dart';
import '../models/services/ai_service.dart';
import '../widgets/daily_goal_dialog.dart';
import '../widgets/weekly_goal_dialog.dart';
import '../widgets/task_proof_sheet.dart';
import '../models/services/notification_service.dart';
import '../models/streak_utils.dart';
import '../widgets/user_onboarding.dart';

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
  bool isClaiming = false;
  bool isRefillButtonLocked = true;
  Timer? _countdownTimer;
  String remainingTime = "";
  bool isUndo = false;

  int dailyEarnedPoints = 0;
  int dailyGoalPoints = 100;

  int weeklyEarnedPoints = 0;
  int weeklyGoalPoints = 350;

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
            remainingTime = "${difference.inHours.toString().padLeft(2, '0')}h"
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

    final userDoc = await firestore.collection('users').doc(user.uid).get();

    if (userDoc.exists) {
      final data = userDoc.data();
      if (data != null && data['lastRefillDate'] != null) {
        final lastUpdate = (data['lastRefillDate'] as Timestamp).toDate();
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

  Future<void> _refillTasksIfNeeded(int currentCount,
      {int target = 10, bool isManualRefill = false}) async {
    if (currentCount >= 10) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final userDocRef = firestore.collection('users').doc(user.uid);

    try {
      int spaceToTarget = target - currentCount;
      int spaceToMax = 10 - currentCount;
      int toAdd = spaceToTarget > spaceToMax ? spaceToMax : spaceToTarget;

      if (toAdd <= 0) return;

      final double randomTarget = Random().nextDouble();

      var poolSnap = await firestore
          .collection('tasks_pool')
          .where('randomToken', isGreaterThanOrEqualTo: randomTarget)
          .limit(toAdd)
          .get();

      List<DocumentSnapshot> selectedDocs = poolSnap.docs;

      if (selectedDocs.length < toAdd) {
        final int needed = toAdd - selectedDocs.length;
        final fallbackSnap = await firestore
            .collection('tasks_pool')
            .where('randomToken', isLessThan: randomTarget)
            .limit(needed)
            .get();
        selectedDocs.addAll(fallbackSnap.docs);
      }

      final batch = firestore.batch();
      final List<DocumentReference> newTaskRefs = [];

      if (selectedDocs.isNotEmpty) {
        for (var doc in selectedDocs) {
          final data = doc.data() as Map<String, dynamic>;
          final newDocRef = firestore
              .collection('users')
              .doc(user.uid)
              .collection('eco_tasks')
              .doc();
          batch.set(newDocRef, {
            'title': data['title'],
            'description': data['description'],
            'points': 50,
            'createdAt': FieldValue.serverTimestamp(),
            'requiresVerification': data['requiresVerification'] ?? false,
          });
          newTaskRefs.add(newDocRef);
        }
      } else {
        final aiService = AIService();
        String response = await aiService.generateTasks(count: toAdd);
        List<dynamic> aiTasks = jsonDecode(response);
        for (var taskData in aiTasks) {
          final newDocRef = firestore
              .collection('users')
              .doc(user.uid)
              .collection('eco_tasks')
              .doc();
          batch.set(newDocRef, {
            'title': taskData['title'],
            'description': taskData['description'],
            'points': 50,
            'createdAt': FieldValue.serverTimestamp(),
            'requiresVerification': false,
          });
          newTaskRefs.add(newDocRef);
        }
      }

      if (newTaskRefs.length >= 2) {
        final indices = List<int>.generate(newTaskRefs.length, (i) => i)
          ..shuffle();
        for (final idx in indices.take(2)) {
          batch.update(newTaskRefs[idx], {'requiresVerification': true});
        }
      } else if (newTaskRefs.length == 1) {
        batch.update(newTaskRefs.first, {'requiresVerification': true});
      }

      if (isManualRefill) {
        batch.set(
            userDocRef,
            {
              'lastRefillDate': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true));
      }

      await batch.commit();
      debugPrint("Refill $toAdd tasks finished.");
    } catch (e) {
      debugPrint("Error refilling the tasks: $e");
    }
  }

  Future<List<EcoTask>> loadTasks() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final firestore = FirebaseFirestore.instance;
    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime startOfWeek =
        startOfToday.subtract(Duration(days: now.weekday - 1));

    final claimedSnapshot = await firestore
        .collection('claimed_points')
        .where('user_id', isEqualTo: user.uid)
        .where('claimed_at',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
        .get();

    int thisWeekPoints = 0;
    int todayPoints = 0;

    for (var doc in claimedSnapshot.docs) {
      final data = doc.data();
      if (data['claimed_at'] != null) {
        final DateTime claimedAt = (data['claimed_at'] as Timestamp).toDate();
        final int taskPoints = (data['points'] ?? 25) as int;

        thisWeekPoints += taskPoints;
        if (!claimedAt.isBefore(startOfToday)) {
          todayPoints += taskPoints;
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
        .collection('users')
        .doc(user.uid)
        .collection('eco_tasks')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();

    return tasksSnapshot.docs.map((doc) {
      final data = doc.data();
      final task = EcoTask.fromFirestore(doc.id, data);
      task.isClaimed = data['isClaimed'] == true;
      return task;
    }).toList();
  }

  void toggleTaskSelection(EcoTask task) {
    setState(() {
      if (selectedTaskIds.contains(task.id)) {
        selectedTaskIds.remove(task.id);
      } else {
        if (selectedTaskIds.isNotEmpty) {
          final firstSelected =
              allTasks.firstWhere((t) => t.id == selectedTaskIds.first);
          if (firstSelected.isClaimed != task.isClaimed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Please select only claimed OR unclaimed tasks at a time.'),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
        }
        selectedTaskIds.add(task.id);
      }
    });
  }

  Future<void> claimPoints() async {
    if (selectedTaskIds.isEmpty || isClaiming) return;
    setState(() => isClaiming = true);

    if (!widget.isOnline) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.cloud_off, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Offline mode: Task saved. Points will sync when connection is restored.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
      setState(() => isClaiming = false);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => isClaiming = false);
      return;
    }

    final firestore = FirebaseFirestore.instance;
    final tasksToClaim = allTasks
        .where((t) => selectedTaskIds.contains(t.id) && !t.isClaimed)
        .toList();

    if (tasksToClaim.isEmpty) {
      setState(() => isClaiming = false);
      return;
    }

    final missingProof = tasksToClaim
        .where((t) =>
            t.requiresVerification &&
            (t.proofUrl == null || t.proofUrl!.isEmpty))
        .toList();

    if (missingProof.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missingProof.length == 1
                  ? '⚠️ "${missingProof.first.title}" requires proof. Tap the camera icon to upload.'
                  : '⚠️ ${missingProof.length} tasks require proof before claiming.',
            ),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
        setState(() => isClaiming = false);
      }
      return;
    }

    final int earnedPoints = tasksToClaim.fold(0, (acc, t) => acc + t.points);

    try {
      final userRef = firestore.collection('users').doc(user.uid);
      int bonusEarned = 0;

      await firestore.runTransaction((transaction) async {
        final userSnap = await transaction.get(userRef);
        if (!userSnap.exists) return;

        final data = userSnap.data()!;
        final currentPoints = (data['points'] ?? 0) as int;
        final int currentStreak = data['currentStreak'] ?? 0;
        final List<String> history =
            List<String>.from(data['completedDates'] ?? []);

        final now = DateTime.now().toUtc();
        final todayStr =
            "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
        final Timestamp? lastTaskTimestamp = data['lastTaskDate'];

        final int newStreak = calculateNewStreak(
          currentStreak: currentStreak,
          lastTaskDate: lastTaskTimestamp?.toDate().toUtc(),
          now: now,
        );

        bonusEarned = calculateStreakBonus(
          newStreak: newStreak,
          completedDates: history,
          todayStr: todayStr,
        );

        if (!history.contains(todayStr)) {
          history.add(todayStr);
        }

        transaction.update(userRef, {
          'points': currentPoints + earnedPoints + bonusEarned,
          'currentStreak': newStreak,
          'lastTaskDate': FieldValue.serverTimestamp(),
          'completedDates': history,
        });

        for (final task in tasksToClaim) {
          final taskRef = firestore
              .collection('users')
              .doc(user.uid)
              .collection('eco_tasks')
              .doc(task.id);
          transaction.update(taskRef, {'isClaimed': true});

          final claimId = '${user.uid}_${task.id}';
          final claimRef = firestore.collection('claimed_points').doc(claimId);
          transaction.set(claimRef, {
            'user_id': user.uid,
            'task_id': task.id,
            'points': task.points,
            'claimed_at': FieldValue.serverTimestamp(),
            if (task.proofUrl != null) 'proof_url': task.proofUrl,
          });
        }
      });

      final newAchievements =
          await AchievementService().checkAfterClaim(user.uid);

      if (mounted) {
        final bool wasDailyGoalDone = dailyEarnedPoints >= dailyGoalPoints;
        final bool wasWeeklyGoalDone = weeklyEarnedPoints >= weeklyGoalPoints;

        setState(() {
          totalPoints += (earnedPoints + bonusEarned);
          dailyEarnedPoints += earnedPoints;
          weeklyEarnedPoints += earnedPoints;
          lastMessage = bonusEarned > 0
              ? 'Epic! +$earnedPoints points & a +25 Streak Bonus! 🎉'
              : 'Well done! +$earnedPoints eco-points earned 🌍';
          showMessage = true;
          for (final task in tasksToClaim) {
            task.isClaimed = true;
          }
          selectedTaskIds.clear();
          isClaiming = false;
        });

        final notifService = NotificationService();
        if (!wasDailyGoalDone && dailyEarnedPoints >= dailyGoalPoints) {
          unawaited(notifService.showDailyGoalReachedNotification());
        }
        if (!wasWeeklyGoalDone && weeklyEarnedPoints >= weeklyGoalPoints) {
          unawaited(notifService.showWeeklyGoalReachedNotification());
        }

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
          isClaiming = false;
        });
      }
    }

    unawaited(checkRefillStatus());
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
        await _refillTasksIfNeeded(0, target: 10);
        loadedTasks = await loadTasks();
      }

      final userDoc = await firestore.collection('users').doc(user.uid).get();

      if (mounted) {
        setState(() {
          allTasks = loadedTasks;
          totalPoints = (userDoc.data()?['points'] ?? 0) as int;
          dailyGoalPoints = (userDoc.data()?['dailyGoal'] ?? 100) as int;
          weeklyGoalPoints = (userDoc.data()?['weeklyGoal'] ?? 350) as int;
          isLoading = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && allTasks.isNotEmpty) {
            UserOnboarding().continueEcoTasksTutorial(context);
          }
        });
      }

      unawaited(checkRefillStatus());
    } catch (e) {
      debugPrint("❌ ERRO REAL NO FIREBASE: $e");

      if (mounted) {
        setState(() {
          lastMessage = 'Error loading data';
          showMessage = true;
          isLoading = false;
        });
      }
    }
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

        final taskRef = firestore
            .collection('users')
            .doc(user.uid)
            .collection('eco_tasks')
            .doc(task.id);
        batch.update(taskRef, {'isClaimed': false});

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
          dailyEarnedPoints -= removedPoints;
          weeklyEarnedPoints -= removedPoints;

          lastMessage = 'Tasks unclaimed. -$removedPoints points removed.';
          showMessage = true;

          for (final task in allTasks) {
            if (selectedTaskIds.contains(task.id)) {
              task.isClaimed = false;
            }
          }
          selectedTaskIds.clear();
        });
        unawaited(checkRefillStatus());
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
                        itemCount: allTasks.length,
                        itemBuilder: (context, index) {
                          final task = allTasks[index];
                          return Container(
                            key: index == 0
                                ? UserOnboarding().firstTaskKey
                                : null,
                            child: TaskTile(
                              task: task,
                              isSelected: selectedTaskIds.contains(task.id),
                              isClaimed: task.isClaimed,
                              onTap: () => toggleTaskSelection(task),
                              onUploadProof:
                                  task.requiresVerification && !task.isClaimed
                                      ? () {
                                          final user =
                                              FirebaseAuth.instance.currentUser;
                                          if (user == null) return;
                                          showTaskProofSheet(
                                            context,
                                            userId: user.uid,
                                            taskId: task.id,
                                            taskTitle: task.title,
                                            taskDescription: task.description,
                                            existingProofUrl: task.proofUrl,
                                            onProofUploaded: (url) {
                                              if (mounted) {
                                                setState(() {
                                                  task.proofUrl = url;
                                                  selectedTaskIds
                                                    ..clear()
                                                    ..add(task.id);
                                                });
                                                claimPoints();
                                              }
                                            },
                                          );
                                        }
                                      : null,
                            ),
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
                color: Color(0xFF58ED62)),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyProgressBar() {
    final double percent =
        (dailyEarnedPoints / dailyGoalPoints).clamp(0.0, 1.0);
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
              GestureDetector(
                onTap: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;
                  await showDailyGoalDialog(
                    context,
                    userId: user.uid,
                    currentGoal: dailyGoalPoints,
                  );
                  if (!mounted) return;
                  final doc = await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .get();
                  if (mounted) {
                    setState(() {
                      dailyGoalPoints =
                          (doc.data()?['dailyGoal'] ?? 100) as int;
                    });
                  }
                },
                child: Row(
                  children: [
                    Text(
                      "Today's progress",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit_outlined,
                        size: 13, color: Colors.green.shade500),
                  ],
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
    final double percent =
        (weeklyEarnedPoints / weeklyGoalPoints).clamp(0.0, 1.0);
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
              GestureDetector(
                onTap: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;
                  await showWeeklyGoalDialog(
                    context,
                    userId: user.uid,
                    currentGoal: weeklyGoalPoints,
                  );
                  if (!mounted) return;
                  final doc = await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .get();
                  if (mounted) {
                    setState(() {
                      weeklyGoalPoints =
                          (doc.data()?['weeklyGoal'] ?? 350) as int;
                    });
                  }
                },
                child: Row(
                  children: [
                    Text(
                      "This week's progress",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit_outlined,
                        size: 13, color: Colors.green.shade500),
                  ],
                ),
              ),
              Text(
                "$weeklyEarnedPoints / $weeklyGoalPoints pts ($percentInt%)",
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
                      int currentActiveCount =
                          allTasks.where((t) => !t.isClaimed).length;

                      if (currentActiveCount < 10) {
                        setState(() => isLoading = true);

                        try {
                          int newLimit = (currentActiveCount + 5).clamp(0, 10);
                          await _refillTasksIfNeeded(currentActiveCount,
                              target: newLimit, isManualRefill: true);

                          final now = DateTime.now();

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
              icon: Icon(
                  isRefillButtonLocked && remainingTime.isNotEmpty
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
                  color: isRefillButtonLocked
                      ? Colors.grey
                      : const Color(0xFF58ED62),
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
    bool isUndoMode = false;
    if (selectedTaskIds.isNotEmpty) {
      final firstSelected =
          allTasks.firstWhere((t) => t.id == selectedTaskIds.first);
      isUndoMode = firstSelected.isClaimed;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          key: const Key('claim_points_button'),
          onPressed: selectedTaskIds.isEmpty || isClaiming
              ? null
              : (isUndoMode ? undoTaskCompletion : claimPoints),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isUndoMode ? Colors.orange.shade400 : const Color(0xFF58ED62),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
          ),
          child: Text(
            isUndoMode ? 'UNDO POINTS' : 'CLAIM POINTS',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
          color:
              widget.isOnline ? Colors.green.shade800 : Colors.orange.shade800,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
