# Brainstorming — Sky Hopper

## Activity 1: Initial brainstorming (6 ideas)

1. **Sky Hopper — side-scrolling obstacle dodger.** A character runs automatically while the player taps to jump over obstacles. Score increases with distance survived.
2. **Astro Drift — space side-scroller.** Pilot a small ship through asteroids, collecting stars while avoiding collisions.
3. **Jungle Dash — side-scrolling platformer.** Jump between platforms, avoid pits, and collect fruit to reach the end of each level.
4. **Ocean Rescue — underwater adventure.** Swim through reefs, avoid hazards, and rescue sea creatures.
5. **Neon Runner — endless rhythm runner.** Jump and slide through obstacles that appear in time with a simple beat.
6. **Castle Escape — side-scrolling puzzle game.** Move through rooms, push blocks, and find keys to unlock exits.

## Evaluation of our top three ideas

| Idea | Strengths | Challenges | Feasibility for our team |
| --- | --- | --- | --- |
| **Sky Hopper** | Simple one-tap controls; clear scoring and replay loop; easy to demonstrate | Collision detection, obstacle spawning, and gradual speed changes | **High** — realistic first version with SwiftUI + SpriteKit |
| **Astro Drift** | Visually appealing; easy to extend with collectibles and power-ups | More movement controls and tuning; more artwork | **Medium** — achievable but larger scope |
| **Jungle Dash** | Traditional platformer feel; level progression and collectibles | Requires platforms, level design, camera movement, and more testing | **Medium–Low** — most work for the available time |

## Final app idea chosen: Sky Hopper

**Sky Hopper** is a 2D side-scrolling endless runner for iPhone. The player controls a character that runs automatically and taps the screen to jump over incoming obstacles. The objective is to survive as long as possible and beat a locally saved high score.

**Why we chose it:** The game is immediately understandable, works well with touch input, and can be built as a focused group capstone. We can finish the core loop (start → play → collide → score → retry) before adding optional polish.

**Planned implementation:** SwiftUI for menus and game-over UI, SpriteKit for the scrolling game scene, and `UserDefaults` for the best score. No account, API, or backend is required for the initial version.

**Scope decision:** A single playable endless level is required; character skins, coins, sound effects, and power-ups are optional.
