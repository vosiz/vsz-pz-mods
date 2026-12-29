# Gun Strip
A Project Zomboid (Build 42) mod: strip a gun with one click. Parts off, magazine out, rounds unloaded, using the vanilla actions.
## Motivation
Every gun you find comes with a random scope, a laser or some other junk on it. Taking it all off is a click per part, then the magazine, then the rounds, gun by gun. Sorting the armory back to stock turns into a clicking marathon. Your character can do that on his own, so now he does.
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
