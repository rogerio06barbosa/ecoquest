import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest_app/models/services/achievement_service.dart';
import 'package:ecoquest_app/models/achievement_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late AchievementService service;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockUser = MockUser(uid: 'user_123');
    mockAuth = MockFirebaseAuth(mockUser: mockUser);
    service = AchievementService(db: fakeFirestore, auth: mockAuth);
  });

  test('checkExternalAchievement desbloqueia se atingir o requiredCount', () async {
    await fakeFirestore.collection('achievements').doc('ach_1').set({
      'type': 'other',
      'requiredCount': 2,
    });

    await fakeFirestore
        .collection('users')
        .doc('user_123')
        .collection('achievements')
        .doc('ach_1')
        .set({'progress': 1, 'unlocked': false});

    final unlocked = await service.checkExternalAchievement('user_123', 'ach_1');

    expect(unlocked.length, 1);
    
    final doc = await fakeFirestore
        .collection('users')
        .doc('user_123')
        .collection('achievements')
        .doc('ach_1')
        .get();

    expect(doc.data()?['unlocked'], true);
    expect(doc.data()?['progress'], 2);
  });

  test('checkLeaderboardAchievements desbloqueia se o rank for <= requiredCount', () async {
    await fakeFirestore.collection('achievements').doc('lead_1').set({
      'type': 'leaderboard',
      'requiredCount': 10,
    });

    final unlocked = await service.checkLeaderboardAchievements('user_123', 5);

    expect(unlocked.length, 1);

    final doc = await fakeFirestore
        .collection('users')
        .doc('user_123')
        .collection('achievements')
        .doc('lead_1')
        .get();

    expect(doc.data()?['unlocked'], true);
    expect(doc.data()?['progress'], 5);
  });

  test('checkAfterClaim auto-calcula e desbloqueia achievements', () async {
    await fakeFirestore.collection('users').doc('user_123').set({
      'points': 150,
      'currentStreak': 5,
    });

    await fakeFirestore.collection('claimed_points').add({
      'user_id': 'user_123',
      'amount': 10,
    });

    await fakeFirestore.collection('achievements').doc('ach_points').set({
      'type': 'points',
      'requiredCount': 100,
    });

    final unlocked = await service.checkAfterClaim('user_123');

    expect(unlocked.length, 1);

    final doc = await fakeFirestore
        .collection('users')
        .doc('user_123')
        .collection('achievements')
        .doc('ach_points')
        .get();

    expect(doc.data()?['unlocked'], true);
    expect(doc.data()?['progress'], 150);
  });
}