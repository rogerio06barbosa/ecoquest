# 8<sup>th</sup> Story - Point tracking and metrics

## Statement
> **As a** user, **I want to** view and track my eco-friendliness through points and statistics, **so that** I know where I can improve to better help the environment

## Assumptions / Dependencies
- The system already collects (or will collect) the necessary data to calculate user points; 

- There is a system that defines goals for the users;  

- An API will exist so the mobile app can request data from the server;

- A backend server will store and process the data;

- There will be a page or a section where this data will be displayed.


## Scenario 1 – Default behavior

### Description

All users have predefined daily and weekly goals.  
Each goal has a default value (not yet defined), but users may later change them.
Users should also be able to see metrics from previous periods.


### Steps
```gherkin
Scenario: Basic usage
    Given I am on the points page or section
    Then I should see my current points
    And I should see my daily progress compared to the daily goal
    And I should see my weekly progress compared to the weekly goal
```
```gherkin
Scenario: Previous goals
    Given I am on the points page or section
    Then I should see a "See more" button
    When I click it
    Then I should be taken to a new page
    And I should see my previous metrics
```

### User Interface Mockups

**Basic usage**
```
+----------------------------+  
|    Eco Points Dashboard    |  
+----------------------------+
|                 [Settings] |
|                            |
|      Current Points        |
|          1234 pts          |
|                            |
|      Daily Progress        |
|       50 / 250 pts         |
|      [██          ]        |
|                            |
|      Weekly Progress       |
|      1240 / 1500 pts       |
|      [███████████  ]       |
|                            |
|                            |
|        [ See more ]        |  
|                            |
+----------------------------+
```
**Previous goals**
```
+----------------------------+  
|    Eco Points Dashboard    |  
+----------------------------+
| Filters: March 2026        |
|          (weekly view)     |
|       -------------        |
|                            |
|  Week 1 (23/02 -> 01/03)   |
|  Overachieved!             |
|  1800 out of 1500          |
|                            |
|  Week 2 (02/03 -> 08/03)   |
|  Almost there!             |
|  1450 out of 1500          |
|                            |
|  (...)                     |
|                            |
|         [ Go back ]        |  
|                            |
+----------------------------+
```


## Scenario 2 – Advanced usage

### Description  
Users should also be able to add their own specific goals, with their specific needs. For example: a goal only for the weekends, monthly goals, or something like "cycle to work twice a week".


### Steps
```gherkin
Scenario: Manage personal goals
    Given I am on the points page or section
    When I click the settings button
    Then I should see my goals
    And be able to change, add, or remove them
```

### User Interface Mockup
```
+----------------------------+  
|    Eco Points Dashboard    |  
+----------------------------+
|  Current goals:            |
|                            |
|  Daily - 250          [1]  |
|  Weekly - 1500        [1]  |
|  Weekends - 700       [1]  |
|  Mondays - 300        [1]  |
|  Custom name - x      [1]  |
|                            |
|                            |
|                            |
|  [ Add goal ]              |
|                            |
|         [ Go back ]        |  
|                            |
+----------------------------+

[1] refers to an edit button
```

## Value
**Must Have**

This functionality is very valuable for any user, since a "raw" points number doesn't have much meaning by itself. 

By visualizing goals and statistics, users can compare their performance over time (for example, with last week's metrics) and better understand their eco-friendly behavior.

## Effort
8 points