import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

import 'package:ecoquest_app/screens/eco_task_page.dart';

class MockFirebasePlatform extends FirebasePlatform {
  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return MockFirebaseApp();
  }

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return MockFirebaseApp();
  }
}

class MockFirebaseApp extends FirebaseAppPlatform {
  MockFirebaseApp()
      : super(
          defaultFirebaseAppName,
          const FirebaseOptions(
            apiKey: 'test_key',
            appId: 'test_id',
            messagingSenderId: 'test_sender',
            projectId: 'test_project',
          ),
        );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FirebasePlatform.instance = MockFirebasePlatform();
    await Firebase.initializeApp();
  });

  group('Integration - EcoTaskPage', () {
    testWidgets('Page loads and shows title', (tester) async {
      await tester
          .pumpWidget(const MaterialApp(home: EcoTaskPage(isOnline: true)));
      await tester.pumpAndSettle();

      expect(find.text("Today's Goals"), findsOneWidget);
    });

    testWidgets('Claim Points button starts disabled', (tester) async {
      await tester
          .pumpWidget(const MaterialApp(home: EcoTaskPage(isOnline: true)));
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.byKey(const Key('claim_points_button')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('Points display is visible after load', (tester) async {
      await tester
          .pumpWidget(const MaterialApp(home: EcoTaskPage(isOnline: true)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('points_display')), findsOneWidget);
    });

    testWidgets('No status message shown on initial load', (tester) async {
      await tester
          .pumpWidget(const MaterialApp(home: EcoTaskPage(isOnline: true)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('status_message')), findsNothing);
    });

    testWidgets('Offline mode renders without crash', (tester) async {
      await tester
          .pumpWidget(const MaterialApp(home: EcoTaskPage(isOnline: false)));
      await tester.pumpAndSettle();

      expect(find.text("Today's Goals"), findsOneWidget);
    });
  });
}
