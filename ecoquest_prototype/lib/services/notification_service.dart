import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  // Singleton para acesso fácil
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  Future<bool> requestPermission() async {
    // Android (13+)
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await androidImplementation?.requestNotificationsPermission() ?? false;

    // iOS
    final iosImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final iosGranted = await iosImplementation?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;

    return androidGranted || iosGranted;
  }

  // Lógica para verificar metas e disparar notificações
  // FIXME
  Future<void> checkGoalsAndNotify() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Aceder aos dados do utilizador no Firestore
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return;


    final int daysWithoutGoal = userDoc.data()?['days_without_goal'] ?? 0;
    final bool reachedWeeklyGoal = userDoc.data()?['reached_weekly_goal'] ?? false;

    // CENÁRIO 1: Falha consecutiva (3 dias)
    if (daysWithoutGoal >= 3) {
      await _showNotification(
        id: 1,
        title: "EcoQuest",
        body: "Hey, you haven't reached the daily goal in a while. It's time to get back on track!",
      );
    }

    // CENÁRIO 2: Excelente performance (Fim de semana)
    if (DateTime.now().weekday == DateTime.sunday && reachedWeeklyGoal) {
      await _showNotification(
        id: 2,
        title: "EcoQuest",
        body: "Congratulations! You've reached all of your goals! Keep it up! :)",
      );
    }
  }

  Future<void> _showNotification({required int id, required String title, required String body}) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'ecoquest_notifications',
      'Metas Ambientais',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(id, title, body, details);
  }

  Future<void> showIncentiveNotification() async {
    await _showNotification(
      id: 1,
      title: "EcoQuest",
      body: "Hey, you haven't reached the daily goal in a while. It's time to get back on track!",
    );
  }

  Future<void> showCongratulationNotification() async {
    await _showNotification(
      id: 2,
      title: "EcoQuest",
      body: "Congratulations! You've reached all of your goals! Keep it up! :)",
    );
  }
}