import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecoquest_app/widgets/register/password_requirements_view.dart';
import 'package:ecoquest_app/widgets/register/email_requirements_view.dart';
import 'package:ecoquest_app/widgets/register/confirm_password_requirements_view.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('PasswordRequirementsView', () {
    testWidgets('Empty password shows nothing', (tester) async {
      await tester.pumpWidget(_wrap(
        PasswordRequirementsView(password: '', valid: false, match: false),
      ));

      expect(find.text('Minimum 8 characters'), findsNothing);
    });

    testWidgets('Short password shows all requirements', (tester) async {
      await tester.pumpWidget(_wrap(
        PasswordRequirementsView(password: 'abc', valid: false, match: false),
      ));

      expect(find.text('Minimum 8 characters'), findsOneWidget);
      expect(find.text('One uppercase letter'), findsOneWidget);
      expect(find.text('One number'), findsOneWidget);
      expect(find.text('One special character'), findsOneWidget);
    });

    testWidgets('Valid password with no match shows Valid', (tester) async {
      await tester.pumpWidget(_wrap(
        PasswordRequirementsView(
            password: 'StrongPass1!', valid: true, match: false),
      ));

      expect(find.text('Valid'), findsOneWidget);
    });

    testWidgets('Valid password with match shows nothing', (tester) async {
      await tester.pumpWidget(_wrap(
        PasswordRequirementsView(
            password: 'StrongPass1!', valid: true, match: true),
      ));

      expect(find.text('Valid'), findsNothing);
    });
  });

  group('EmailRequirementsView', () {
    testWidgets('Empty email shows nothing', (tester) async {
      await tester.pumpWidget(_wrap(
        EmailRequirementsView(email: '', valid: false),
      ));

      expect(find.text('Invalid format'), findsNothing);
    });

    testWidgets('Invalid email shows error message', (tester) async {
      await tester.pumpWidget(_wrap(
        EmailRequirementsView(email: 'invalid', valid: false),
      ));

      expect(find.text('Invalid format'), findsOneWidget);
    });

    testWidgets('Valid email shows nothing', (tester) async {
      await tester.pumpWidget(_wrap(
        EmailRequirementsView(email: 'john@example.com', valid: true),
      ));

      expect(find.text('Invalid format'), findsNothing);
    });
  });

  group('ConfirmPasswordView', () {
    testWidgets('Empty fields show nothing', (tester) async {
      await tester.pumpWidget(_wrap(
        ConfirmPasswordView(
            password: '', confirmPassword: '', valid: false, match: false),
      ));

      expect(find.text('Valid'), findsNothing);
      expect(find.text("The passwords don't match"), findsNothing);
    });

    testWidgets('Invalid password shows nothing even with confirm filled',
        (tester) async {
      await tester.pumpWidget(_wrap(
        ConfirmPasswordView(
            password: 'weak',
            confirmPassword: 'weak',
            valid: false,
            match: true),
      ));

      expect(find.text('Valid'), findsNothing);
    });

    testWidgets('Valid and matching shows Valid', (tester) async {
      await tester.pumpWidget(_wrap(
        ConfirmPasswordView(
          password: 'StrongPass1!',
          confirmPassword: 'StrongPass1!',
          valid: true,
          match: true,
        ),
      ));

      expect(find.text('Valid'), findsOneWidget);
    });

    testWidgets('Valid but not matching shows mismatch message',
        (tester) async {
      await tester.pumpWidget(_wrap(
        ConfirmPasswordView(
          password: 'StrongPass1!',
          confirmPassword: 'Different1!',
          valid: true,
          match: false,
        ),
      ));

      expect(find.text("The passwords don't match"), findsOneWidget);
    });
  });
}
