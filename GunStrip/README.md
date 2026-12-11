# Gun Strip
A Project Zomboid (Build 42) mod: strip a gun with one click. Parts off, magazine out, rounds unloaded, using the vanilla actions.
## Motivation
Guns found in the world come with random attachments and a loaded magazine. Taking all of that off means a separate click for every part, then the magazine, then the rounds, gun by gun. When I sort the armory back to stock, that is a lot of clicking for something the character can do on his own. This mod queues the same vanilla actions for you, nothing more.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
## Bug tracker
No known issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- Right-click a firearm in your inventory or in the loot window, `Strip Weapon`
- The tooltip lists what comes off: parts, magazine, loose rounds, chambered round
- With several firearms selected, `Strip Weapons (N)` strips them one after another
- The gun is taken into your inventory first, from a container or the floor
- Every detachable part comes off, with a screwdriver in hand if you have one
- The magazine comes out with its rounds still in it
- Guns without a detachable magazine (tube-fed shotguns, revolvers) are unloaded into loose rounds
- The chamber is cleared, a jammed gun gets unjammed
- Everything goes to your inventory, the bare gun stays in your hand
- Only vanilla timed actions with vanilla times, so it works the same in multiplayer
- The option is hidden when there is nothing to strip

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Strip a single firearm
- [x] Strip several selected firearms
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3854572199) and enable `[VSZ] Gun Strip` in the mod list. On a dedicated server add `3854572199` to `WorkshopItems=` and `VSZGunStrip` to `Mods=`.
Manual install: copy `Contents/mods/VSZGunStrip` into your `Zomboid/mods` folder.
