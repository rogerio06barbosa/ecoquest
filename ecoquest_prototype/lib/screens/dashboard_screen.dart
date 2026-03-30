import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatelessWidget {
  final FirebaseAuth auth;

  DashboardScreen({super.key, FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance;

  User? get user => auth.currentUser;

  Future<void> logout(BuildContext context) async {
    await auth.signOut();

    if (!context.mounted) return;

    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final String name =
        (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
            ? user!.displayName!
            : 'utilizador';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            key: const Key('dashboard_logout'),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Hello, $name',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}