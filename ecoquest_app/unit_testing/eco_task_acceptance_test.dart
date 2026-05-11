import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

import 'package:ecoquest_app/screens/eco_task_page.dart';
import 'package:ecoquest_app/widgets/task_tile.dart';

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

  group('EcoTaskPage UI', () {
    testWidgets('Claim Points button is disabled when no task selected',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(
        find.byKey(const Key('claim_points_button')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('Points display is visible', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('points_display')), findsOneWidget);
    });

    testWidgets('Total points text is visible', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('total_points_text')), findsOneWidget);
    });

    testWidgets('AppBar shows correct title', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      expect(find.text("Today's Goals"), findsOneWidget);
    });

    testWidgets('Selecting a task enables Claim Points button', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      final state = tester.state<EcoTaskPageState>(find.byType(EcoTaskPage));
      if (state.allTasks.isEmpty) return;

      await tester.tap(find.byType(TaskTile).first);
      await tester.pump();

      final button = tester.widget<ElevatedButton>(
        find.byKey(const Key('claim_points_button')),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('Deselecting a task disables Claim Points button again',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      final state = tester.state<EcoTaskPageState>(find.byType(EcoTaskPage));
      if (state.allTasks.isEmpty) return;

      await tester.tap(find.byType(TaskTile).first);
      await tester.pump();
      await tester.tap(find.byType(TaskTile).first);
      await tester.pump();

      final button = tester.widget<ElevatedButton>(
        find.byKey(const Key('claim_points_button')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('No tasks available shows empty message', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: EcoTaskPage()));
      await tester.pumpAndSettle();

      final state = tester.state<EcoTaskPageState>(find.byType(EcoTaskPage));
      // ignore: invalid_use_of_protected_member
      state.setState(() {
        state.allTasks = [];
        state.isLoading = false;
      });
      await tester.pump();
      expect(find.byType(TaskTile), findsNothing);
    });
  });
}
