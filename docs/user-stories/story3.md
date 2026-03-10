# 3<sup>rd</sup> Story - Managing a Friends List

## User Story
> As a user of the ecoQuest app, I want to add friends to my friends list, so that I can compare progress and stay motivated to complete more eco-friendly actions.

## Acceptance Criteria (Gherkin)

Feature: **Friends List Management**

```gherkin
Scenario: Adding a friend successfully
    Given I am logged into the application
    And I am on the friends list screen
    When I search for another user
    And I press the "Add Friend" button
    Then the system should add that user to my friends list
    And the friend should appear in my list of connections

Scenario: Attempting to add a friend who is already in the list
    Given I am logged into the application
    And the user is already in my friends list
    When I try to add the same user again
    Then the system should prevent the duplication
    And I should see a message informing me that the person is already added
```

#### User Interface Mockups

**Friends List Screen**
```
 --------------------------------- 
 |                               | 
 | ----------------------------- | 
 | | ------------------------- | | 
 | | Friends                   | | 
 | | ------------------------- | | 
 | |                           | | 
 | | Search users:             | | 
 | | [ Miguel Silva ]          | | 
 | |                           | | 
 | | [ Add Friend ]            | | 
 | |                           | | 
 | | ------------------------- | | 
 | | Your Friends              | | 
 | |                           | | 
 | | Ana Costa                 | | 
 | | Miguel Silva              | | 
 | | João Pereira              | | 
 | | ------------------------- | | 
 | ----------------------------- | 
 |                               | 
 |               -               | 
 ---------------------------------
```

## Value
**Should Have:** A friends list introduces social interaction and competition, which increases user engagement and encourages people to stay active in the app for longer periods.

## Effort
5 points

## Notes
- The application depends on a user database that stores profiles.
- Users must be able to search for other users.
- The system must prevent duplicate friends in the list.