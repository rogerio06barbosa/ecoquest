import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/services/notification_service.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoQuest Dashboard'),
        actions: [
          IconButton(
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
            return const Center(child: Text('Profile not found on system.'));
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

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/aiDashboard'),
                      icon: const Icon(Icons.eco),
                      label: const Text('AI Dashboard'),
                    ),
                  ),

                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 20),
                  const Text('Área de Testes (Notificações)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  // BOTÃO DE TESTE 1: Testa apenas o UI da Notificação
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

                  // BOTÃO DE TESTE 2: Testa a Lógica lendo do Firebase
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 45,
                  //   child: ElevatedButton.icon(
                  //     onPressed: () async {
                  //       await NotificationService().checkGoalsAndNotify();
                  //     },
                  //     icon: const Icon(Icons.cloud_sync),
                  //     label: const Text('Testar Lógica Firebase'),
                  //     style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[100]),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
