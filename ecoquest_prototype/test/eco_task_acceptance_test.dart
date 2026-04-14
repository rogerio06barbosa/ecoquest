import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest_prototype/main.dart';
import 'package:ecoquest_prototype/eco_task_page.dart';

/// Acceptance Tests for Story 5 - Log Completion of an Eco-Task
///
/// Scenario 1: Successfully completing a daily task
///   Given the user is viewing their active daily goals
///   When they select "Use a reusable cup"
///   And tap "Claim Points"
///   Then 20 points are added to their total
///   And the task visually moves to a "Completed" state
///   And a success message appears
///
/// Scenario 2: Attempting to complete a task while offline
///   Given the user has no internet connection
///   When they tap "Claim Points" for a task
///   Then the app displays a toast message saying
///     "Offline mode: Task saved. Points will sync when connection is restored"
///   And the task is saved locally on the device until the network returns

void main() {
  group('Story 5 - Acceptance Tests: Log Completion of an Eco-Task', () {
    // ────────────────────────────────────────────────────────────────────────
    // SCENARIO 1 – Successfully completing a daily task
    // ────────────────────────────────────────────────────────────────────────
    group('Scenario 1: Successfully completing a daily task', () {
      testWidgets(
        'Given user views daily goals, '
        'When selects "Use a reusable cup" and taps Claim Points, '
        'Then 20 points are added, task is Completed and success message appears',
        (WidgetTester tester) async {
          // GIVEN – the user is viewing their active daily goals (online)
          await tester.pumpWidget(
            const MaterialApp(
              home: EcoTaskPage(isOnline: true),
            ),
          );
          await tester.pumpAndSettle();

          // Verify both tasks are visible and not yet completed
          expect(find.text('Use a reusable cup'), findsOneWidget);
          expect(find.text('Walk to work'), findsOneWidget);
          expect(find.text('Total Points: 0'), findsOneWidget);

          // WHEN – user selects "Use a reusable cup"
          await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
          await tester.pumpAndSettle();

          // AND – taps "Claim Points"
          final claimButton = find.byKey(const Key('claim_points_button'));
          expect(claimButton, findsOneWidget);
          await tester.tap(claimButton);
          await tester.pumpAndSettle();

          // THEN – 20 points are added to their total
          expect(find.text('Total Points: 20'), findsOneWidget);

          // AND – the task visually moves to a "Completed" state
          // (check_circle icon appears, indicating completion)
          expect(find.byKey(const Key('completed_icon')), findsOneWidget);

          // AND – a success message appears
          expect(find.byKey(const Key('status_message')), findsOneWidget);
          final messageText = find.byKey(const Key('status_message_text'));
          expect(messageText, findsOneWidget);
          final textWidget = tester.widget<Text>(messageText);
          expect(
            textWidget.data!.contains('+20'),
            isTrue,
            reason: 'Success message should mention the points earned',
          );
        },
      );

      testWidgets(
        'Points accumulate correctly across multiple completions',
        (WidgetTester tester) async {
          // GIVEN – user is online with 0 points
          await tester.pumpWidget(
            const MaterialApp(
              home: EcoTaskPage(isOnline: true),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Total Points: 0'), findsOneWidget);

          // WHEN – completes "Walk to work" (+50 pts)
          await tester.tap(find.byKey(const Key('task_task_walk_to_work')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('claim_points_button')));
          await tester.pumpAndSettle();

          // THEN – total is 50
          expect(find.text('Total Points: 50'), findsOneWidget);
        },
      );

      testWidgets(
        'Claim Points button is disabled when no task is selected',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: EcoTaskPage(isOnline: true)),
          );
          await tester.pumpAndSettle();

          // Button should be disabled initially (no task selected)
          final button = tester.widget<ElevatedButton>(
            find.byKey(const Key('claim_points_button')),
          );
          expect(button.onPressed, isNull,
              reason: 'Button must be disabled when no task is selected');
        },
      );

      testWidgets(
        'Claim Points button is enabled after selecting a task',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: EcoTaskPage(isOnline: true)),
          );
          await tester.pumpAndSettle();

          // Select a task
          await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
          await tester.pumpAndSettle();

          // Button should now be enabled
          final button = tester.widget<ElevatedButton>(
            find.byKey(const Key('claim_points_button')),
          );
          expect(button.onPressed, isNotNull,
              reason: 'Button must be enabled after selecting a task');
        },
      );
    });

    // ────────────────────────────────────────────────────────────────────────
    // SCENARIO 2 – Attempting to complete a task while offline
    // ────────────────────────────────────────────────────────────────────────
    group('Scenario 2: Attempting to complete a task while offline', () {
      testWidgets(
        'Given no internet connection, '
        'When taps Claim Points, '
        'Then shows offline toast message and points are NOT awarded',
        (WidgetTester tester) async {
          // GIVEN – the user has no internet connection
          await tester.pumpWidget(
            const MaterialApp(
              home: EcoTaskPage(isOnline: false), // <-- offline mode
            ),
          );
          await tester.pumpAndSettle();

          // Points start at 0
          expect(find.text('Total Points: 0'), findsOneWidget);

          // Select a task
          await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
          await tester.pumpAndSettle();

          // WHEN – taps "Claim Points"
          await tester.tap(find.byKey(const Key('claim_points_button')));
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('status_message')), findsOneWidget);
          final messageText = find.byKey(const Key('status_message_text'));
          expect(messageText, findsOneWidget);

          final textWidget = tester.widget<Text>(messageText);
          expect(
            textWidget.data,
            contains('Offline mode'),
            reason: 'Message must include "Offline mode"',
          );
          expect(
            textWidget.data,
            contains('Task saved'),
            reason: 'Message must mention the task was saved',
          );
          expect(
            textWidget.data,
            contains('Points will sync when connection is restored'),
            reason: 'Message must mention syncing when connection is restored',
          );

          
          expect(
            find.text('Total Points: 0'),
            findsOneWidget,
            reason: 'Points must NOT be credited while offline',
          );
        },
      );

      testWidgets(
        'Task is preserved locally (not marked completed) while offline',
        (WidgetTester tester) async {
          // GIVEN – offline
          await tester.pumpWidget(
            const MaterialApp(home: EcoTaskPage(isOnline: false)),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('task_task_reusable_cup')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('claim_points_button')));
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('completed_icon')),
            findsNothing,
            reason: 'Task must not show completed state while offline',
          );
        },
      );
    });

    // ────────────────────────────────────────────────────────────────────────
    // GENERAL – App initialises correctly
    // ────────────────────────────────────────────────────────────────────────
    group('General: App initialisation', () {
      testWidgets('App renders without errors', (WidgetTester tester) async {
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        expect(find.text("Today's Goals"), findsOneWidget);
      });

      testWidgets('Both default tasks are shown', (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: EcoTaskPage(isOnline: true)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Use a reusable cup'), findsOneWidget);
        expect(find.text('Walk to work'), findsOneWidget);
      });

      testWidgets('Point values are displayed for each task',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: EcoTaskPage(isOnline: true)),
        );
        await tester.pumpAndSettle();
        expect(find.text('+20 pts'), findsOneWidget);
        expect(find.text('+50 pts'), findsOneWidget);
      });
    });
  });
}
