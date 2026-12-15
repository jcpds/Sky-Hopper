# Sky Hopper

## Table of Contents

1. [Overview](#overview)
2. [Product Spec](#product-spec)
3. [Wireframes](#wireframes)
4. [Schema](#schema)
5. [Sprints](#sprints)
6. [Build Progress Videos](#build-progress-videos)

## Overview

### Description

**Sky Hopper** is an iPhone side-scrolling endless runner. A character moves forward automatically while the player taps to jump over obstacles. The longer the player survives, the higher the score. After a collision, players can immediately try again and work toward a new personal best.

The first version focuses on one simple, responsive level rather than complex content or online services. **Sprint 1 implementation has been added in `SkyHopper.xcodeproj`, but it still needs an Xcode simulator build and gameplay verification.**

### App Evaluation

- **Category:** Games / Casual / Arcade
- **Mobile:** Designed for iPhone, using one-tap touchscreen input and a landscape game area.
- **Story:** Help a little runner keep moving through an increasingly challenging course and beat its previous distance record.
- **Market:** Casual players who enjoy short arcade sessions and simple controls.
- **Habit:** Occasional play, with repeat sessions encouraged by high scores.
- **Scope:** Narrow, achievable MVP: one character, one level style, jumping, obstacles, score, pause, and restart. Optional cosmetic features can be added later.

## Product Spec

### 1. User Stories (Required and Optional)

**Required Must-have Stories**

- [x] User can open a home screen and start a new game.
- [x] User can see a character moving through a side-scrolling environment.
- [x] User can tap to jump over obstacles.
- [x] User can see their score increase while surviving.
- [x] User loses the round when the character collides with an obstacle.
- [x] User can view the final score and restart after losing.
- [x] User can pause and resume the game.
- [ ] User can see their best score saved between app launches.

**Optional Nice-to-have Stories**

- [ ] User can choose from different character appearances.
- [x] User can collect coins or stars for bonus points.
- [x] User can hear sound effects and background music.
- [ ] User can unlock additional backgrounds or obstacle themes.
- [ ] User can view a short tutorial before their first game.

### 2. Screen Archetypes

- [x] **Home / Main Menu Screen**
  - Shows the game title, Play button, How to Play button, and best score.
- [x] **Gameplay Screen**
  - Shows the moving character, scrolling ground, obstacles, current score, and Pause button.
  - Tapping the play area makes the character jump.
- [x] **Pause Screen / Overlay**
  - Freezes gameplay and offers Resume, Restart, and Main Menu.
- [x] **Game Over Screen / Overlay**
  - Shows the final score and best score, plus Play Again and Main Menu.
- [ ] **How to Play Screen / Overlay** (optional)
  - Explains the tap-to-jump control and objective.

### 3. Navigation

**Tab Navigation (Tab to Screen)**

- No tab bar is planned. This is a single-purpose arcade game, so buttons and game-state transitions are more appropriate.

**Flow Navigation (Screen to Screen)**

- **Home** → Play → **Gameplay**
- **Home** → How to Play → **Instructions** → Back → **Home**
- **Gameplay** → Pause → **Pause Overlay** → Resume → **Gameplay**
- **Pause Overlay** → Restart → **Gameplay (new round)**
- **Pause Overlay** → Main Menu → **Home**
- **Gameplay** → Collision → **Game Over**
- **Game Over** → Play Again → **Gameplay (new round)**
- **Game Over** → Main Menu → **Home**

## Wireframes

These four original digital wireframes illustrate the proposed iPhone game screens in landscape orientation. They are planning mockups, not screenshots of a working app.

### Home / Main Menu

![Home screen wireframe](wireframes/01-home.png)

### Gameplay

![Gameplay screen wireframe](wireframes/02-gameplay.png)

### Pause

![Pause screen wireframe](wireframes/03-pause.png)

### Game Over

![Game over screen wireframe](wireframes/04-game-over.png)

### [BONUS] Digital Wireframes & Mockups

The images above are digital wireframes prepared for this planning milestone. More detailed visual mockups are optional for a later iteration.

### [BONUS] Interactive Prototype

Not created yet. This can be added later as a short GIF or video after an interactive prototype is available.

## Schema

The MVP does not require an external database. The following are **planned local models**, not an implemented cloud schema.

### Models

**GameSession** (in-memory during each round)

| Property | Type | Description |
| --- | --- | --- |
| score | Int | Current points earned during the round |
| isPaused | Bool | Whether gameplay is temporarily stopped |
| isGameOver | Bool | Whether the player has collided with an obstacle |
| gameSpeed | CGFloat | Speed of scrolling obstacles and scenery |

**Obstacle** (SpriteKit game object)

| Property | Type | Description |
| --- | --- | --- |
| type | String | Obstacle style, such as rock or crate |
| position | CGPoint | Location of the obstacle in the scene |
| size | CGSize | Obstacle dimensions used for display and collision |

**PlayerProgress** (stored locally)

| Property | Type | Description |
| --- | --- | --- |
| bestScore | Int | Highest score achieved, persisted using `UserDefaults` |

### Networking

- **None required for the MVP.** Gameplay runs locally on the device.
- Best score is planned to be stored with `UserDefaults`, not Firebase or Parse.
- A future online leaderboard would require a backend and network requests, but it is outside the initial project scope.

### Proposed Technical Approach

- **SwiftUI:** Home, instructions, pause, and game-over controls.
- **SpriteKit:** Character motion, ground scrolling, obstacle generation, and collisions.
- **UserDefaults:** Persistent best score.
- **Target device:** iPhone, landscape orientation.

## Sprints

Our goal for Sprint 1 is to create the first playable version of Sky Hopper. We are focusing on the main gameplay mechanics before adding optional features.

### Team Responsibilities

| Team Member | Responsibilities |
| --- | --- |
| Alyssa | Home screen, navigation, and SwiftUI interface |
| Julio | SpriteKit game scene, character movement, and jumping |
| Kristen | Collision detection, scoring, and game-over functionality |
| Angelina | Best-score persistence, testing, and documentation |

### Sprint 1 Features

- [x] Create the home screen and Play button.
- [x] Create the SpriteKit gameplay scene.
- [x] Implement jumping.
- [x] Generate moving obstacles.
- [x] Implement collision detection.
- [x] Display the score.
- [x] Create the game-over screen.
- [x] Allow the player to restart.

### Sprint 2 Plan

- [x] Refine game-over and restart functionality
- [x] Improve obstacle spawning and difficulty
- [x] Improve scoring and high-score tracking
- [x] Integrate and test core gameplay
- [x] Add sound effects for jumping, landing, scoring, and collisions.
- [x] Test pause, resume, game-over, and restart functionality.
- [x] Update the README with completed user stories and screenshots/videos.

### Sprint 3 – Polish and Testing
During Sprint 3, our team plans to complete final testing, fix bugs, improve the game's appearance, and prepare the final demonstration.

- [ ] Improve the game's UI, backgrounds, character sprites, and obstacle textures.
- [ ] Improve gameplay animations and visual feedback.
- [ ] Add a sound on/off option.
- [ ] Test player movement, jumping, obstacles, and collision detection.
- [ ] Verify scoring and high-score saving between app launches.
- [ ] Test the game on different iPhone Simulator screen sizes.
- [ ] Fix any gameplay bugs or visual issues discovered during testing.
- [ ] Update the README with completed user stories and final screenshots.
- [ ] Record a final gameplay walkthrough demonstrating the finished game.
- [ ] Review and close completed GitHub issues before final submission.


## Build Progress Videos
## Sprint 1 Gameplay Progress

[![Sky Hopper Sprint 1 Gameplay](https://img.youtube.com/vi/9Qm2AHjnRyo/0.jpg)](https://youtu.be/9Qm2AHjnRyo)


## Sprint 2 Gameplay Progress

[![Sky Hopper Sprint 2 Gameplay](images/sprint2-gameplay.png)](https://www.loom.com/share/adda21b16ed34c8a9e29ab960499fb63)

## Sprint 2 Demo Day Prep

[![Sky Hopper Sprint 2 Demo_Day_Prep](images/demo_day_prep.png)](https://www.loom.com/share/2b6ac73c6bcb40dcadf77ba31df2711d)

## Sky Hopper Sprint 3 Demo/Progress

[![Sky Hopper Final Demo](https://img.youtube.com/vi/ZEV0Is6jnHc/0.jpg)](https://youtu.be/ZEV0Is6jnHc)

