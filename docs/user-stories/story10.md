# 10<sup>th</sup> Story - Earning Eco-Points

## User Story
> **As an** environmentally conscious user, **I want to** complete specific eco-friendly missions and log them in the app,  **So that** I can earn points and track my positive impact on the planet.

## Acceptance Criteria (Gherkin)

Feature: **Earn Points via Eco-Missions**

```gherkin
Scenario: Successfully completing a "Public Transport" mission
    Given I am logged into my profile
    And I am on the "Missions" dashboard
    And I see the "Ride the Bus" task
    When I upload a photo of my bus ticket
    And I click "Submit"
    Then the system should validate the submission
    And I should see a "Mission Accomplished!" animation
    And the correspondent points should be added to my total balance

Scenario: Mission already completed (Daily limit)
    Given I have already completed the "Ride the Bus" mission today
    And it is a daily task
    When I attempt to log the "Ride the Bus" mission again
    Then I should see a message saying "Mission already completed for today"
    And my point balance should remain the same

Scenario: Missing mission verification
    Given a mission requires "Camera Access" for verification
    When I attempt to "Submit" the mission without uploading a photo
    Then I should see a validation error message
    And the points should not be awarded until a photo is provided

Scenario: Database of missions unavailable
    Given I am on the "Missions" dashboard
    When the system fails to load the predefined "Eco-Missions"
    Then I should see an error message "Unable to load missions,please try again later"
```
## UI Mockup
```
       .--------------------------.
       |        [  ====  ]        |
       |--------------------------|
       |                          |
       |        _MISSIONS_        |
       |       ==========         |
       |                          |
       |    .----------------.    |
       |    |                |    |
       |    | [BUS] • Use a  |    |
       |    |       public   |    |
       |    |       transport|    |
       |    |                |    |
       |    | [CAM] Log act  |    |
       |    |                |    |
       |    |   + 1,250 pts  |    |
       |    |                |    |
       |    |     SUBMIT     |    |
       |    '----------------'    |
       |                          |
       |                          |
       |                          |
       |                          |
       |                          |
       |                          |
       |           (  )           |
       '--------------------------'
```

## Value
Must Have

## Effort
8 points