import 'package:eco_task_app/screens/eco_task_page.dart';
import 'package:flutter/material.dart';
// import 'eco_task_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'EcoQuest',

      // colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 76, 142, 175)),

      initialRoute: '/login',

      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) =>  RegisterScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/ecotask': (context) => EcoTaskPage(),
      },
    );
  }
}
