# 4<sup>th </sup> Story - Track Daily and Weekly Eco-Goals Progress

## User Story
> As an eco-conscious user, I want to view my daily and weekly progress toward my point goals so that I can see how close I am to achieving them and stay motivated to do more sustainable tasks.

## Acceptance Criteria (Gherkin)

Feature: **Track Eco-Goal Progress**

```gherkin
Scenario: Viewing current active progress
    Given the user has completed tasks worth 50 points today and 1240 points this week 
    When they navigate to the Eco Points Dashboard 
    Then the daily progress bar displays "50 / 250 pts"
    And the weekly progress bar displays "1240 / 1500 pts"

Scenario: User overachieves the weekly goal
    Given the user's weekly goal is 1500 pts
    When the user earns 1800 pts in Week 1
    Then the progress UI should not break 
    And it should display "Over achieved!" and show "1800 out of 1500"
```


## UI Mockup

**Cenário Normal (Dashboard):**
```text

+------------------------------------+
|       Eco Points Dashboard         |
+------------------------------------+
|                        [Settings]  |
|                                    |
|       Current Points               |
|       1234 pts                     |
|                                    |
|       Daily Progress               |
|       50 / 250 pts                 |
|       [##        ]                 |
|                                    |
|       Weekly Progress              |
|       1240 / 1500 pts              |
|       [########  ]                 |
|                                    |
|           [ See more ]             |
+------------------------------------+
```


**Cenário Excecional (Objetivo Ultrapassado):**
```text
+------------------------------------+
|       Eco Points Dashboard         |
+------------------------------------+
| Filters: March 2026                |
|          (weekly view)             |
|          ------------              |
|                                    |
|   Week 1 (23/02 -> 01/03)          |
|   Over achieved!                   |
|   1800 out of 1500                 |
|                                    |
|           [ Go back ]              |
+------------------------------------+
```

## Value
Must Have 

## Effort
5 points

## Notes
- User has a registered account and is logged in.
- The system has predefined daily (e.g., 250 pts) and weekly (e.g., 1500 pts) targets.
- Points from completed tasks are successfully synced to the user's profile.