# Contributing to EcoQuest

EcoQuest is a gamified mobile platform that transforms sustainable daily actions into measurable impact through goals, challenges and rewards.

> This project is developed in the context of **LEIC-ES-2025-26** at FEUP. Contributions are currently expected to be made exclusively by **Team 3**.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Repository Layout](#repository-layout)
3. [Getting Started](#getting-started)
4. [Project Structure](#project-structure)
5. [Git Workflow](#git-workflow)
6. [Commit Message Conventions](#commit-message-conventions)
7. [Coding Style](#coding-style)
8. [Testing](#testing)
9. [CI/CD Pipeline](#cicd-pipeline)
10. [User Stories & GitHub Issues](#user-stories--github-issues)
11. [Submitting a Pull Request](#submitting-a-pull-request)

---

## Prerequisites

| Tool | Minimum version | Notes |
|------|----------------|-------|
| Flutter SDK | `3.10.0` (stable channel) | [Install guide](https://docs.flutter.dev/get-started/install) |
| Dart SDK | `3.0.0` (bundled with Flutter) | — |
| Xcode | `15+` | Required for iOS builds (macOS only) |
| Android Studio / SDK | `Flamingo+` | Required for Android builds |
| CocoaPods | `1.14+` | Required for iOS dependency resolution |
| Git | `2.x` | — |

Verify your environment before starting:

```bash
flutter doctor -v
```

All checks should pass (or show only non-critical warnings).

---

## Repository Layout

The repository is organised as follows:

```
ecoquest/                  ← repo root
├── docs/
│   ├── changelog.md
│   ├── images/            ← sprint screenshots, mockups
│   └── user-stories/      ← story1.md … story13.md
├── ecoquest_app/          ← Flutter application (all flutter/dart commands run here)
│   ├── analysis_options.yaml
│   ├── firebase.json
│   ├── pubspec.yaml
│   ├── lib/
│   ├── test/
│   └── ...
└── README.md
```

> **Important:** all `flutter` and `dart` commands must be run from inside `ecoquest_app/`, not from the repo root.

---

## Getting Started

```bash
# 1. Clone the repository
git clone git@github.com:LEIC-ES-2025-26-2LEIC10/T3.git
cd ecoquest

# 2. Move into the Flutter app
cd ecoquest_app

# 3. Install dependencies
flutter pub get

# 4. Install iOS CocoaPods (macOS only)
cd ios && pod install && cd ..

# 5. Run the app on a connected device or emulator
flutter run
```

### Firebase setup

The app uses Firebase (Auth, Firestore, and AI). To run it locally you need a valid `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) placed in the correct platform folders. Ask a team member for the development credentials — **never commit these files**.

---

## Project Structure

```
ecoquest_app/
├── lib/
│   ├── core/              # Shared utilities, constants, theme, routing
│   ├── data/              # Repositories, Firestore data sources, models
│   ├── domain/            # Business logic, use cases, entities
│   │                        (User, EcoTask, Points, Streak, Goal…)
│   ├── presentation/      # Widgets and screens
│   └── main.dart
│
├── test/                  # All tests live here (flat structure)
│   ├── auth_test.dart
│   ├── eco_task_acceptance_test.dart
│   ├── eco_task_integration_test.dart
│   ├── eco_task_model_test.dart
│   ├── onboarding_screen_test.dart
│   ├── register_widgets_test.dart
│   ├── task_tile_test.dart
│   └── user_model_test.dart
│
├── assets/
│   ├── images/
│   └── videos/
│
└── pubspec.yaml
```

### Key dependencies

| Package | Purpose |
|---------|---------|
| `firebase_auth` | User authentication |
| `cloud_firestore` | Database (goals, points, streaks) |
| `firebase_ai` | Gemini-powered AI goal generation |
| `flutter_local_notifications` | Daily/weekly goal reminders |
| `workmanager` | Background task scheduling for notifications |
| `smooth_page_indicator` | Onboarding screen indicators |
| `video_player` | Onboarding video playback |
| `mocktail` | Mocking in tests |

---

## Git Workflow

We follow **GitHub Flow** — a lightweight, branch-based workflow suited for sprint-driven development:

1. **Sync with `main`** before starting any work:

```bash
git fetch origin
git checkout main
git merge origin/main
```

2. **Create a branch** from `main`, named after the type and scope of work:

```bash
git checkout -b <branch-name>
# e.g. feat/leaderboard-screen, fix/points-sync-crash, test/eco-task-model 
# (or something else that you think better describes the branch)
```

3. **Make small, focused commits** as you go.

4. **Push your branch**, then **merge** with `main`, and push `main` (never forget to pull before pushing!):

```bash
git push origin <branch-name>

git checkout main
git pull

git checkout <branch-name>
git merge main
git push # only required if there were any changes in main

git checkout main
git merge <branch-name>
git push
```

5. **Address review feedback** by pushing new commits — do not force-push after a Pull Request is open.


## Coding Style

Enforced automatically with `dart format` and `flutter analyze`. Run both before every push:

```bash
# From ecoquest_app/
dart format .
flutter analyze
```

CI **will fail** on any formatting or analysis issue. Fix them locally first.

### Key conventions

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart).
- Prefer `const` constructors wherever possible.
- Keep widgets small and single-purpose; extract sub-widgets when a `build` method exceeds ~60 lines.
- Domain concepts (`User`, `EcoTask`, `Points`, `Streak`, `Goal`) live in `lib/domain/` — do not access Firestore directly from the presentation layer.
- Avoid magic numbers and strings; define constants in `lib/core/constants/`.
- Use `///` doc comments on all public classes and non-trivial functions.
- Do not suppress lint rules with `// ignore` without a written justification on the same line.

### Linting

The project uses [`flutter_lints`](https://pub.dev/packages/flutter_lints). Custom overrides are in `analysis_options.yaml` at the `ecoquest_app/` root.

---

## Testing

All changes that touch business logic or UI must include tests. Tests live flat in `ecoquest_app/test/` and are named `<subject>_test.dart`.

### Running tests

```bash
# From ecoquest_app/
flutter test
```

With coverage:

```bash
flutter test --coverage
```

### Test types in this project

| File pattern | What it covers |
|-------------|----------------|
| `*_model_test.dart` | Domain model unit tests (pure Dart, no Flutter) |
| `*_widget*_test.dart` | Widget rendering and interaction |
| `*_acceptance_test.dart` | Gherkin-scenario-level acceptance tests |
| `*_integration_test.dart` | Cross-component integration tests |
| `auth_test.dart` | Firebase Auth flows (mocked with `mocktail`) |

### Writing tests

- Use `mocktail` for all dependencies — no real Firebase calls or network requests in tests.
- Acceptance tests must map **directly** to the Gherkin scenarios in `docs/user-stories/`. For example:

```dart
// Covers story4 — "User overachieves the weekly goal"
test('progress bar handles overachievement (1800 / 1500 pts)', () { ... });
```

- Keep test names descriptive enough to read as documentation.

---

## CI/CD Pipeline

Every push to `main` and every Pull Request against `main` triggers the pipeline defined in `.github/workflows/flutter_ci.yml`.

### Checks run on every PR

| Step | Detail |
|------|--------|
| Format check | `dart format --set-exit-if-changed .` |
| Static analysis | `flutter analyze` |
| Tests | `flutter test --coverage` |

**All checks must be green before merging.** Do not merge with a failing CI, even for minor fixes.

### Release tags (sprint milestones)

```bash
git tag v0.1.x   # Sprint 1
git tag v0.2.x   # Sprint 2
git tag v0.3.x   # Sprint 3
git tag v1.x.x   # Final release
git push origin <tag>
```

Distribution builds are triggered automatically on each tag push.

---

## User Stories & GitHub Issues

### Tracking

Requirements are tracked as **GitHub Project items** labelled `user story`. Individual stories are documented in `docs/user-stories/story<N>.md`.

### Writing a user story

Follow the template used in the existing stories:

```
# <N>th Story — <Title>

## User Story
As a <user role>, I want <goal> so that <reason>.

## Acceptance Criteria (Gherkin)
Feature: <Feature name>
  Scenario: <scenario title>
    Given ...
    When ...
    Then ...

## UI Mockup
<wireframe or text-art sketch>

## Value
Must Have | Should Have | Could Have | Won't Have

## Effort
<Fibonacci: 1 2 3 5 8 13 20 40>

## Notes
<any relevant constraints or context>
```

Apply **[INVEST](https://xp123.com/articles/invest-in-good-stories-and-smart-tasks/)** criteria: Independent, Negotiable, Valuable, Estimable, Small, Testable.

### Reporting a bug

Search existing issues before opening a new one. Include:

- **Flutter & Dart version** (`flutter --version`)
- **Device / OS** (e.g. Pixel 9 / Android 15, iPhone 15 / iOS 17.4)
- **Steps to reproduce**
- **Expected vs actual behaviour**
- **Relevant logs or screenshots**

### Requesting a feature

Open an issue with the `enhancement` label. Describe the problem, your proposed solution, and any relevant context.

---

*Happy coding! If anything here is unclear or outdated, open an issue or submit a PR to improve it.*

*Questions? Reach out to the team:*
[António Sousa](mailto:up202407409@edu.fe.up.pt) · [Daniel Sousa](mailto:up202407338@edu.fe.up.pt) · [Francisco Neto](mailto:up202406841@edu.fe.up.pt) · [Gonçalo Azevedo](mailto:up202405164@edu.fe.up.pt) · [Rogério Barbosa](mailto:up202406902@edu.fe.up.pt)