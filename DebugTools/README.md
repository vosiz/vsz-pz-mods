# Debug Tools
A Project Zomboid (Build 42) right-click menu for testing mods and recording videos: spawn zombies, weapons, ammo or a survival kit, or set a clear day.
## Motivation
Testing a mod means the same setup again and again: a few zombies, a gun, some ammo, daylight. Debug mode is clumsy and admin commands mean typing. So it's all one right-click away now. Built for testing my other mods, open to yours too.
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
- Other mods can add their own submenu to the `Debug Tools` menu

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Spawn zombies, weapons, ammo and a kit
- [x] Clear day
- [x] Multiplayer sandbox option
- [x] Menu extensions for other mods
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866033776) and enable `[VSZ] Debug Tools` in the mod list. On a dedicated server add `3866033776` to `WorkshopItems=` and `VSZDebugTools` to `Mods=`, and set `Enable in multiplayer` in the sandbox options (`VSZDebugTools.EnableInMultiplayer = true`).
Manual install: copy `Contents/mods/VSZDebugTools` into your `Zomboid/mods` folder.

Modders: add `require=\VSZDebugTools` to your `mod.info` and register a function that builds your submenu:
```lua
require "VSZDebugTools/Menu"

local DebugMenu = VSZDebugTools.Menu

local function BuildMyMenu(root, player)

    local my_menu = DebugMenu.AddSubMenu(root, "My Mod")
    my_menu:addOption("Drop my items", player, MyMod.OnDropItems)

end

DebugMenu.Register("MyMod", BuildMyMenu)
```
Your function runs every time the menu opens, after `Spawn` and `Environment`; registering the same id again replaces it, and an error is logged without breaking the menu. Commands your options send to the server should check `VSZDebugTools.Shared.IsAllowed()` there, so the multiplayer sandbox option applies to them too.
