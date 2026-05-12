import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/services/notification_service.dart';
import '../models/services/achievement_service.dart';

class DashboardScreen extends StatefulWidget {
  final FirebaseAuth auth;

  DashboardScreen({super.key, FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User? get currentUser => widget.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _checkAchievements();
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoQuest Dashboard'),
        actions: [
          IconButton(
            key: const Key('dashboard_logout'),
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Exit',
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error on loading data.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            final displayName = currentUser!.displayName ?? '';
            return Center(child: Text('Hi, $displayName'));
          }

          final userData = UserModel.fromFirestore(
              snapshot.data!.data() as Map<String, dynamic>, snapshot.data!.id);

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hi, ${userData.firstName} ${userData.lastName}',
                    key: const Key('dashboard_greeting'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/ecotask'),
                      icon: const Icon(Icons.eco),
                      label: const Text('See Ecological Tasks'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/aiDashboard'),
                      icon: const Icon(Icons.eco),
                      label: const Text('AI Dashboard'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/achievements'),
                      icon: const Icon(Icons.emoji_events),
                      label: const Text('Achievements'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      key: const Key('dashboard_friends'),
                      onPressed: () => Navigator.pushNamed(context, '/friends'),
                      icon: const Icon(Icons.people),
                      label: const Text('Friends'),
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 20),
                  const Text('Área de Testes (Notificações)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await NotificationService().showIncentiveNotification();
                      },
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Testar Notificação (Direta)'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[100]),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () async {
                        final granted =
                            await NotificationService().requestPermission();
                        if (!context.mounted) return;
                        if (granted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Permissão concedida')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Permissão recusada')),
                          );
                        }
                      },
                      child: const Text('Ativar notificações'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}