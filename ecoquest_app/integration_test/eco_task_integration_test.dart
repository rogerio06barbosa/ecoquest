import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ecoquest_prototype/eco_task_page.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Integration - Story 5 Acceptance Tests', () {
    // ── Scenario 1 ──────────────────────────────────────────────────────────
    testWidgets(
      'Scenario 1 - Successfully completing a daily task',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: EcoTaskPage(isOnline: true)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Use a reusable cup'), findsOneWidget);
        expect(find.text('Total Points: 0'), findsOneWidget);

        await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('claim_points_button')));
        await tester.pumpAndSettle();

        expect(find.text('Total Points: 20'), findsOneWidget);

        expect(find.byKey(const Key('completed_icon')), findsOneWidget);

        expect(find.byKey(const Key('status_message')), findsOneWidget);
      },
    );

    // ── Scenario 2 ──────────────────────────────────────────────────────────
    testWidgets(
      'Scenario 2 – Completing a task while offline shows sync message',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: EcoTaskPage(isOnline: false)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('claim_points_button')));
        await tester.pumpAndSettle();

        final msg = tester.widget<Text>(
          find.byKey(const Key('status_message_text')),
        );
        expect(msg.data, contains('Offline mode'));
        expect(
            msg.data, contains('Points will sync when connection is restored'));

        expect(find.text('Total Points: 0'), findsOneWidget);
      },
    );
  });
}
