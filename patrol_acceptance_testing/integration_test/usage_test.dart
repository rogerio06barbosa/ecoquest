import 'package:flutter/material.dart'; 
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol_acceptance_testing/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Story 7: Monitor Platform Usage', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.textContaining("Today's time"), findsOneWidget);

    final reportButton = find.byType(ElevatedButton).first; 
    
    await tester.tap(reportButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Report'), findsOneWidget);

    await Future.delayed(const Duration(seconds: 2));
  });
}