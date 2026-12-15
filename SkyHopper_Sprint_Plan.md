# Sky Hopper — GitHub Sprint Plan

## Project board
Name: **Sky Hopper — Capstone Development**
Columns/status values: **To do**, **In progress**, **Done**.

## Milestones
Create these repository milestones and set due dates to your course calendar:
1. **Sprint 1 — Core Gameplay (Unit 8)**
2. **Sprint 2 — Complete MVP (Unit 9)**
3. **Sprint 3 — Polish & Demo (Unit 10)**

## GitHub issues (copy each title and checklist into a new issue)

### Sprint 1
**Issue 1 Create SwiftUI home menu and instructions** — Proposed owner: Alyssa (assign GitHub username)
- [ ] Show title, Play button, How to Play, best score
- [ ] Connect navigation to game screen
- [ ] Show concise instructions
Acceptance: Player can enter game from home and return from instructions.

**Issue 2 Create SpriteKit side-scrolling game scene** — Proposed owner: Julio (assign GitHub username)
- [ ] Add player and ground
- [ ] Spawn moving obstacles
- [ ] Animate movement using frame delta time
Acceptance: Obstacles visibly move from right to left.

**Issue 3 Implement one-tap jump and collision** — Proposed owner: Kristen (assign GitHub username)
- [ ] Apply jump velocity and gravity
- [ ] Prevent repeated mid-air jumping
- [ ] End round on obstacle collision
Acceptance: Taps jump and collision ends the game.

**Issue 4 Display score and game-over/restart** — Proposed owner: Angelina (assign GitHub username)
- [ ] Update score while surviving
- [ ] Display final score
- [ ] Restart creates a fresh round
Acceptance: Score resets on restart and new obstacles spawn.

### Sprint 2
**Issue 5 Add pause/resume controls** — Assignee: 
- [ ] Pause simulation and show overlay
- [ ] Resume without time jump
- [ ] Allow restart and home from pause
Acceptance: Game objects freeze while paused.

**Issue 6 Save best score between launches** — Assignee: 
- [ ] Persist best score using UserDefaults
- [ ] Show best score on home and game-over screens
- [ ] Test persistence after closing and reopening app
Acceptance: Best score survives a full app relaunch.

**Issue 7 Test landscape layout and gameplay** — Assignee: 
- [ ] Test on iPhone simulator
- [ ] Verify screen controls and obstacle spacing
- [ ] Fix layout and restart issues
Acceptance: App remains usable in landscape.

### Sprint 3
**Issue 8 Final QA, README, and demonstration** — Assignee: 
- [ ] Check all eight required user stories
- [ ] Record game demonstration
- [ ] Add video/GIF link to README
- [ ] Fix any remaining high-priority bugs
Acceptance: Video shows home, gameplay, jump, collision, restart, pause, and saved score.

## Board workflow
At start of Unit 8: add issues #1–#4 to To do. Move an issue to In progress when work begins; to Done only after tested and merged. At end of Unit 8, create and assign #5–#7 and add them to To do for Unit 9. Keep #8 in Sprint 3. Replace role placeholders with actual GitHub usernames.

## Suggested branches
`feature/home-menu`, `feature/game-scene`, `feature/jump-collision`, `feature/score-restart`, `feature/pause`, `feature/best-score`.

## Sprint 1 demo checklist
- [ ] Show home menu and start game
- [ ] Show obstacles and jumping
- [ ] Show score increasing
- [ ] Collide with obstacle and show Game Over
- [ ] Tap Play Again
- [ ] Upload recording to repository and link it in README

**Verification note:** Sprint 1 code is prepared but not compiled or tested. Do not move issues to Done until acceptance criteria are verified. GitHub issue numbers are assigned by GitHub, not by this document.
