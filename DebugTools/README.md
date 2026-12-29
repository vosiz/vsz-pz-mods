# Debug Tools
A Project Zomboid (Build 42) right-click menu for testing mods and recording videos: spawn zombies, weapons, ammo or a survival kit, or set a clear day.
## Motivation
Testing a mod means setting up the same situation over and over: a few zombies nearby, a gun with ammo, daylight. This mod puts all of that one right-click away, without debug mode or admin commands. Built for testing the other VSZ mods.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer (multiplayer only when the server enables it)
## Bug tracker
No known issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- `Debug Tools` entry in the right-click menu on the ground
- `Spawn > Zombies`: 1, 2, 5, 10, 20 or 100 zombies outside, 10 to 15 tiles away
- `Spawn > Ammo boxes`: 2 of every vanilla ammo box
- `Spawn > Weapons`: every vanilla firearm (with 2 magazines each), every melee weapon, or both
- `Spawn > Kit`: 3 beef jerky, 3 granola bars, 3 bottles of water, a gas mask with 3 filters
- `Environment > Clear day`: 10 AM, weather stopped, fog cleared until the game restarts
- Spawned zombies show up right away in multiplayer, even when the game reuses an old zombie
- Multiplayer: off by default, the sandbox option `Enable in multiplayer` turns it on for every player; the server checks it on each command

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Spawn zombies, weapons, ammo and a kit
- [x] Clear day
- [x] Multiplayer sandbox option
- [ ] Steam Workshop release
## Setup
Manual install: copy `Contents/mods/VSZDebugTools` into your `Zomboid/mods` folder and enable `[VSZ] Debug Tools`. On a dedicated server add `VSZDebugTools` to `Mods=` and set `Enable in multiplayer` in the sandbox options (`VSZDebugTools.EnableInMultiplayer = true`).
