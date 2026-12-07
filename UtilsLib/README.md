# UtilsLib
Shared code for [VSZ] Project Zomboid (Build 42) mods. Does nothing on its own; other mods require it.
## Motivation
Several of my mods need the same pieces: drawing extra marks over item icons, knowing which skill a tape or book teaches, logging with a mod prefix. Instead of copying them into every mod, they live here once. Other modders are welcome to use it too. The API only grows: nothing gets renamed or removed, so a mod built on an older version keeps working.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- `Logger` - log lines prefixed with the mod id
- `ItemSkills` - which skill a VHS tape or skill book teaches, and how much base XP a tape gives
- `IconOverlay` - draw your own marks over item icons in the inventory, loot, crafting and context menus; any number of mods can draw at once

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Logger
- [x] Skills taught by VHS tapes and skill books
- [x] Item icon overlays
## Setup
Players: enable `[VSZ] UtilsLib` together with the mod that needs it. Manual install: copy `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.

Modders: add `require=\VSZUtilsLib` to your `mod.info`, then `require` the module you need in your Lua file. Everything lives in the global table `VSZUtilsLib`.

**Logger** (shared)
```lua
require "VSZUtilsLib/Logger"

local log = VSZUtilsLib.Logger.New("MyMod")
log:Info("loaded")              -- [MyMod] loaded
log:Error("something broke")    -- [MyMod] ERROR: something broke
```

**ItemSkills** (shared)
- `ItemSkills.ForMedia(media_data)` - for `item:getMediaData()`; returns `nil` when the tape teaches no skill, otherwise a table with `skills` (perk name -> base XP), `main_perk` (the perk with the most XP) and `total_xp`. Base XP is 50 per point, before the game's multipliers.
- `ItemSkills.ForBook(item)` - perk name the skill book trains, or `nil`.

Perk names are the game's perk ids, e.g. `Woodwork`, `Doctor`, `PlantScavenging`.

**IconOverlay** (client)
```lua
require "VSZUtilsLib/IconOverlay"

local IconOverlay = VSZUtilsLib.IconOverlay

local function DrawMyMark(ui, item, x, y, w, h, alpha)

    IconOverlay.DrawCorner(ui, getTexture("media/ui/MyMod/Mark.png"), x, y, w, h, IconOverlay.CORNER_BOTTOM_LEFT, 0.5, alpha)

end

IconOverlay.Register("MyMod", DrawMyMark)
```
Your draw function runs after the game has drawn the icon, with the icon's position and size. Registering the same id again replaces the function. When it throws an error, the error is logged once and the function is switched off.

Drawing helpers (`ui`, `x`, `y`, `w`, `h`, `alpha` as passed to your function; ratios are parts of the icon size):
- `DrawCorner(ui, texture, x, y, w, h, corner, size_ratio, alpha)` - texture in a corner, `IconOverlay.CORNER_TOP_LEFT` / `TOP_RIGHT` / `BOTTOM_LEFT` / `BOTTOM_RIGHT`
- `DrawAt(ui, texture, x, y, w, h, center_x, center_y, size_ratio, alpha)` - texture centered on a point of the icon
- `DrawTinted(ui, texture, x, y, w, h, alpha, color)` - white mask over the whole icon, tinted by `{ r, g, b }` (0-1)
- `DrawBand(ui, x, y, w, h, height_ratio, alpha, color)` - colored band along the top edge
- `GetIconName(item)` - icon name from the item script, to fit your drawing to a known vanilla icon
