import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  NotificationService._internal()
      : _db = FirebaseFirestore.instance,
        _auth = FirebaseAuth.instance;

  @visibleForTesting
  NotificationService.forTesting({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  Future<bool> requestPermission() async {
    bool granted = false;

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      granted = await androidPlugin?.requestNotificationsPermission() ?? false;
    } else if (Platform.isIOS) {
      final IOSFlutterLocalNotificationsPlugin? iosPlugin =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      granted = await iosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } else if (Platform.isMacOS) {
      final MacOSFlutterLocalNotificationsPlugin? macPlugin =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>();
      granted = await macPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return granted;
  }

  Future<void> checkGoalsAndNotify() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userDoc = await _db.collection('users').doc(user.uid).get();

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
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db.collection('users').doc(user.uid);
    final userDoc = await docRef.get();

    if (!userDoc.exists) return;

    final data = userDoc.data();
    if (data == null) return;

    final int currentStreak = (data['currentStreak'] as num?)?.toInt() ?? 0;

    DateTime? parseDate(dynamic rawDate) {
      if (rawDate == null) return null;
      if (rawDate is Timestamp) return rawDate.toDate();
      if (rawDate is String && rawDate.isNotEmpty) {
        return DateTime.tryParse(rawDate);
      }
      return null;
    }

    final DateTime? lastQuizDate = parseDate(data['lastQuizDate']);
    final DateTime? lastTaskDate = parseDate(data['lastTaskDate']);

    DateTime? lastActivityDate;
    if (lastQuizDate != null && lastTaskDate != null) {
      lastActivityDate =
          lastQuizDate.isAfter(lastTaskDate) ? lastQuizDate : lastTaskDate;
    } else {
      lastActivityDate = lastQuizDate ?? lastTaskDate;
    }

    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (currentStreak == 0 && lastActivityDate != null) {
      final hoursSinceLastActivity = now.difference(lastActivityDate).inHours;
      final bool alreadyNotified = data['streakLostNotified'] as bool? ?? false;

      if (hoursSinceLastActivity >= 24 && !alreadyNotified) {
        await showStreakLostNotification();
        await docRef.update({'streakLostNotified': true});
      }
    }

    if (currentStreak > 0) {
      final bool lostFlagStillSet =
          data['streakLostNotified'] as bool? ?? false;
      if (lostFlagStillSet) {
        await docRef.update({'streakLostNotified': false});
      }
    }

    if (currentStreak > 0 && lastActivityDate != null) {
      final int hoursSinceActivity = now.difference(lastActivityDate).inHours;

      if (hoursSinceActivity >= 20 && hoursSinceActivity < 24) {
        final String? riskNotifiedDate =
            data['streakRiskNotifiedDate'] as String?;

        if (riskNotifiedDate != todayStr) {
          await showStreakAtRiskNotification(currentStreak);
          await docRef.update({'streakRiskNotifiedDate': todayStr});
        }
      }
    }
  }

  @visibleForTesting
  Future<void> showNotificationInternal({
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
    await showNotificationInternal(
      id: 1,
      title: 'EcoQuest',
      body:
          "Hey, you haven't reached the daily goal in a while. It's time to get back on track!",
    );
  }

  Future<void> showCongratulationNotification() async {
    await showNotificationInternal(
      id: 2,
      title: 'EcoQuest',
      body: "Congratulations! You've reached all of your goals! Keep it up! :)",
    );
  }

  Future<void> showDailyGoalReachedNotification() async {
    await showNotificationInternal(
      id: 5,
      title: '🎉 Daily goal reached!',
      body:
          "Amazing! You've hit your daily points goal. Keep up the great work!",
    );
  }

  Future<void> showWeeklyGoalReachedNotification() async {
    await showNotificationInternal(
      id: 6,
      title: '🏆 Weekly goal reached!',
      body:
          "Incredible! You've reached your weekly points goal. You're on fire! 🔥",
    );
  }

  Future<void> showStreakAtRiskNotification(int streakCount) async {
    await showNotificationInternal(
      id: 3,
      title: '🔥 Your streak is at risk!',
      body:
          "You have a $streakCount-day streak — don't let it slip! Complete today's quiz to keep it alive.",
    );
  }

  Future<void> showStreakLostNotification() async {
    await showNotificationInternal(
      id: 4,
      title: '💔 Streak lost…',
      body:
          "Oh no — you missed a day and lost your streak. Don't worry, start a new one today!",
    );
  }
}
