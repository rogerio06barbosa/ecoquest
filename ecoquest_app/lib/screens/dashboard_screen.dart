import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../widgets/quiz_invite_card.dart';
//import '../models/services/notification_service.dart';
//import '../models/services/ai_service.dart';

class DashboardScreen extends StatelessWidget {
  final FirebaseAuth auth;

  DashboardScreen({super.key, FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => auth.currentUser;

  Future<void> _logout(BuildContext context) async {
    await auth.signOut();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('No user connected.')));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final userData = data != null 
            ? UserModel.fromFirestore(data, snapshot.data!.id)
            : null;

        final int currentPoints = userData?.points ?? 0;

        bool isLocked = false;
        String timeRemaining = "";
        
        if (userData?.lastQuizDate != null) {
          final difference = DateTime.now().difference(userData!.lastQuizDate!);
          isLocked = difference.inHours < 24;
          
          if (isLocked) {
            final hoursLeft = 23 - difference.inHours;
            final minsLeft = 59 - (difference.inMinutes % 60);
            timeRemaining = "${hoursLeft}h${minsLeft}m";
          }
        }

        final bool hasSavedProgress = userData?.quizCache != null && userData!.quizCache!.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('EcoQuest Dashboard'),
            actions: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  margin: const EdgeInsets.only(right: 15),
                  decoration: BoxDecoration(
                    color: Colors.green.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco, size: 20, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        '$currentPoints',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  Text(
                    'Welcome, ${userData?.firstName ?? 'Eco-Warrior'}!',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 25),
                  
                  QuizInviteCard(
                    isLocked: isLocked, 
                    timeRemaining: timeRemaining, 
                    hasProgress: hasSavedProgress
                  ),
                  
                  const SizedBox(height: 25),
                  
                  _buildDashButton(
                    context, 
                    label: 'Daily Eco-Tasks', 
                    icon: Icons.assignment_turned_in, 
                    route: '/ecotask',
                    color: Colors.green.shade600
                  ),
                  _buildDashButton(
                    context, 
                    label: 'My Achievements', 
                    icon: Icons.emoji_events, 
                    route: '/achievements',
                    color: Colors.orange.shade600
                  ),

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
                  */
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDashButton(BuildContext context, {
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 2,
          ),
          onPressed: () => Navigator.pushNamed(context, route),
          icon: Icon(icon),
          label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
