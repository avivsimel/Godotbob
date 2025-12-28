# Bob Shooter - Godot 4.5.1

A top-down shooter game ported from Scratch to Godot 4.5.1.

## Game Mechanics

- **Player (Bob)**: Locked to the center of the screen
- **Gun**: Rotates around the player and points toward the cursor
- **Shooting**: Left-click to shoot (consumes ammo)
- **Enemies**: Red enemies spawn from the sides and move toward the player
- **Health**: Start with 3 health points, max is 6
- **Ammo**: Start with 30 ammo
- **Drops**: 
  - Cyan drops = +10 ammo
  - Green drops = +1 health
- **Collision**: Colliding with enemies reduces health by 1
- **Game Over**: When health reaches 0

## Controls

- **Left Mouse Button**: Shoot

## How to Run

1. Open the project in Godot 4.5.1
2. Run the main scene (`scenes/Main.tscn`)

## Project Structure

- `scenes/` - All game scenes
- `scripts/` - All game scripts
- `project.godot` - Project configuration

