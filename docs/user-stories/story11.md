# 11<sup>th</sup> Story - Community Leaderboard

## User Story
> **As a** competitive user, **I want to** view a ranking of users based on their total eco-points, **So that** I can compare my progress with others and feel motivated to climb the ranks.

## Acceptance Criteria (Gherkin)

Feature: **Global and Friends Leaderboard**

```gherkin
Scenario: Accessing the Top 10 Global Ranking
    Given I am on the main navigation menu
    When I tap on the "Leaderboard" icon
    Then the system should display a list of the top 10 users globally
    And the list must be sorted in descending order (highest points first)
    And I should see my own rank highlighted (even if I am not in the top 10)

Scenario: Leaderboard fails to load due to connectivity issues
    Given I have a poor or no internet connection
    When I try to open the "Leaderboard" tab
    Then I should see a "Connection Error" illustration
    And I should see a "Retry" button
    And the system should display the last cached version of the leaderboard if available

Scenario: Automatic update after earning points
    Given I am viewing the Leaderboard
    And I have just earned new "Eco-Points" from a mission
    Then the leaderboard should update my position and total points automatically
    And my new rank should be reflected in the list

Scenario: Respecting user privacy settings
    Given a user has set their profile to "Private"
    When other users view the Global Leaderboard
    Then that user's name should appear as "Anonymous" or be hidden from the public rank
```
## UI Mockup
```
       .--------------------------.
       |        [  ====  ]        |
       |--------------------------|
       |                          |
       |       LEADERBOARD        |
       |       ===========        |
       |                          |
       | .----------------------. |
       | | #1     Martim        | |
       | |      99,500 pts      | |
       | '----------------------' |
       | .----------------------. |
       | | #2      Nuno         | |
       | |      98,500 pts      | |
       | '----------------------' |
       | .----------------------. |
       | | #3     Gonçalo       | |
       | |      97,500 pts      | |
       | '----------------------' |
       | .----------------------. |
       | | #4      Dani         | |
       | |      93,500 pts      | |
       | '----------------------' |
       | .----------------------. |
       | | #900K+  You          | |
       | |      2,500 pts       | |
       | '----------------------' |
       |                          |
       |           (  )           |
       '--------------------------'
```

## Value
Could Have

## Effort
8 points