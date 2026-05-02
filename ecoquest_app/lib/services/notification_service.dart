import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();
  Future<bool> requestPermission() async {
    bool? granted = false;

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      granted = await androidImplementation?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      final IOSFlutterLocalNotificationsPlugin? iosImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      granted = await iosImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isMacOS) {
      final MacOSFlutterLocalNotificationsPlugin? macOsImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>();

      granted = await macOsImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // If granted is null (e.g., older Android versions where it's granted by default), return true
    return granted ?? true;
  }

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notificationsPlugin.initialize(settings);

    // Request permissions explicitly for iOS/macOS
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> checkGoalsAndNotify() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) return;

    final data = userDoc.data();
    if (data == null) return;

    final int daysWithoutGoal =
        (data['days_without_goal'] as num?)?.toInt() ?? 0;
    final bool reachedWeeklyGoal =
        data['reached_weekly_goal'] as bool? ?? false;

    // Scenario 1: No goal reached for 3+ consecutive days
    if (daysWithoutGoal >= 3) {
      await showIncentiveNotification();
    }

    // Scenario 2: Weekly goal reached on Sunday
    if (DateTime.now().weekday == DateTime.sunday && reachedWeeklyGoal) {
      await showCongratulationNotification();
    }
  }

  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'ecoquest_notifications',
      'Environmental Goals',
      channelDescription: 'Notifications for EcoQuest goals and achievements',
      importance: Importance.max,
      priority: Priority.high,
    );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    await _notificationsPlugin.show(id, title, body, details);
  }

  Future<void> showIncentiveNotification() async {
    await _showNotification(
      id: 1,
      title: 'EcoQuest',
      body:
          "Hey, you haven't reached the daily goal in a while. It's time to get back on track!",
    );
  }

  Future<void> showCongratulationNotification() async {
    await _showNotification(
      id: 2,
      title: 'EcoQuest',
      body: "Congratulations! You've reached all of your goals! Keep it up! :)",
    );
  }
}
