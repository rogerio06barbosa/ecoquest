# EcoQuest Development Report

Welcome to the documentation of EcoQuest!

This Software Development Report, tailored for LEIC-ES-2025-26, provides comprehensive details about EcoQuest — from a high-level vision down to low-level implementation decisions.

It is organised by the following activities:

- [Business Modelling](#business-modelling)
  - [Product Vision](#product-vision)
  - [Features and Assumptions](#features-and-assumptions)
- [Requirements](#requirements)
  - [User Stories](#user-stories)
  - [Domain Model](#domain-model)
- [Architecture and Design](#architecture-and-design)
  - [Logical Architecture](#logical-architecture)
  - [Physical Architecture](#physical-architecture)
  - [Functional Prototype](#functional-prototype)
- [Project Management](#project-management)
  - [Sprint 0](#sprint-0)
  - [Sprint 1](#sprint-1)
  - [Sprint 2](#sprint-2)
  - [Sprint 3](#sprint-3)
  - [Final Release](#final-release)
- [AI](#ai)
- [Happiness Meter](#happiness-meter)

Contributions are currently expected to be made exclusively by the initial team, but we may open them to the community after the course ends — in all areas: requirements, technologies, development, experimentation, testing, etc.

Please contact us!

| Name | Email |
|---|---|
| António Sousa | up202407409@edu.fe.up.pt |
| Daniel Sousa | up202407338@edu.fe.up.pt |
| Francisco Neto | up202406841@edu.fe.up.pt |
| Gonçalo Azevedo | up202405164@edu.fe.up.pt |
| Rogério Barbosa | up202406902@edu.fe.up.pt |

---

## Business Modelling

### Product Vision
<!-- 
Start by defining a clear and concise product vision for your app, to help members of the team, contributors, and users into focusing their often disparate views into a concise, visual, and short textual form. 

The vision should provide a "high concept" of the product for marketers, developers, and managers.

A product vision describes the essential of the product and sets the direction to where a product is headed, and what the product will deliver in the future. 

**We favor a catchy and concise statement, ideally one sentence.**

We suggest you use the product vision template described in the following link:
* [How To Create A Convincing Product Vision To Guide Your Team, by uxstudioteam.com](https://uxstudioteam.com/ux-blog/product-vision/)

To learn more about how to write a good product vision, please read:
* [Vision, by scrumbook.org](http://scrumbook.org/value-stream/vision.html)
* [Product Management: Product Vision, by ProductPlan](https://www.productplan.com/glossary/product-vision/)
* [20 Inspiring Vision Statement Examples (2019 Updated), by lifehack.org](https://www.lifehack.org/articles/work/20-sample-vision-statement-for-the-new-startup.html)
-->

**EcoQuest** is a gamified mobile platform that transforms sustainable daily actions into measurable impact through goals, challenges and rewards.

Its aim is to motivate students and young adults to adopt sustainable habits by turning environmentally responsible actions into measurable progress and competitive challenges. Through points, weekly goals, and rankings, users are encouraged to continuously improve their environmental footprint.

The long-term vision is to create a community-driven sustainability ecosystem within universities, where small daily actions collectively create meaningful impact.

### Features and Assumptions

#### Core Features

| Feature | Description |
|---|---|
| User Registration & Authentication | Account creation and secure login |
| Daily & Weekly Goals | Users can complete predefined sustainability tasks |
| Points System | Each completed action grants points based on its environmental impact |
| Progress Tracking Dashboard | Visual overview of goals and accumulated points |
| Leaderboard | Ranking of users based on total points |

#### Secondary Features

| Feature | Description |
|---|---|
| AI Goal Generation | Uses Gemini AI to generate personalised sustainability goals |
| Achievements & Badges | Gamified rewards for consistency and milestones |
| Notifications | Reminders for daily/weekly goals via background scheduling |
| Profile Page | Personal metrics, statistics, and streaks |
| Friend List | Connect with other users and compare progress |

#### Assumptions
<!-- 
Indicate an  initial/tentative list of high-level features - high-level capabilities or desired services of the system that are necessary to deliver benefits to the users.
 - Feature XPTO - a few words to briefly describe the feature
 - Feature ABCD - ...
...

Optionally, indicate an initial/tentative list of assumptions that you are doing about the app and dependencies of the app to other systems.
-->

- Users are primarily university students.
- An internet connection is required for synchronization.
- The app is developed in Flutter for cross-platform support (Android & iOS).
- Backend services are cloud-hosted via Firebase (Auth, Firestore, AI).

---

## Requirements

### User Stories
<!-- 
In this section you should describe all kinds of requirements for your module: functional and non-functional requirements.

For LEIC-ES-2025-26, the requirements will be gathered and documented as user stories. 

Please add in this section a concise summary of all the user stories (not each user story!).

**User stories as GitHub Project Items**
The user stories themselves should be created and described as items in your GitHub Project with the label "user story". 

A user story is a description of a desired functionality told from the perspective of the user or customer. A starting template for the description of a user story is *As a < user role >, I want < goal > so that < reason >.*

Name the item with either the full user story or a shorter name (recommended). In the “comments” field, add relevant notes, mockup images, and acceptance test scenarios, linking to the acceptance tests when available, and finally estimate value and effort.

**INVEST in good user stories**. 
You may add more details after, but the shorter and complete, the better. In order to decide if the user story is good, please follow the [INVEST guidelines](https://xp123.com/articles/invest-in-good-stories-and-smart-tasks/).

**User interface mockups**.
After the user story text, you should add a draft of the corresponding user interfaces, a simple mockup or draft, if applicable.

**Acceptance tests**.
For each user story you should write also the acceptance tests (textually in [Gherkin](https://cucumber.io/docs/gherkin/reference/)), i.e., a description of scenarios (situations) that will help to confirm that the system satisfies the requirements addressed by the user story.

**Value and effort**.
At the end, it is good to add a rough indication of the value of the user story to the customers (e.g. [MoSCoW](https://en.wikipedia.org/wiki/MoSCoW_method) method) and the team should add an estimation of the effort to implement it using points in a kind-of-a Fibonnacci scale (1,2,3,5,8,13,20,40, no idea).

-->

> Full user stories are documented as GitHub Project items labelled `user story` ([`See user stories`](docs/user-stories/)).

| # | Title | Value | Effort |
|---|---|---|---|
| [1](docs/user-stories/story1.md) | User Registration & Authentication | Must Have | 8 pts |
| [2](docs/user-stories/story2.md) | Unlocking Eco Achievements | Must Have | 3 pts |
| [3](docs/user-stories/story3.md) | Managing a Friends List | Should Have | 5 pts |
| [4](docs/user-stories/story4.md) | Track Daily and Weekly Eco-Goals Progress | Must Have | 5 pts |
| [5](docs/user-stories/story5.md) | Log Completion of an Eco-Task | Must Have | 8 pts |
| [6](docs/user-stories/story6.md) | User Onboarding | Should Have | 5 pts |
| [7](docs/user-stories/story7.md) | Monitor Platform Usage | Should Have | 8 pts |
| [8](docs/user-stories/story8.md) | Point Tracking and Metrics | Must Have | 8 pts |
| [9](docs/user-stories/story9.md) | Notifications | Should Have | 5 pts |
| [10](docs/user-stories/story10.md) | Earning Eco-Points | Must Have | 8 pts |
| [11](docs/user-stories/story11.md) | Community Leaderboard | Could Have | 8 pts |
| [12](docs/user-stories/story12.md) | Set Up Backend Database | Must Have | 8 pts |
| [13](docs/user-stories/story13.md) | AI API Integration | Must Have | 8 pts |

The core user-facing loop is: register → complete eco-tasks → earn points → track progress → climb the leaderboard. Supporting this loop are achievements and streaks (for motivation), notifications (for re-engagement), and a friends list (for social comparison). New users are guided through the app via an optional onboarding flow. On the technical side, stories 12 and 13 establish the Firebase backend and Gemini AI integration that the rest of the app depends on.

---

### Domain Model
<!-- 
To better understand the context of the software system, it is useful to have a simple UML class diagram with all and only the key concepts (names, attributes) and relationships involved of the problem domain addressed by your app. 
Also provide a short textual description of each concept (domain class). 

Example:
 <p align="center" justify="center">
  <img src="https://github.com/FEUP-LEIC-ES-2022-23/templates/blob/main/images/DomainModel.png"/>
</p>
-->

The core domain concepts of EcoQuest are:

**User** — Represents a registered user of the system.

**EcoTask** — A sustainability action that a user can complete to earn points.

**Goal** — A daily or weekly target composed of one or more EcoTasks.

**Achievement** — A badge unlocked when a user reaches a specific milestone.

**UML**

![`UML`](docs/images/UML.png)

---

## Architecture and Design
<!--
The architecture of a software system encompasses the set of key decisions about its organization. 

A well written architecture document is brief and reduces the amount of time it takes new programmers to a project to understand the code to feel able to make modifications and enhancements.

To document the architecture requires describing the decomposition of the system in their parts (high-level components) and the key behaviors and collaborations between them. 

In this section you should start by briefly describing the components of the project and their interrelations. You should describe how you solved typical problems you may have encountered, pointing to well-known architectural and design patterns, if applicable.
-->

EcoQuest is a Flutter mobile application backed by Firebase. The codebase follows a simple layered structure separating UI, business logic, and data concerns, without the overhead of full clean architecture.


### Logical Architecture
<!--
The purpose of this subsection is to document the high-level logical structure of the code (Logical View), using a UML diagram with logical packages, without the worry of allocating to components, processes or machines.

It can be beneficial to present the system in a horizontal decomposition, defining layers and implementation concepts, such as the user interface, business logic and concepts.

Example of _UML package diagram_ showing a _logical view_ of the Eletronic Ticketing System (to be accompanied by a short description of each package):

![LogicalView](https://user-images.githubusercontent.com/9655877/160585416-b1278ad7-18d7-463c-b8c6-afa4f7ac7639.png)
-->

The system is organized into four logical layers:

| Layer | Package | Responsibility |
|---|---|---|
| **Presentation** | `screens/`, `widgets/` | UI screens and reusable components — no business logic |
| **Service** | `models/services/` | Firebase business logic, one service per domain |
| **Domain** | `models/` | Core data models and entities |
| **Infrastructure** | Firebase (Firestore, Auth) | Persistence, authentication, and notifications |

![LogicalView](docs/images/logical_architecture.png)

**Presentation layer** (`screens/`, `widgets/`)
Screens handle full-page navigation flows — `dashboard`, `eco_task_page`, `achievements`, `friends`, `leaderboard`, `ai_dashboard`, `login`, `register`, `onboarding`, `splash`, and `forgot_password`. Widgets are reusable components (`achievement_card`, `task_tile`, `quiz_dialog`, etc.) shared across screens. The `widgets/register/` sub-package groups form validation components specific to the registration flow.

**Service layer** (`models/services/`)
Each service encapsulates Firestore reads/writes and business rules for a single domain: `achievement_service`, `friends_service`, `leaderboard_service`, `quiz_service`, `ai_service`, and `notification_service`. Screens interact with Firebase exclusively through these services.

**Domain layer** (`models/`)
Plain Dart classes representing core entities: `UserModel`, `EcoTask`, `AchievementModel`, `FriendModel`, and `FriendRequestModel`. No Firebase or Flutter dependencies at this layer.

**Infrastructure layer** (Firebase)
Firestore is the primary data store (see [Database Schema](#database-schema)). Firebase Auth handles user identity.


### Physical Architecture
<!--
The goal of this subsection is to document the high-level physical structure of the software system (machines, connections, software components installed, and their dependencies) using UML deployment diagrams (Deployment View) or component diagrams (Implementation View), separate or integrated, showing the physical structure of the system.

It should describe also the technologies considered and justify the selections made. Examples of technologies relevant for ESOF are, for example, frameworks for mobile applications (such as Flutter).

Example of _UML deployment diagram_ showing a _deployment view_ of the Eletronic Ticketing System (please notice that, instead of software components, one should represent their physical/executable manifestations for deployment, called artifacts in UML; the diagram should be accompanied by a short description of each node and artifact):

![DeploymentView](https://user-images.githubusercontent.com/9655877/160592491-20e85af9-0758-4e1e-a704-0db1be3ee65d.png)
-->

The system is composed of two main nodes:

**Mobile Client (Flutter app)** — runs on Android and iOS devices. Handles all UI, local notifications, and background scheduling via `workmanager`.

**Firebase Cloud (Backend-as-a-Service)** — provides:
- **Firebase Auth** — user authentication
- **Cloud Firestore** — database for goals, points, and streaks
- **Firebase AI (Gemini)** — AI-powered goal generation

#### Key dependencies

| Package | Purpose |
|---|---|
| `firebase_auth` | User authentication |
| `cloud_firestore` | Database |
| `firebase_ai` | Gemini-powered AI goal generation |
| `flutter_local_notifications` | Daily/weekly reminders |
| `workmanager` | Background task scheduling |
| `smooth_page_indicator` | Onboarding screen indicators |
| `video_player` | Onboarding video playback |
| `mocktail` | Mocking in tests |

![Physical Architecture](docs/images/physical_architecture.png)

### Functional Prototype
<!--
To help on validating all the architectural, design and technological decisions made, we usually implement a functional prototype, a thin vertical slice of the system integrating as much technologies as we can.

In this subsection please describe which feature, or part of it, you have implemented, and how, together with a snapshot of the user interface, if applicable.

At this phase, instead of a complete user story, you can simply implement a small part of a feature that demonstrates thay you can use the technology, for example, show a screen with the app credits (name and authors).
-->

The functional prototype was developed during Sprint 1 and validated the core technology decisions before the full feature set was built.

The prototype integrated the three main layers of the stack in a single working vertical slice:

- **Firebase Authentication** — user registration and login working end-to-end, with the authenticated user's name displayed on the dashboard
- **Cloud Firestore** — user data persisted and retrieved from the database
- **Flutter UI** — navigation between screens and a working dashboard

The notification system was also prototyped in this phase, with a dedicated test area on the dashboard used to validate local notification delivery before integrating it into the actual goal flow.

![Functional Prototype](docs/images/prototype.png)

---

## Project Management
<!--
Software project management is the art and science of planning and leading software projects, in which they are planned, implemented, monitored and controlled.

In the context of ESOF, we recommend each team to adopt a set of project management practices and tools capable of registering tasks, assigning tasks to team members, adding estimations to tasks, monitor tasks progress, and therefore being able to track their projects.

Common practices of managing agile software development with Scrum are: backlog management, release management, estimation, Sprint planning, Sprint development, acceptance tests, and Sprint retrospectives.

You can find below information and references related with the project management: 

* Backlog management: Product backlog and Sprint backlog in a [Github Projects board](https://github.com/orgs/FEUP-LEIC-ES-2023-24/projects/64);
* Release management: [v0](#), v1, v2, v3, ...;
* Sprint planning and retrospectives: 
  * plans: screenshots of Github Projects board at begin and end of each Sprint;
  * retrospectives: meeting notes in a document in the repository, addressing the following questions:
    * Did well: things we did well and should continue;
    * Do differently: things we should do differently and how;
    * Puzzles: things we don’t know yet if they are right or wrong;
    * list of a few improvements to implement next Sprint;

-->

Sprint boards are tracked on [GitHub Projects](https://github.com/orgs/FEUP-LEIC-ES-2023-24/projects/64). Each sprint section includes a board screenshot at the beginning and end, and a retrospective covering:

- **Did well** — things to continue
- **Do differently** — adjustments and how
- **Puzzles** — open questions
- **Improvements** — actions for the next sprint

<!-- 
(Not used)
Release tags follow the scheme: `v0.1.x` (Sprint 1) · `v0.2.x` (Sprint 2) · `v0.3.x` (Sprint 3) · `v1.x.x` (Final release). 
-->

---

### Sprint 0

No board state was recorded for this sprint.

---

### Sprint 1

**End**

![Sprint 1 scrumboard](docs/images/sprint-1_end.png)

**Completed**

| Issue | Title |
|---|---|
| [#4](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/4) | First App Skeleton/Prototype |
| [#2](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/2) | User Registration & Authentication |
| [#13](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/13) | Earning Eco-Points |
| [#15](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/15) | Set Up Backend Database |
| [#8](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/8) | Log Completion of an Eco-Task |

**Not completed**

- [#11](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/11) Point Tracking and Metrics
- [#7](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/7) Track Daily and Weekly Eco-Goals Progress
- [#3](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/3) EcoQuest Vision & Readme Documentation
- [#9](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/9) User Onboarding
- [#12](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/12) Notifications
- [#10](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/10) Monitor Platform Usage

**Retrospective**

The sprint successfully delivered the project's core foundation: authentication, database setup, eco-task logging, and the eco-points backend were all accepted before the April 13<sup>th</sup> deadline.

6 of 11 planned items were not completed. The unfinished items were predominantly UI-facing and integration-heavy features — the progress dashboard (#11, #7), onboarding flow (#9), notifications (#12), and platform monitoring (#10) — which required more groundwork than was available after establishing the backend. These carried into Sprint 2.

---

### Sprint 2

**End**

![Sprint 2 scrumboard](docs/images/sprint-2_end.png)

**Completed**

| Issue | Title |
|---|---|
| [#25](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/25) | AI API Integration |
| [#29](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/29) | Stay logged-in |
| [#5](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/5) | Unlocking Eco Achievements |
| [#28](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/28) | Market Study |

**Not completed**

- [#11](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/11) Point Tracking and Metrics
- [#7](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/7) Track Daily and Weekly Eco-Goals Progress
- [#16](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/16) Eco-Points Verification
- [#14](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/14) Community Leaderboard
- [#6](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/6) Managing a Friends List
- [#3](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/3) EcoQuest Vision & Readme Documentation
- [#9](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/9) User Onboarding
- [#12](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/12) Notifications
- [#26](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/26) Unit Testing
- [#30](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/30) Allow Users to Undo Task Completion

**Retrospective**

4 items were accepted before the deadline: AI API integration (#25), stay-logged-in fix (#29), Eco Achievements (#5), and Market Study (#28). Managing a Friends List (#6) was implemented but not formally accepted by the deadline.

10 items were not completed. All 4 items carried over from Sprint 1 (#11, #7, #9, #12) remained unfinished, joined by new Sprint 2 items: Eco-Points Verification (#16), Community Leaderboard (#14), Allow Undo (#30), Unit Testing (#26), and the ongoing Readme (#3). The accumulated carry-over from Sprint 1 weighed heavily on Sprint 2 capacity.

---

### Sprint 3

**End**

![Sprint 3 scrumboard](docs/images/sprint-3_end.png)

**Completed**

| Issue | Title |
|---|---|
| [#19](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/19) | Daily Goals Congratulatory Notification |
| [#18](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/18) | 3-Day Inactivity Notification |
| [#33](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/33) | CONTRIBUTING.md |
| [#34](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/34) | User Profile |
| [#32](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/32) | Forgot Password |
| [#6](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/6) | Managing a Friends List |
| [#16](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/16) | Eco-Points Verification |
| [#30](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/30) | Allow Users to Undo Task Completion |
| [#14](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/14) | Community Leaderboard |
| [#26](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/26) | Unit Testing |
| [#9](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/9) | User Onboarding |
| [#12](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/12) | Notifications |
| [#11](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/11) | Point Tracking and Metrics |
| [#7](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/7) | Track Daily and Weekly Eco-Goals Progress |
| [#3](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/3) | EcoQuest Vision & Readme Documentation *(ongoing across all sprints, completed at sprint end)* |

**Closed as out of scope**

- [#10](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/10) Monitor Platform Usage
- [#27](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/27) Splash Screen color mismatch and Icon clipping
- [#22](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/22) Clan Creation & Management
- [#21](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/21) Clan Structure & XP Logic
- [#23](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/23) Weekly Clan Quests
- [#24](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/24) Global Clan Leaderboard
- [#31](https://github.com/LEIC-ES-2025-26-2LEIC10/T3/issues/31) Define User Roles (Admin, User)

**Retrospective**

The sprint cleared the bulk of the backlog accumulated across Sprints 1 and 2, accepting 14 items including Unit Testing. The original deadline of May 25 was extended by 5 days to accommodate the volume of carry-over work.

7 items were closed as out of scope (`wontfix`): Monitor Platform Usage, the Splash Screen bug, user role management, and all 4 clan features, which were no longer feasible within the project timeline.

---

### Final Release


---

## AI

Throughout the project, AI tools were used to assist with code generation. Issues where AI assistance was involved are tagged with the `Mr. AI` label on the ScrumBoard.

The team was responsible for all product decisions: requirements gathering, feature design, architecture, and the full backend implementation were done without AI. 
AI was used as a coding tool — given a clear specification of what was needed, it generated large parts of the Flutter code. All generated code was reviewed, tested, and integrated by the team.

---

## Happiness Meter

To assess the relative performance of each team member, we use the **Happiness Meter** technique across five criteria: attendance, helpfulness, efficiency, initiative, and quality.

Each team member should fill in the form using the following qualitative scale:

| | Level | Meaning |
|--|-------|---------|
| ⭐️ | **Excellent** | Always available, very helpful, efficient, taking initiative, high quality of work |
| 😊 | **Good** | Always available, helpful, efficient, sometimes taking initiative, good quality of work |
| 😒 | **Fair** | Teamwork problems happened, member not available enough, not helpful, contributions of poor quality |
| 🤔 | **No idea** | No communication so far, not helping at all, or not contributed enough |

📋 **[See and fill in the Happiness Meter here](https://docs.google.com/spreadsheets/d/1XVAuH2xVnpZK6zXflDnBB7aB8Nm88Cw5jyjDwX5Tqyw/edit?usp=sharing)**
