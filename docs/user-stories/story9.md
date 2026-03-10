# 9<sup>th</sup> Story - Notifications

## Statement
> **As a** user, **I want to** receive notifications **so that** I can be reminded when to perform environmentally friendly activities.

## Assumptions / Dependencies
- The mobile app must be, in some way, running in the background


## Scenario 1 – Failing to hit the marks

### Description

The user has been failing to hit their daily goal for 3 days straight. The app needs to remind them


### Steps
```gherkin
Scenario: Consistently low daily scores
    Given I have not reached my daily goal for three consecutive days
    Then I should receive a notification encouraging me to improve
```

### User Interface Mockup (notification)

```
+----------------------------+  
| +------------------------+ |
| | EcoQuest:              | |
| | Hey, you haven't       | |
| | reached the daily goal | |
| | in a while. It's time  | |
| | to get back on track!  | |
| +------------------------+ |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
+----------------------------+
```


## Scenario 2 – Excellent performance

### Description  
The user may receive a notification, at the end of the week, telling them they're doing a great job!


### Steps
```gherkin
Scenario: Excellent performance
    Given I am achieving my goals
    When the week ends
    Then I should receive a notification telling me so
```

### User Interface Mockup (notification)
```
+----------------------------+  
| +------------------------+ |
| | EcoQuest:              | |
| | Congratulations!       | |
| | You've reached all of  | |
| | your goals!            | |
| | Keep it up! :)         | |
| +------------------------+ |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
|                            |
+----------------------------+
```

## Value
**Should have**

Users should have the **option** to receive **notifications**. If a user stops hitting their goals, the app should send a notification, so that they can "try harder" (or change their goals). 

On the other hand, if a user hits all their goals, the app should send a weekly notification congratulating them.

All of this helps to ensure that users continue interacting with our app.

## Effort
5 points