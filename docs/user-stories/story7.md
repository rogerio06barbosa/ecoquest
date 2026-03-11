# 7<sup>th</sup> Story - Monitor Platform Usage

## Statement
> **As a** user, **I want to** find details specifying the frequency of mobile app usage, **So that** i am aware of my daily usage and the moments I accessed the app, allowing me to adjust my usage according to my preferences.  

## Assumptions / Dependencies
- The user is in the "Usage Monitoring" section of the mobile app.

- The system captures session start and end times to calculate usage frequency.

- If the user has not opened the app for a while and has pending tasks, they receive a push notification: "We miss you! You have 'x' tasks waiting for you."

- The feature includes a "Set limit" option for daily usage.

## Acceptance Criteria (Gherkin)
```gherkin
Scenario: Viewing usage dashboard
    Given I am a logged-in user
    When I navigate to the "Usage Monitoring" section
    Then the system should display my total daily usage time, number of sessions, and a weekly usage chart.

Scenario: Detailed report per day
    Given I am in the "Usage Monitoring" section
    When I select a specific day from the chart
    Then the system should display a detailed report with specific session timestamps.

Scenario: Excessive usage alert
    Given I have defined a daily usage limit
    When my current session duration exceeds that limit
    Then the system should display a friendly alert: "You've been focused for a long time! How about taking a break?"
    And provide options to "Ignore" or "Close App".

Scenario: Inactivity notification
    Given I have not accessed the app for a set period
    And I have "x" pending tasks
    Then the system should send a push notification: "We miss you! You have 'x' tasks waiting for you."
```

## User Interface Mockups
### Dashboard
```text
---------------------------------
      Usage Monitoring

Today's time: 1h 25min | Sessions: 6

Weekly Chart
Mon | ███
Tue | █████
Wed | ██
Thu | ██████
Fri | ████

[ View detailed report ]
---------------------------------
```
### Detailed Report
```text
---------------------------------
       Usage Report

Date: April 20th
Total time: 1h 25min

Sessions:
09:00 - 09:15
12:30 - 12:50
18:10 - 18:40

[ Set daily limit ]
---------------------------------
```
### Excessive Usage Alert 
```text
---------------------------------
⚠ High usage detected

You have been using the app 
for over 2 hours today.

[ Ignore ]  [ Set limit ]
---------------------------------
```

## Value
**Should Have**

The user feels in control of their mobile app usage, gaining a better perspective on how to manage their time spent in the application. This fosters digital well-being and helps the user balance their sustainability goals with healthy usage habits, increasing long-term engagement and satisfaction.

## Effort
8 points
