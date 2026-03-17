# 5<sup>th </sup> Story - Log Completion of an Eco-Task

## User Story
> As an eco-conscious user, I want to mark a specific daily or weekly sustainability task as "complete" so that I can earn the associated eco-points and climb the leaderboard.

## Acceptance Criteria (Gherkin)

Feature: **Complete an Eco-Task**

```gherkin
Scenario: Successfully completing a daily task
    Given the user is viewing their active daily goals
    When they select "Use a reusable cup"
    And tap "Claim Points"
    Then 20 points are added to their total
    And the task visually moves to a "Completed" state
    And a success message appears

Scenario: Attempting to complete a task while offline
    Given the user has no internet connection
    When they tap "Claim Points" for a task
    Then the app displays a toast message saying "Offline mode: Task saved. Points will sync when connection is restored"
    And the task is saved locally on the device until the network returns
```

## UI Mockup

```text
+------------------------------------+
|           Today's Goals            |
+------------------------------------+
| [ ] Use a reusable cup     +20 pts |
| [ ] Walk to work           +50 pts |
|                                    |
|        [ CLAIM POINTS ]            |
+------------------------------------+
```

## Value
Must Have

## Effort
8 points

## Notes
- A backend database of tasks exists with assigned point values (e.g., "Recycle a plastic bottle" = 10 pts).

- The system can accurately timestamp task completions to count them toward the correct day/week.

- This is the core interaction loop of the application. Without the ability to complete goals, the gamification and monitoring aspects cannot function.