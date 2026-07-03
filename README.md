# Final Season Defense

![Final Season Defense background](Final%20Season%20Defense/Assets.xcassets/rush_rhees_pixel.imageset/background.png)

**Final Season Defense** is a small SpriteKit arcade defense game built for the CSC214 Mobile App Development course contest. Our team placed **1st out of 10+ teams**.

In the game, Rocky defends campus during finals season by throwing snowballs at incoming exams. Survive the timer, keep the exams away, and celebrate the win screen.

## Highlights

- Built with **Swift**, **SpriteKit**, and **Xcode**
- Touch-to-aim snowball throwing mechanic
- Falling enemy waves with SpriteKit physics contacts
- Pixel-art campus background and character sprites
- Score tracking, win/lose states, restart flow, sound effects, and background music
- Portrait mobile layout using a compact 180 x 320 logical game scene

## My Contributions

I contributed across both product and implementation:

- Coordinated the team's coding tasks and helped divide work across members
- Designed the UI/UX direction and overall game feel
- Proposed the core game idea and finals-season theme
- Built the original playable demo that became the foundation for the final version
- Helped teammates iterate on top of the demo for the submitted contest build

## Gameplay

1. Tap to throw snowballs toward incoming exams.
2. Each hit removes an exam and increases the score.
3. If an exam reaches the fail line or hits Rocky, the game ends.
4. Survive 15 seconds to win.
5. Tap after a win or loss to restart.

## Project Structure

```text
Final Season Defense.xcodeproj/     Xcode project
Final Season Defense/
  GameScene.swift                   Main SpriteKit gameplay scene
  GameViewController.swift          Scene presentation and portrait setup
  Assets.xcassets/                  Character, background, sound, and music assets
  Base.lproj/                       Storyboards and launch screen
```

## Run Locally

1. Open `Final Season Defense.xcodeproj` in Xcode.
2. Select an iPhone simulator or a connected iPhone.
3. Build and run the app.

## Context

This was a course contest project for **CSC214: Mobile App Development**. The goal was to ship a small, playable mobile experience quickly as a team. Our final submission won **1st Place out of 10+ teams**.
