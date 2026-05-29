# ChangeLog

`All apk versions of this project are documented in this file.`

## [1.2.0] - [Unreleased]

### Added
- User Profile page with personal metrics and statistics.
- Community Leaderboard ranking users by total points.
- Managing a Friends List — search, add, and view friends.
- Eco-Points Verification system.
- Allow users to undo task completion.
- Daily goals congratulatory notification.
- 3-day inactivity notification.
- Streak resets automatically when opening the dashboard after a missed day.
- CONTRIBUTING.md guidelines.
- Unit tests for AI service and streak utilities.

### Changed
- Streak logic extracted into reusable utilities shared between task claiming and dashboard.
- AI service refactored for testability using function injection.

### Fixed
- Forgot Password flow on login screen.

## [1.1.0] - 2026-05-04

### Added
- Initial User Onboarding.
- Notifications for daily and weekly goals.
- AI-powered eco-task and quiz generation via Gemini.
- Unlocking Eco Achievements and badges.
- Market Study.
- Stay logged-in across sessions.

### Changed
- Minor changes on design of splash screen.

### Fixed


## [1.0.0] - 2026-04-21

### Added
- User Registration & Authentication.
- Earning Eco-Points when a task is completed.
- Log Completion of an Eco-Task.
- Set Up Backend Database (Firebase Firestore & Auth).
- First functional app skeleton and prototype.
