import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/screens/onboarding_screen.dart';

Widget _wrap() => MaterialApp(
      routes: {
        '/login': (_) =>
            const Scaffold(body: Center(child: Text('Login Page'))),
      },
      home: const OnboardingScreen(),
    );

void main() {
  group('OnboardingScreen', () {
    testWidgets('Shows first page title', (tester) async {
      await tester.pumpWidget(_wrap());
      expect(find.text('Welcome to EcoQuest'), findsOneWidget);
    });

    testWidgets('Shows first page subtitle', (tester) async {
      await tester.pumpWidget(_wrap());
      expect(find.text('Your sustainable journey starts here'), findsOneWidget);
    });

    testWidgets('Shows PageView', (tester) async {
      await tester.pumpWidget(_wrap());
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('Swiping to second page shows Preserve Nature', (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Preserve Nature'), findsOneWidget);
    });

    testWidgets('Swiping to third page shows Get Started button',
        (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('Third page shows Ready to Go title', (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Ready to Go?'), findsOneWidget);
    });

    testWidgets('Get Started shows notification permission dialog',
        (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Allow Notifications'), findsOneWidget);
    });

    testWidgets('Get Started navigates to login after dismissing dialog',
        (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(-800, 0), 1000);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Not Now'));
      await tester.pumpAndSettle();

      expect(find.text('Login Page'), findsOneWidget);
    });
  });
}
