# LootGoblin
A Project Zomboid (Build 42) mod for hoarders: mark your storage crates as tracked and always know what you already have at home and where.
## Motivation
A few weeks in and you have no idea what's in which crate. Found a skill book on a run, do you have it at home already? Is this your third hammer? You either drag home another one or keep a list on paper. LootGoblin keeps the list for you: whatever you have at home is marked Unwanted, so the game greys it out wherever you find it.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
- [[VSZ] UtilsLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) 1.1.0 or newer (mod id `VSZUtilsLib`)
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- Right-click a container button in the loot window: `Track` keeps the container on your own list, `Track shared` shares it with your faction
- Item tooltips show how many you have in tracked containers, and in which ones, with the container's name and icon
- A mark in the corner of tracked container buttons and of every item you already have stored (blue tracked, yellow shared, both together)
- Everything stored in a tracked container is set as Unwanted, the same as the game's own `Set Unwanted`; it is never unset automatically
- Counts follow every change, also when another player takes something out
- VHS tapes and titled books are counted per recording or title; they are not set as Unwanted, because that would grey out every tape of the same kind
- Compatible with Smarter Storage: its container names, icons and colors are used

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Private and faction-shared tracked containers
- [x] Counts in item tooltips
- [x] Marks on containers and items
- [x] Unwanted for items you have at home
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3853162137); UtilsLib comes with it as a required item. Enable `[VSZ] UtilsLib` and `[VSZ] LootGoblin` in the mod list. On a dedicated server add `3853151885;3853162137` to `WorkshopItems=` and `VSZUtilsLib;LootGoblin` to `Mods=`, UtilsLib first.
Manual install: copy `Contents/mods/LootGoblin` and UtilsLib's `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.
