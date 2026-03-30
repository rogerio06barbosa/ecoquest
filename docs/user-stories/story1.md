# 1<sup>st</sup> Story - User Registration & Authentication

## User Story
> As a new user, I want to create an account so that I can track my eco friendlyness. Logging in and out must also exist.

## Acceptance Criteria (Gherkin)

Feature: **User Registration**

```gherkin
Scenario: Successful registration
    Given I am on the registration page
    When I insert valid name, email and password
    And I click "Register"
    Then my account should be created
    And I should be redirected to the dashboard

Scenario: Invalid email format
    Given I am on the registration screen
    When I insert an invalid email format
    Then I should see a validation error message

Scenario: Email already exists
    Given I am on the registration page
    When I insert an email already registered
    Then I should see an error message
    And I should see a link to the login page

Scenario: Weak password
    Given I am on the registration screen
    When I insert a weak password
    Then I should see how to improve it
    
Scenario: Empty fields
    Given I am on the registration screen
    When I press the "Create account" button without filling in any of the fields
    Then I should see red text marking the required fields
```

Feature: **User Authentication**

```gherkin
Scenario: Successful login
    Given I am on the login screen
    When I enter a valid registered email
    And I enter the correct password
    And I press the "Login" button
    Then I should be redirected to the dashboard
    And I should see my name displayed

Scenario: Login with incorrect password
    Given I am on the login screen
    When I enter a valid registered email
    And I enter an incorrect password
    And I press the "Login" button
    Then I should see an error message saying "Invalid credentials"
    And I should remain on the login screen

Scenario: Login with unregistered email
    Given I am on the login screen
    When I enter an email that is not registered
    And I enter any password
    And I press the "Login" button
    Then I should see an error message saying "Account does not exist"
    And I should be presented with the option to create an account

Scenario: Login with empty fields
    Given I am on the login screen
    When I press the "Login" button without filling in the fields
    Then I should see red text marking the required fields

Scenario: Successful logout
    Given I am logged into the application
    When I press the "Logout" button
    Then I should be redirected to the login screen
    And my session should be terminated

Scenario: Access protected page after logout
    Given I have logged out
    When I try to access the dashboard directly
    Then I should be redirected to the login screen
```

## Value
Must Have

## Effort
8 points

## Notes
- Password must be hashed (maybe with a salt)
- Email validation required