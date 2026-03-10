# 2<sup>nd</sup> Story - Unlocking Eco Achievements

## User Story
> As a student, I want to unlock achievements when I complete eco-friendly actions, so that I feel rewarded and motivated to continue improving my sustainable habits.

## Acceptance Criteria (Gherkin)

Feature: **Achievements System**

```gherkin
Scenario: Unlocking an achievement after completing eco actions
    Given I am logged into the application
    And I have completed the required number of eco actions for a specific milestone
    When the milestone requirement is reached
    Then the system should automatically unlock the corresponding achievement
    And I should see a notification informing me that the achievement was unlocked

Scenario: Viewing achievements without having unlocked any
    Given I am logged into the application
    And I have not completed any eco actions yet
    When I open the achievements page
    Then I should see the list of achievements
    And the achievements should appear as locked
    And I should see descriptions encouraging me to complete challenges in order to unlock them
```

#### User Interface Mockups


**Achievements Page**
```
 ----------------------------------------- 
 |                                       | 
 | ------------------------------------- | 
 | | --------------------------------- | | 
 | | Achievements                      | | 
 | | --------------------------------- | | 
 | |                                   | | 
 | | [ Locked ] First Step             | | 
 | | Complete your first eco challenge | | 
 | |                                   | | 
 | | [ Locked ] Recycling Hero         | | 
 | | Recycle 10 items                  | | 
 | |                                   | | 
 | | [ Unlocked ] Eco Beginner         | | 
 | | Complete 5 eco actions            | | 
 | |                                   | | 
 | | --------------------------------- | | 
 | ------------------------------------- | 
 |                                       | 
 |                   -                   | 
 -----------------------------------------
```

## Value
**Must Have:** This feature motivates users to repeatedly complete eco-friendly actions. By rewarding progress with visible milestones, the app increases engagement and encourages long-term sustainable behavior.

## Effort
3 points

## Notes
- The user must have a registered account.
- The user must be able to complete eco challenges in the app.
- The system tracks completed actions and awards achievements when certain milestones are reached.