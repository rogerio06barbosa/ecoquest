import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ecoquest_app/screens/dashboard_screen.dart';
import 'package:ecoquest_app/screens/login_screen.dart';
import 'package:ecoquest_app/screens/register_screen.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

class FakeAuthCredential extends Fake implements AuthCredential {}

class FakeUserCredential extends Fake implements UserCredential {}

class FakeUser extends Fake implements User {}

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

class ProtectedDashboardGate extends StatelessWidget {
  final FirebaseAuth auth;
  const ProtectedDashboardGate({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    if (auth.currentUser == null) return LoginScreen(auth: auth);
    return DashboardScreen(auth: auth);
  }
}

Widget buildTestApp({required FirebaseAuth auth, required Widget home}) {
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
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FirebasePlatform.instance = MockFirebasePlatform();
    await Firebase.initializeApp();

    registerFallbackValue(FakeAuthCredential());
    registerFallbackValue(FakeUserCredential());
    registerFallbackValue(FakeUser());
  });

  group('Login Screen UI & Logic', () {
    late MockFirebaseAuth auth;
    late MockUser user;

    setUp(() {
      auth = MockFirebaseAuth();
      user = MockUser();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('test_uid');
    });

    testWidgets('Login screen renders title', (tester) async {
      await tester
          .pumpWidget(buildTestApp(auth: auth, home: LoginScreen(auth: auth)));
      expect(find.text('Log in'), findsOneWidget);
    });

    testWidgets('Successful login calls signInWithEmailAndPassword',
        (tester) async {
      when(() => auth.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => MockUserCredential());

      await tester
          .pumpWidget(buildTestApp(auth: auth, home: LoginScreen(auth: auth)));

      await tester.enterText(
          find.byKey(const Key('login_email')), 'test@example.com');
      await tester.enterText(
          find.byKey(const Key('login_password')), 'Password123!');

      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pump();

      verify(() => auth.signInWithEmailAndPassword(
            email: 'test@example.com',
            password: 'Password123!',
          )).called(1);
    });
  });

  group('Register Screen UI', () {
    late MockFirebaseAuth auth;
    late MockUser user;

    setUp(() {
      auth = MockFirebaseAuth();
      user = MockUser();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('test_uid');
    });

    testWidgets('Register screen renders title', (tester) async {
      await tester.pumpWidget(
          buildTestApp(auth: auth, home: RegisterScreen(auth: auth)));
      expect(find.text('Create an account'), findsOneWidget);
    });

    testWidgets('Register screen has all required fields', (tester) async {
      await tester.pumpWidget(
          buildTestApp(auth: auth, home: RegisterScreen(auth: auth)));

      expect(find.byKey(const Key('register_first_name')), findsOneWidget);
      expect(find.byKey(const Key('register_last_name')), findsOneWidget);
      expect(find.byKey(const Key('register_email')), findsOneWidget);
      expect(find.byKey(const Key('register_password')), findsOneWidget);
      expect(
          find.byKey(const Key('register_confirm_password')), findsOneWidget);
      expect(find.byKey(const Key('register_submit')), findsOneWidget);
    });

    testWidgets('Valid password shows Valid in requirements', (tester) async {
      await tester.pumpWidget(
          buildTestApp(auth: auth, home: RegisterScreen(auth: auth)));

      await tester.enterText(
          find.byKey(const Key('register_password')), 'StrongPass1!');
      await tester.pump();

      expect(find.text('Valid'), findsOneWidget);
    });
  });

  group('DashboardScreen UI & Logic', () {
    late MockFirebaseAuth auth;
    late MockUser user;

    setUp(() {
      auth = MockFirebaseAuth();
      user = MockUser();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('test_uid');
    });

    testWidgets('Dashboard shows logout button', (tester) async {
      await tester.pumpWidget(
          buildTestApp(auth: auth, home: DashboardScreen(auth: auth)));
      await tester.pump();

      expect(find.byKey(const Key('dashboard_logout')), findsOneWidget);
    });

    testWidgets('Successful logout calls signOut', (tester) async {
      when(() => auth.signOut()).thenAnswer((_) async {});

      await tester.pumpWidget(
          buildTestApp(auth: auth, home: DashboardScreen(auth: auth)));
      await tester.pump();

      await tester.tap(find.byKey(const Key('dashboard_logout')));
      await tester.pump();

      verify(() => auth.signOut()).called(1);
    });
  });
}
