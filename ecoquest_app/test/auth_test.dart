import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ecoquest_prototype/screens/dashboard_screen.dart';
import 'package:ecoquest_prototype/screens/login_screen.dart';
import 'package:ecoquest_prototype/screens/register_screen.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

class FakeAuthCredential extends Fake implements AuthCredential {}

class FakeUserCredential extends Fake implements UserCredential {}

class FakeUser extends Fake implements User {}

class ProtectedDashboardGate extends StatelessWidget {
  final FirebaseAuth auth;

  const ProtectedDashboardGate({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    if (auth.currentUser == null) {
      return LoginScreen(auth: auth);
    }
    return DashboardScreen(auth: auth);
  }
}

Widget buildTestApp({
  required FirebaseAuth auth,
  required Widget home,
}) {
  return MaterialApp(
    routes: {
      '/login': (_) => LoginScreen(auth: auth),
      '/register': (_) => RegisterScreen(auth: auth),
      '/dashboard': (_) => DashboardScreen(auth: auth),
      '/protected-dashboard': (_) => ProtectedDashboardGate(auth: auth),
    },
    home: home,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAuthCredential());
    registerFallbackValue(FakeUserCredential());
    registerFallbackValue(FakeUser());
  });

  group('User Registration', () {
    late MockFirebaseAuth auth;
    late MockUserCredential credential;
    late MockUser user;

    setUp(() {
      auth = MockFirebaseAuth();
      credential = MockUserCredential();
      user = MockUser();

      when(() => credential.user).thenReturn(user);
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
      when(() => user.reload()).thenAnswer((_) async {});
      when(() => user.displayName).thenReturn('John Doe');
      when(() => auth.currentUser).thenReturn(user);
    });

    testWidgets('Successful registration', (tester) async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: RegisterScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('register_first_name')), 'John');
      await tester.enterText(
          find.byKey(const Key('register_last_name')), 'Doe');
      await tester.enterText(
          find.byKey(const Key('register_email')), 'john@example.com');
      await tester.enterText(
          find.byKey(const Key('register_phone')), '912345678');
      await tester.enterText(
          find.byKey(const Key('register_password')), 'StrongPass1!');
      await tester.enterText(
          find.byKey(const Key('register_confirm_password')), 'StrongPass1!');

      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      verify(
        () => auth.createUserWithEmailAndPassword(
          email: 'john@example.com',
          password: 'StrongPass1!',
        ),
      ).called(1);

      expect(find.textContaining('Hello'), findsOneWidget);
      expect(find.textContaining('John Doe'), findsOneWidget);
    });

    testWidgets('Invalid email format', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: RegisterScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('register_first_name')), 'John');
      await tester.enterText(
          find.byKey(const Key('register_last_name')), 'Doe');
      await tester.enterText(
          find.byKey(const Key('register_email')), 'johnexample.com');
      await tester.enterText(
          find.byKey(const Key('register_password')), 'StrongPass1!');
      await tester.enterText(
          find.byKey(const Key('register_confirm_password')), 'StrongPass1!');

      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      verifyNever(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    testWidgets('Email already exists', (tester) async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'This email is already in use',
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: RegisterScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('register_first_name')), 'John');
      await tester.enterText(
          find.byKey(const Key('register_last_name')), 'Doe');
      await tester.enterText(
          find.byKey(const Key('register_email')), 'john@example.com');
      await tester.enterText(
          find.byKey(const Key('register_password')), 'StrongPass1!');
      await tester.enterText(
          find.byKey(const Key('register_confirm_password')), 'StrongPass1!');

      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      expect(
          find.text('This email is already on our database'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('Weak password', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: RegisterScreen(auth: auth),
        ),
      );

      await tester.enterText(find.byKey(const Key('register_password')), 'abc');
      await tester.pumpAndSettle();

      expect(find.text('Needs 8 characters'), findsOneWidget);
      expect(find.text('Needs an uppercase letter'), findsOneWidget);
      expect(find.text('Needs a number'), findsOneWidget);
      expect(find.text('Needs a special character'), findsOneWidget);
    });

    testWidgets('Empty fields', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: RegisterScreen(auth: auth),
        ),
      );

      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      expect(find.text('First name is required'), findsOneWidget);
      expect(find.text('Last name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('This field is required'), findsOneWidget);
    });
  });

  group('User Authentication', () {
    late MockFirebaseAuth auth;
    late MockUserCredential credential;
    late MockUser user;

    setUp(() {
      auth = MockFirebaseAuth();
      credential = MockUserCredential();
      user = MockUser();

      when(() => credential.user).thenReturn(user);
      when(() => user.displayName).thenReturn('John Doe');
      when(() => auth.currentUser).thenReturn(user);
      when(() => auth.signOut()).thenAnswer((_) async {});
    });

    testWidgets('Successful login', (tester) async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: LoginScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('login_email')), 'john@example.com');
      await tester.enterText(
          find.byKey(const Key('login_password')), 'StrongPass1!');

      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pumpAndSettle();

      verify(
        () => auth.signInWithEmailAndPassword(
          email: 'john@example.com',
          password: 'StrongPass1!',
        ),
      ).called(1);

      expect(find.textContaining('Olá'), findsOneWidget);
      expect(find.textContaining('John Doe'), findsOneWidget);
    });

    testWidgets('Login with incorrect password', (tester) async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password',
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: LoginScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('login_email')), 'john@example.com');
      await tester.enterText(
          find.byKey(const Key('login_password')), 'WrongPass1!');

      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Invalid credentials'), findsOneWidget);
      expect(find.text('Welcome to Ecoquest!'), findsOneWidget);
    });

    testWidgets('Login with unregistered email', (tester) async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        FirebaseAuthException(
          code: 'user-not-found',
          message: 'User not found',
        ),
      );

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: LoginScreen(auth: auth),
        ),
      );

      await tester.enterText(
          find.byKey(const Key('login_email')), 'nobody@example.com');
      await tester.enterText(
          find.byKey(const Key('login_password')), 'Whatever1!');

      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Account does not exist'), findsOneWidget);
      expect(find.text('Sign up'), findsOneWidget);
    });

    testWidgets('Login with empty fields', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: LoginScreen(auth: auth),
        ),
      );

      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('Successful logout', (tester) async {
      when(() => auth.currentUser).thenReturn(user);

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: DashboardScreen(auth: auth),
        ),
      );

      await tester.tap(find.byKey(const Key('dashboard_logout')));
      await tester.pumpAndSettle();

      verify(() => auth.signOut()).called(1);
      expect(find.text('Welcome to Ecoquest!'), findsOneWidget);
    });

    testWidgets('Access protected page after logout', (tester) async {
      when(() => auth.currentUser).thenReturn(null);

      await tester.pumpWidget(
        buildTestApp(
          auth: auth,
          home: const SizedBox.shrink(),
        ),
      );

      Navigator.of(tester.element(find.byType(SizedBox)))
          .pushReplacementNamed('/protected-dashboard');
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Ecoquest!'), findsOneWidget);
      expect(find.byKey(const Key('login_submit')), findsOneWidget);
    });
  });
}
