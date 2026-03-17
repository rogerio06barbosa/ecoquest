# 12<sup>th</sup> Story -  Set Up Backend Database

## User Story
> As a backend developer, I want to set up and configure a database so that user profiles, eco-tasks, and point transactions can be securely stored, updated, and retrieved by the application.

## Acceptance Criteria (Gherkin)

Feature: **Backend Database Setup**

```gherkin
Scenario: Successful connection to the database
    Given the backend server is running
    When it attempts to connect to the configured database
    Then a successful connection is established
    And the database is ready to accept read and write operations

Scenario: Data persistence for user points
    Given a user completes an eco-task
    When the system sends the transaction data to the database
    Then the database stores the record securely
    And the user's total eco-points are updated correctly

Scenario: Data retrieval for the leaderboard
    Given the database contains multiple users with different point totals
    When the application requests the top users
    Then the database returns the user list ordered by points in descending order
```

## Database Schema Mockup
```text
+-------------------+          +-------------------+
|      USERS        |          |     ECO_TASKS     |
+-------------------+          +-------------------+
| id (PK)           |          | id (PK)           |
| name              |          | title             |
| email             |          | point_value       |
| password_hash     |          | task_type         |
| total_points      |          +-------------------+
+-------------------+                   |
         |                              |
         |       +------------------+   |
         +-------| USER_COMPLETIONS |---+
                 +------------------+
                 | id (PK)          |
                 | user_id (FK)     |
                 | task_id (FK)     |
                 | timestamp        |
                 +------------------+
```

## Value
Must Have

## Effort
8 points

## Notes
- Choose a database system that fits our team's skills.

- Passwords must be encrypted for security; never save them as normal, readable text.

- Keep user emails private and secure to protect their personal data.




