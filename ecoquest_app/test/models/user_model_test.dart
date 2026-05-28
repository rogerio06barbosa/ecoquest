import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecoquest_app/models/user_model.dart';

void main() {
  group('UserModel Tests', () {
    final tDateTime = DateTime(2026, 5, 28, 12, 0, 0);
    final tTimestamp = Timestamp.fromDate(tDateTime);

    // 1. Teste de Inicialização e Valores Padrão
    test('deve inicializar com os valores padrão corretos', () {
      final user = UserModel(
        uid: 'user_123',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john.doe@example.com',
      );

      expect(user.uid, 'user_123');
      expect(user.firstName, 'John');
      expect(user.lastName, 'Doe');
      expect(user.email, 'john.doe@example.com');
      expect(user.phoneNumber, isNull);
      expect(user.hasSeenGuide, false);
      expect(user.points, 0);
      expect(user.daysWithoutGoal, 0);
      expect(user.reachedWeeklyGoal, false);
      expect(user.lastQuizDate, isNull);
      expect(user.quizCache, isNull);
      expect(user.quizCurrentIndex, 0);
      expect(user.currentStreak, 0);
      expect(user.lastTaskDate, isNull);
      expect(user.completedDates, const []);
      expect(user.bio, '');
      expect(user.profileImageUrl, '');
      expect(user.dailyGoal, 100);
    });

    // 2. Teste do método toMap()
    test('toMap() deve retornar um Map válido convertendo DateTime para Timestamp', () {
      final user = UserModel(
        uid: 'user_123',
        firstName: 'Jane',
        lastName: 'Smith',
        email: 'jane.smith@example.com',
        phoneNumber: '912345678',
        hasSeenGuide: true,
        points: 150,
        daysWithoutGoal: 2,
        reachedWeeklyGoal: true,
        lastQuizDate: tDateTime,
        quizCache: ['q1', 'q2'],
        quizCurrentIndex: 1,
        lastTaskDate: tDateTime,
        completedDates: ['2026-05-27'],
        bio: 'Eco Enthusiast',
        profileImageUrl: 'https://example.com/avatar.png',
        dailyGoal: 200,
      );

      final map = user.toMap();

      expect(map['uid'], 'user_123');
      expect(map['first_name'], 'Jane');
      expect(map['last_name'], 'Smith');
      expect(map['email'], 'jane.smith@example.com');
      expect(map['phone_number'], '912345678');
      expect(map['has_seen_guide'], true);
      expect(map['points'], 150);
      expect(map['days_without_goal'], 2);
      expect(map['reached_weekly_goal'], true);
      expect(map['lastQuizDate'], isA<Timestamp>());
      expect((map['lastQuizDate'] as Timestamp).toDate(), tDateTime);
      expect(map['quizCache'], ['q1', 'q2']);
      expect(map['quizCurrentIndex'], 1);
      expect(map['lastTaskDate'], isA<Timestamp>());
      expect((map['lastTaskDate'] as Timestamp).toDate(), tDateTime);
      expect(map['completedDates'], ['2026-05-27']);
      expect(map['bio'], 'Eco Enthusiast');
      expect(map['profileImageUrl'], 'https://example.com/avatar.png');
      expect(map['dailyGoal'], 200);
    });

    // 3. Teste do UserModel.fromFirestore() com dados completos
    test('fromFirestore() deve mapear corretamente a partir de dados válidos do Firestore', () {
      final firestoreData = {
        'first_name': 'Carlos',
        'last_name': 'Silva',
        'email': 'carlos@example.com',
        'phone_number': '933333333',
        'has_seen_guide': true,
        'points': 500,
        'days_without_goal': 0,
        'reached_weekly_goal': false,
        'lastQuizDate': tTimestamp,
        'quizCache': ['question_1'],
        'quizCurrentIndex': 3,
        'currentStreak': 5,
        'lastTaskDate': tTimestamp,
        'completedDates': ['2026-05-28'],
        'bio': 'Protetor do planeta',
        'profileImageUrl': 'https://image.com',
        'dailyGoal': 150,
      };

      final user = UserModel.fromFirestore(firestoreData, 'auth_uid_999');

      expect(user.uid, 'auth_uid_999');
      expect(user.firstName, 'Carlos');
      expect(user.lastName, 'Silva');
      expect(user.email, 'carlos@example.com');
      expect(user.phoneNumber, '933333333');
      expect(user.hasSeenGuide, true);
      expect(user.points, 500);
      expect(user.lastQuizDate, tDateTime);
      expect(user.quizCache, ['question_1']);
      expect(user.quizCurrentIndex, 3);
      expect(user.currentStreak, 5);
      expect(user.lastTaskDate, tDateTime);
      expect(user.completedDates, ['2026-05-28']);
      expect(user.bio, 'Protetor do planeta');
      expect(user.profileImageUrl, 'https://image.com');
      expect(user.dailyGoal, 150);
    });

    // 4. Teste do UserModel.fromFirestore() lidando com valores nulos/ausentes (Fallbacks)
    test('fromFirestore() deve usar fallbacks seguros se vierem campos em falta', () {
      final Map<String, dynamic> emptyFirestoreData = {};

      final user = UserModel.fromFirestore(emptyFirestoreData, 'id_vazio');

      expect(user.uid, 'id_vazio');
      expect(user.firstName, '');
      expect(user.lastName, '');
      expect(user.email, '');
      expect(user.phoneNumber, '');
      expect(user.hasSeenGuide, false);
      expect(user.points, 0);
      expect(user.lastQuizDate, isNull);
      expect(user.quizCache, isNull);
      expect(user.quizCurrentIndex, 0);
      expect(user.completedDates, const []);
      expect(user.bio, '');
      expect(user.profileImageUrl, '');
      expect(user.dailyGoal, 100);
    });

    // 5. Teste do método copyWith()
    test('copyWith() deve alterar apenas os campos fornecidos mantendo os restantes', () {
      final originalUser = UserModel(
        uid: 'user_orig',
        firstName: 'Original',
        lastName: 'Name',
        email: 'orig@test.com',
        points: 10,
        dailyGoal: 100,
      );

      final updatedUser = originalUser.copyWith(
        firstName: 'Modificado',
        points: 999,
      );

      // Campos alterados
      expect(updatedUser.firstName, 'Modificado');
      expect(updatedUser.points, 999);

      // Campos herdados que devem permanecer intactos
      expect(updatedUser.uid, 'user_orig');
      expect(updatedUser.lastName, 'Name');
      expect(updatedUser.email, 'orig@test.com');
      expect(updatedUser.dailyGoal, 100);
    });
  });
}
