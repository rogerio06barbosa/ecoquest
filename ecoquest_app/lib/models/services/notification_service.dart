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

    if (daysWithoutGoal >= 3) {
      await showIncentiveNotification();
    }

    if (DateTime.now().weekday == DateTime.sunday && reachedWeeklyGoal) {
      await showCongratulationNotification();
    }
  }

Future<void> checkStreakAndNotify() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final userDoc = await docRef.get();

    if (!userDoc.exists) return;

    final data = userDoc.data();
    if (data == null) return;

    final int currentStreak = (data['currentStreak'] as num?)?.toInt() ?? 0;

    // Função auxiliar para interpretar a data (Firestore Timestamp ou String)
    DateTime? parseDate(dynamic rawDate) {
      if (rawDate == null) return null;
      if (rawDate is Timestamp) return rawDate.toDate();
      if (rawDate is String && rawDate.isNotEmpty) return DateTime.tryParse(rawDate);
      return null;
    }

    // Lemos ambas as datas
    final DateTime? lastQuizDate = parseDate(data['lastQuizDate']);
    final DateTime? lastTaskDate = parseDate(data['lastTaskDate']);

    // Descobrimos qual foi a atividade mais recente
    DateTime? lastActivityDate;
    if (lastQuizDate != null && lastTaskDate != null) {
      lastActivityDate = lastQuizDate.isAfter(lastTaskDate) ? lastQuizDate : lastTaskDate;
    } else {
      lastActivityDate = lastQuizDate ?? lastTaskDate;
    }

    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // ── Streak lost ────────────────────────────────────────────────────────────
    if (currentStreak == 0 && lastActivityDate != null) {
      final hoursSinceLastActivity = now.difference(lastActivityDate).inHours;
      final bool alreadyNotified = data['streakLostNotified'] as bool? ?? false;

      if (hoursSinceLastActivity >= 24 && !alreadyNotified) {
        await showStreakLostNotification();
        await docRef.update({'streakLostNotified': true});
      }
    }

    // Reset da flag `streakLostNotified` caso a streak volte a ser maior que 0
    if (currentStreak > 0) {
      final bool lostFlagStillSet = data['streakLostNotified'] as bool? ?? false;
      if (lostFlagStillSet) {
        await docRef.update({'streakLostNotified': false});
      }
    }

    // ── Streak at risk ─────────────────────────────────────────────────────────
    if (currentStreak > 0 && lastActivityDate != null) {
      final int hoursSinceActivity = now.difference(lastActivityDate).inHours;

      // Dispara a notificação se passaram 20h a 23h desde a última atividade.
      // (Se for >= 24, a streak tecnicamente já foi perdida).
      if (hoursSinceActivity >= 20 && hoursSinceActivity < 24) {
        final String? riskNotifiedDate = data['streakRiskNotifiedDate'] as String?;

        // Garante que só notifica 1 vez por dia
        if (riskNotifiedDate != todayStr) {
          await showStreakAtRiskNotification(currentStreak);
          await docRef.update({'streakRiskNotifiedDate': todayStr});
        }
      }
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

  /// Fired when the user has an active streak but hasn't played today yet.
  Future<void> showStreakAtRiskNotification(int streakCount) async {
    await _showNotification(
      id: 3,
      title: '🔥 Your streak is at risk!',
      body:
          "You have a $streakCount-day streak — don't let it slip! Complete today's quiz to keep it alive.",
    );
  }

  /// Fired when the user's streak has just been reset to 0.
  Future<void> showStreakLostNotification() async {
    await _showNotification(
      id: 4,
      title: '💔 Streak lost…',
      body:
          "Oh no — you missed a day and lost your streak. Don't worry, start a new one today!",
    );
  }
}