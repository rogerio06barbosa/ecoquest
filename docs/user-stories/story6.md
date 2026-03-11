# 6<sup>th</sup> Story - User onboarding

## Statement
> **As a** new user, **I want to** find details specifying the features inherent to the mobile app, **So that** I can have the best user experience and know how to make the most of the app.

## Assumptions / Dependencies
- The user is on the home page/main menu after registering and logging in for the first time.

- There is a section dedicated to explaining the app (tutorials or interactive walkthroughs).

- This section is optional; users can skip it to explore the app independently.

- The guide is also available in the app's Help/Settings menu.

## Acceptance Criteria (Gherkin)
```gherkin
Scenario: Display onboarding on first login
    Given I am a new user and I have just logged in for the first time
    When the home screen loads
    Then I should see a welcome screen inviting me to start the "App Guide".

Scenario: Skipping the onboarding
    Given I am on the welcome/onboarding screen
    When I click the "Skip" button
    Then the system should redirect me to the main menu
    And it should not show me the guide automatically again in future sessions.

Scenario: Re-accessing the guide from Settings
    Given I have already skipped or finished the initial guide
    When I navigate to the "Help/Settings" menu and select "Start Guide"
    Then the onboarding tutorial should start again from the first step.

Scenario: Navigating through the tutorial
    Given I have started the "App Guide"
    When I click the "Next" button
    Then the system should show the next feature explanation
    And the step indicator should update (e.g., from "Step 1/4" to "Step 2/4").
```

## User Interface Mockups
### Screen 1 - Welcome/Introduction
```text
---------------------------------
        Welcome to the App

 Discover how to make the 
 most of the application.

 [ Start Guide ]

 [ Skip ]
---------------------------------
```
### Screen 2 - Tutorial Step
```text
---------------------------------
Feature 1: Task Management

Create and track tasks easily.

   (illustrative animation)

[Previous]        [Next]

Step 1/4
---------------------------------
```
### Final Screen
```text
---------------------------------
      All set!

You are now familiar with the
app's main features.

[ Start using ]
---------------------------------
```

## Value
**Should Have**

Capturing the user's attention by providing an interactive guide/onboarding that explains the app's potential in a simple way.

## Effort
5 points
