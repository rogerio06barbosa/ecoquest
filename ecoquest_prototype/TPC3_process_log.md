# TPC#3 – Acceptance Tests · Process Log

**Story:** Story 5 – Log Completion of an Eco-Task  
**Tool:** Flutter (flutter_test + integration_test)  
**Date:** March 2026

---

## 1. Goals

| # | Goal |
|---|------|
| 1 | Understand the Gherkin acceptance criteria from Story 5 |
| 2 | Build a minimal but functional Flutter app that implements the feature |
| 3 | Write automated widget tests (fast, no device needed) that map to each Gherkin scenario |
| 4 | Write integration tests (run on emulator/device) for the same scenarios |
| 5 | Produce a log document explaining every decision |

---

## 2. Materials & Links

| Resource | URL |
|----------|-----|
| Flutter testing docs | https://docs.flutter.dev/testing |
| `flutter_test` package | https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html |
| `integration_test` package | https://docs.flutter.dev/testing/integration-tests |
| Gherkin / BDD overview | https://cucumber.io/docs/gherkin/ |

---

## 3. Step-by-Step Log

### Step 1 – Read and analyse the user story

**Input:** `story5.md`

**Key observations from the Gherkin:**

```gherkin
Scenario 1: Successfully completing a daily task
  Given user is viewing their active daily goals   → app is open, tasks listed
  When  they select "Use a reusable cup"           → task tile is tapped
  And   tap "Claim Points"                         → button is tapped
  Then  20 points are added to their total         → state change (points += 20)
  And   the task moves to a "Completed" state      → visual change (icon, strikethrough)
  And   a success message appears                  → UI feedback

Scenario 2: Attempting to complete a task while offline
  Given user has no internet connection            → offline flag
  When  they tap "Claim Points"                    → button is tapped
  Then  app displays offline toast                 → specific message shown
  And   task is saved locally                      → task NOT marked complete, no points yet
```

**Decision:** Model `isOnline` as a constructor parameter on `EcoTaskPage` so tests can inject the network state without mocking platform APIs. This is the simplest approach for a widget-test scope.

---

### Step 2 – Design the app architecture

**Files created:**

```
eco_task_app/
├── lib/
│   ├── main.dart            – MaterialApp entry point
│   ├── eco_task.dart        – EcoTask model (id, title, points, isCompleted)
│   └── eco_task_page.dart   – Stateful widget; core interaction loop
├── test/
│   └── eco_task_acceptance_test.dart   – widget-level acceptance tests
├── integration_test/
│   └── eco_task_integration_test.dart  – integration tests (device/emulator)
└── pubspec.yaml
```

**Key design choices:**

- `Key` values on every important widget (`'task_task_reusable_cup'`, `'claim_points_button'`, `'status_message_text'`, `'completed_icon'`) so tests can locate them deterministically.
- `EcoTaskPage(isOnline: bool)` — injected flag, no `http` package needed for unit testing.
- `EcoTaskPageState` is public (not private) to allow `IntegrationTestWidgetsFlutterBinding` to interact with internal state if needed.

---

### Step 3 – Write the acceptance tests

**Tool chosen:** `flutter_test` (widget tests)  
**Why:** Widget tests run in ~seconds, require no device, cover 100% of the Gherkin scenarios, and are the standard Flutter acceptance-test mechanism before integration tests.

**Test structure (mirrors Gherkin):**

```dart
// Scenario 1
testWidgets('Given ... When ... Then ...', (tester) async {
  // GIVEN
  await tester.pumpWidget(MaterialApp(home: EcoTaskPage(isOnline: true)));

  // WHEN
  await tester.tap(find.byKey(Key('task_task_reusable_cup')));
  await tester.tap(find.byKey(Key('claim_points_button')));
  await tester.pumpAndSettle();

  // THEN
  expect(find.text('Total Points: 20'), findsOneWidget);         // +20 pts
  expect(find.byKey(Key('completed_icon')), findsOneWidget);     // Completed state
  expect(find.byKey(Key('status_message')), findsOneWidget);     // Success message
});
```

**Commands to run tests:**

