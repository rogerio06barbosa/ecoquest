import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/models/eco_task.dart';
import 'package:ecoquest_app/widgets/task_tile.dart';

EcoTask _task({bool isClaimed = false}) => EcoTask(
      id: 'task_1',
      title: 'Use a reusable cup',
      description: 'Bring your own cup',
      points: 20,
      isClaimed: isClaimed,
    );

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('TaskTile widget', () {
    testWidgets('Shows task title', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(),
        isSelected: false,
        isClaimed: false,
        onTap: () {},
      )));

      expect(find.text('Use a reusable cup'), findsOneWidget);
    });

    testWidgets('Shows points', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(),
        isSelected: false,
        isClaimed: false,
        onTap: () {},
      )));

      expect(find.text('+20 pts'), findsOneWidget);
    });

    testWidgets('Unclaimed unchecked shows outline checkbox icon',
        (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(),
        isSelected: false,
        isClaimed: false,
        onTap: () {},
      )));

      expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
    });

    testWidgets('Unclaimed checked shows filled checkbox icon', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(),
        isSelected: true,
        isClaimed: false,
        onTap: () {},
      )));

      expect(find.byIcon(Icons.check_box), findsOneWidget);
    });

    testWidgets('Claimed shows check_circle icon', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(isClaimed: true),
        isSelected: false,
        isClaimed: true,
        onTap: () {},
      )));

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('Claimed title has line-through decoration', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(isClaimed: true),
        isSelected: false,
        isClaimed: true,
        onTap: () {},
      )));

      final text = tester.widget<Text>(find.text('Use a reusable cup'));
      expect(text.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('onTap callback is called', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(),
        isSelected: false,
        isClaimed: false,
        onTap: () => tapped = true,
      )));

      await tester.tap(find.byType(TaskTile));
      expect(tapped, isTrue);
    });

    testWidgets('Claimed tile does not show checkbox icons', (tester) async {
      await tester.pumpWidget(_wrap(TaskTile(
        task: _task(isClaimed: true),
        isSelected: false,
        isClaimed: true,
        onTap: () {},
      )));

      expect(find.byIcon(Icons.check_box), findsNothing);
      expect(find.byIcon(Icons.check_box_outline_blank), findsNothing);
    });
  });
}
