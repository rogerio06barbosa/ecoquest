import 'package:ecoquest_app/screens/ai_dashboard_screen.dart';
import 'package:ecoquest_app/screens/friends_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/eco_task_page.dart';
import 'screens/splash_screen.dart';
import 'models/services/notification_service.dart';
import 'screens/achievements_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoQuest',
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/ecotask': (context) => const EcoTaskPage(),
        '/aiDashboard': (context) => const AiDashboardScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/achievements': (context) => const AchievementsScreen(),
        '/friends': (context) => const FriendsScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
      },
    );
  }
}