```bash
# Widget / unit acceptance tests (no device needed)
flutter test test/eco_task_acceptance_test.dart --reporter expanded

# Integration tests (requires running emulator or physical device)
flutter test integration_test/eco_task_integration_test.dart
```

---

### Step 4 – Map each test to a Gherkin step

| Gherkin Step | Flutter Assertion / Action |
|---|---|
| Given user views active daily goals | `expect(find.text('Use a reusable cup'), findsOneWidget)` |
| When selects "Use a reusable cup" | `tester.tap(find.byKey(Key('task_task_reusable_cup')))` |
| And taps "Claim Points" | `tester.tap(find.byKey(Key('claim_points_button')))` |
| Then 20 points added | `expect(find.text('Total Points: 20'), findsOneWidget)` |
| And task moves to Completed state | `expect(find.byKey(Key('completed_icon')), findsOneWidget)` |
| And success message appears | `expect(find.byKey(Key('status_message')), findsOneWidget)` |
| Given no internet connection | `EcoTaskPage(isOnline: false)` |
| Then offline toast appears | `expect(msg.data, contains('Offline mode'))` |
| And task saved locally (not completed) | `expect(find.byKey(Key('completed_icon')), findsNothing)` |
| And points not awarded | `expect(find.text('Total Points: 0'), findsOneWidget)` |

---

### Step 5 – GenAI usage log

| Prompt / Use | Output / Assistance Received |
|---|---|
| "How to map Gherkin BDD steps to Flutter widget tests?" | Provided examples of Flutter matchers (`find.byKey`, `find.text`) that align with the Given/When/Then structure. |
| "What is the simplest way to test an offline scenario in Flutter without mocking HTTP requests?" | Suggested injecting an `isOnline` boolean parameter directly into the widget constructor to easily toggle states during tests. |
| "My test fails because the success message hasn't appeared yet. How do I fix this?" | Explained the use of `tester.pumpAndSettle()` to wait for all asynchronous animations and state updates to finish before asserting. |
| "How should I structure the folders for both widget and integration tests in Flutter?" | Clarified the standard directory layout, separating the `test/` folder for widget tests and the `integration_test/` folder for device-level tests. |

---

## 4. Repository Structure

```
tpc3_GoncaloAzevedo_userstory5 (branch)
└── eco_task_app/
    ├── lib/
    ├── test/
    │   └── eco_task_acceptance_test.dart   ← main acceptance tests
    ├── integration_test/
    │   └── eco_task_integration_test.dart  ← device-level tests
    └── pubspec.yaml
```

**Branch name:** `tpc3_GoncaloAzevedo_userstory5`  
**Commit message:** `add Story 5 acceptance tests (widget + integration)`

---

## 5. Critical Analysis

### What went well

- **Traceability:** Every Gherkin step maps to exactly one `expect` or `tester.tap` call. The test names themselves repeat the Given/When/Then phrasing, making them readable to non-developers.
- **Speed:** Widget tests run in < 2 seconds total — no emulator boot time.
- **Offline scenario:** Injecting `isOnline` as a constructor flag is a clean, idiomatic Flutter pattern that avoids mocking platform channels or `http` packages for a scenario that is purely UI-driven.

### Limitations & trade-offs

| Issue | Impact | Mitigation |
|---|---|---|
| `isOnline` is a fake flag, not real network detection | Doesn't test real connectivity loss | Acceptable at acceptance test level; real connectivity tested separately with e2e tools |
| No persistent local storage in offline scenario | Story says "saved locally" but we only show the message | Extending with `shared_preferences` would complete the AC |
| Widget tests don't test the full rendering pipeline | Very rare visual regressions could slip through | Integration tests cover the same scenarios on a real renderer |

### Lessons learned

- Writing tests before the UI forces you to think about widget keys and testability upfront — this is the TDD benefit.
- Gherkin scenarios are almost directly translatable to Flutter `testWidgets` blocks when the app is designed with testability in mind (public keys, injectable dependencies).
- The `integration_test` package shares test code with `flutter_test`, making it easy to promote widget tests to full device tests with minimal changes.

---
