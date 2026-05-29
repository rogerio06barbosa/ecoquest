import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../screens/user_profile_screen.dart';
import '../widgets/profile_avatar.dart';
import '../models/user_model.dart';
import '../models/services/quiz_service.dart';
//import '../models/services/ai_service.dart';
import '../models/services/notification_service.dart';
import '../models/services/achievement_service.dart';
import '../widgets/quiz_invite_card.dart';
import '../widgets/points_badge.dart';
import '../models/streak_utils.dart';

class DashboardScreen extends StatefulWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  DashboardScreen({super.key, FirebaseAuth? auth, FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User? get currentUser => widget.auth.currentUser;

  final QuizService _quizService = QuizService();

  @override
  void initState() {
    super.initState();
    _checkAchievements();
    _checkAndResetStreak();
    NotificationService().checkStreakAndNotify();
  }

  Future<void> _checkAndResetStreak() async {
    final user = currentUser;
    if (user == null) return;

    final userRef = widget.firestore.collection('users').doc(user.uid);
    final snap = await userRef.get();
    if (!snap.exists) return;

    final data = snap.data()!;
    final int currentStreak = data['currentStreak'] ?? 0;
    if (currentStreak == 0) return;

    final lastTimestamp = data['lastTaskDate'] as Timestamp?;
    final lastDate = lastTimestamp?.toDate().toUtc();

    if (shouldResetStreak(lastTaskDate: lastDate, now: DateTime.now().toUtc())) {
      await userRef.update({'currentStreak': 0});
    }
  }

  Future<void> _checkAchievements() async {
    final newAchievements = await AchievementService().checkOnStartup();
    if (!mounted) return;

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

  Future<void> _logout(BuildContext context) async {
    await widget.auth.signOut();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('No user connected.')));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: widget.firestore
          .collection('users')
          .doc(currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final userData = snapshot.hasData && snapshot.data!.exists
            ? UserModel.fromFirestore(
                snapshot.data!.data() as Map<String, dynamic>,
                snapshot.data!.id,
              )
            : null;

        final bool hasSavedProgress =
            userData?.quizCache != null && userData!.quizCache!.isNotEmpty;

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(65.0),
            child: AppBar(
              title: const Text('EcoQuest Dashboard'),
              centerTitle: true,
              backgroundColor: Colors.white,
              scrolledUnderElevation: 0,
              leadingWidth: 80,
              leading: Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Center(
                  child: ProfileAvatar(
                    imageUrl: userData?.profileImageUrl ?? '',
                    radius: 30,
                    showEditIcon: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserProfileScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),
              actions: [
                IconButton(
                  key: const Key('dashboard_logout'),
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
          ),
          body: Builder(builder: (context) {
            if (snapshot.hasError) {
              return const Center(child: Text('Error loading data.'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (userData == null) {
              return Center(
                  child: Text('Hi, ${currentUser!.displayName ?? "User"}'));
            }
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${userData.firstName}!',
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        if (userData.currentStreak > 0)
                          _buildStreakBadge(userData.currentStreak),
                        if (userData.currentStreak > 0)
                          const SizedBox(width: 10),
                        PointsBadge(points: userData.points),
                      ],
                    ),
                    const SizedBox(height: 25),
                    _buildHistoryCalendar(userData.completedDates),
                    const SizedBox(height: 25),
                    FutureBuilder<List<dynamic>>(
                      future: Future.wait([
                        _quizService.isQuizLocked(),
                        _quizService.getTimeRemaining(),
                      ]),
                      builder: (context, serviceSnapshot) {
                        final isLocked = serviceSnapshot.data?[0] ?? false;
                        final timeRemaining = serviceSnapshot.data?[1] ?? "";

                        return QuizInviteCard(
                          isLocked: isLocked,
                          timeRemaining: timeRemaining,
                          hasProgress: hasSavedProgress,
                        );
                      },
                    ),
                    const SizedBox(height: 25),
                    _buildDashButton(
                      context,
                      label: 'Daily Eco-Tasks',
                      icon: Icons.assignment_turned_in,
                      route: '/ecotask',
                      color: Colors.green.shade600,
                    ),
                    _buildDashButton(
                      context,
                      label: 'My Achievements',
                      icon: Icons.emoji_events,
                      route: '/achievements',
                      color: Colors.orange.shade600,
                    ),
                    _buildDashButton(
                      context,
                      label: 'Leaderboard',
                      icon: Icons.leaderboard,
                      route: '/leaderboard',
                      color: Colors.blue.shade600,
                    ),
                    _buildDashButton(
                      context,
                      label: 'Friends',
                      icon: Icons.people,
                      route: '/friends',
                      color: Colors.deepPurple.shade600,
                    ),
                    const SizedBox(height: 40),
                    /*
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: _isGenerating
                          ? null // Bloqueia o botão enquanto gera
                          : () async {
                              setState(() {
                                _isGenerating = true; // Ativa o estado de carregamento
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Generating Quiz Questions! Grab a coffee... ☕')),
                              );

                              try {
                                final ai = AIService();
                                
                                // Removida a linha das tasks. Gera apenas 40 questões para ir sobre seguro.
                                debugPrint("--- STARTING QUESTIONS GENERATION ---");
                                await ai.populateQuestionsPool(40);
                                
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('✅ Quiz Pool populated successfully!')),
                                  );
                                }
                              } catch (e) {
                                debugPrint("Generation error caught: $e");
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _isGenerating = false; // Desbloqueia o botão no fim
                                  });
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isGenerating ? Colors.grey : Colors.blue.shade700, 
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_isGenerating ? 'GENERATING QUESTIONS... PLEASE WAIT' : 'GERAR APENAS QUESTÕES (QUIZ)'),
                    ),
                  )
                  */
                    /*
                  const Divider(height: 50),

                  const Text('Admin Tools', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => NotificationService().showIncentiveNotification(),
                        icon: const Icon(Icons.notifications),
                        label: const Text('Notify'),
                      ),

                      SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: () async {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Filling pool with 10 questions...'))
                          );
                          await aiService.refreshGlobalQuestionPool(10);
                        },
                        icon: const Icon(Icons.data_object, color: Colors.orange),
                        label: Text('Fill Pool', style: TextStyle(color: Colors.amber.shade900)),
                      ),

                      SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/aiDashboard'),
                        icon: const Icon(Icons.psychology, color: Colors.blue),
                        label: Text('AI Dashboard', style: TextStyle(color: Colors.blue.shade900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  */
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildStreakBadge(int streakCount) {
    if (streakCount <= 0) return const SizedBox.shrink();

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_fire_department,
                size: 20, color: Colors.orange),
            const SizedBox(width: 5),
            Text('$streakCount',
                style: TextStyle(
                    color: Colors.orange.shade900,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCalendar(List<String> completedDates) {
    final now = DateTime.now();
    final days = List.generate(7, (index) {
      return now.subtract(Duration(days: 6 - index));
    });

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Weekly Activity",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((date) {
              final dateStr =
                  "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
              final isCompleted = completedDates.contains(dateStr);
              final isToday = date.day == now.day && date.month == now.month;

              return Column(
                children: [
                  Text(
                    ["M", "T", "W", "T", "F", "S", "S"][date.weekday - 1],
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF58ED62)
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                      border: isToday
                          ? Border.all(color: Colors.orange, width: 2)
                          : null,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.close,
                      size: 18,
                      color: isCompleted ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDashButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required String route,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: () => Navigator.pushNamed(context, route),
          icon: Icon(icon),
          label: Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
