# 14<sup>th</sup> Story - User Profile Management

## Statement

> **As an** authenticated user, **I want to** view and manage my profile information, **So that** I can keep my data up to date and personalize my identity within the application.

## Assumptions / Dependencies

* The user is already logged in, and their active session is managed by the `firebase_auth` package.
* **Cloud Firestore** is provisioned with appropriate **Security Rules**, ensuring that an authenticated user can only read and write to their own profile document (e.g., under the `/users/{userId}` path).
* The `firebase_auth`, `cloud_firestore`, `firebase_storage`, `image_picker`, and `cached_network_image` packages are added to `pubspec.yaml` for database operations, file uploads, and image handling.
* Native camera and gallery permissions (iOS/Android) are properly configured in the project configuration files.

## Acceptance Criteria (Gherkin)

```gherkin
Scenario: Successful Profile View
    Given I am authenticated and on the main screen of the application
    When I click on the profile icon in the navigation menu
    Then the system should fetch my profile document from Cloud Firestore and display my data (Name, Email, Photo, and Bio)
    And the information should be cached locally by the Firestore SDK for future offline access.

Scenario: Successful Profile Editing
    Given I am on the profile view screen
    When I click "Edit Profile", modify my Name and Bio, and click "Save"
    Then the system must securely update my profile document in Cloud Firestore using the Firebase SDK
    And display a visual success feedback: "Profile updated successfully!".

Scenario: Attempting to Save with Invalid Fields
    Given I am in profile editing mode
    When I clear the mandatory "Name" field and try to save the changes
    Then the system must not trigger the update operation to Cloud Firestore
    And it should display an error message below the field indicating "Name cannot be empty".

Scenario: Profile Picture Update
    Given I am in profile editing mode
    When I click on the avatar and select a new image from the device gallery
    Then the application should asynchronously upload the image file to Firebase Storage
    And update the user's profile photo URL in Cloud Firestore
    And instantly update the photo thumbnail in the user interface.

```

## User Interface Mockups

### Screen 1 - User Profile (View Mode)

```text
---------------------------------
            My Profile

        [ (Profile Photo) ]
           John Doe
       john.doe@email.com

   Bio:
   Tech enthusiast and Flutter 
   developer.

        [ Edit Profile ]
        [ Log Out ]
---------------------------------

```

### Screen 2 - Edit Profile (Edit Mode)

```text
---------------------------------
          Edit Profile

     [ (Photo) Change Photo ]

   Name:
   [ John Doe                    ]

   Bio:
   [ Tech enthusiast and Flutt... ]

        [ Save Changes ]
        [ Cancel ]
---------------------------------

```

## Value

**Must Have**

This feature is fundamental for retention and personalization within the ecosystem, establishing the user identity baseline required for future social or transactional features in the app.

## Effort

5 points