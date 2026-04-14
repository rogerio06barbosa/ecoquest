# Eco Task App – TPC#3 Acceptance Tests

Story 5: Log Completion of an Eco-Task

## Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Run widget acceptance tests (no device needed, ~2s)
flutter test test/eco_task_acceptance_test.dart --reporter expanded

# 3. Run integration tests (requires running emulator or device)
flutter test integration_test/eco_task_integration_test.dart
```

## Test Coverage

| Scenario | Test file | Tests |
|---|---|---|
| Scenario 1 – Complete a daily task (online) | `test/eco_task_acceptance_test.dart` | 4 |
| Scenario 2 – Complete a task while offline | `test/eco_task_acceptance_test.dart` | 2 |
| General app initialisation | `test/eco_task_acceptance_test.dart` | 3 |
| Scenario 1 (integration) | `integration_test/` | 1 |
| Scenario 2 (integration) | `integration_test/` | 1 |

## Branch

`yourname-tpc3`
