# Gear Loadouts
A Project Zomboid (Build 42) mod: save your complete gear as named loadouts and switch between them with one click, topping up whatever is missing from nearby containers.
## Motivation
I change gear all the time: a Looter set with a bag, a fanny pack full of small things, a weapon on the back and a flashlight on the belt; a Home set for working around the base; a Shooter set with a bandolier and a holster. Switching by hand means a dozen trips between crates, and sooner or later the spare flashlight stays at home. Outfit mods only cover clothes. This one covers everything you carry, and when something is missing it simply takes what is at hand, so you can walk to the next crate and click again.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
- [[VSZ] UtilsLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) 1.2.0 or newer (mod id `VSZUtilsLib`)
## Bug tracker
No known issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- Right-click the floor or a container button in the loot window, `Gear Loadouts` submenu
- `-- New Loadout --` saves what you have on you under a name: worn clothes and bags, both hands, tool slots (belt, holster, back) and everything you carry, including the contents of your bags
- `Resave Loadout` overwrites the loadout you are wearing; loadouts stay listed in the order you created them
- `-- Management --` opens a window with your loadouts: rename, copy or delete them; a name that is taken or too long cannot be saved
- Clicking a loadout switches to it: what the loadout does not contain goes off into the container you clicked, or onto the floor
- Switching goes one item at a time, so you never carry both sets at once
- What is missing is taken from your own gear and all containers in reach, also from bags lying in them; the saved item first, otherwise the same kind of item in the best condition
- Things that already sit where the loadout wants them stay where they are
- Clothes go on first, then bags and belts, then the tool slots they add
- Keys and key rings are never part of a loadout and never taken off
- A short note tells you what was missing, did not fit or had no tool slot
- Loadouts are stored with the character

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Named loadouts, new and resave
- [x] Switching with surplus to the clicked container or the floor
- [x] Tool slots, hands and bag contents
- [x] Report of missing items
- [x] Rename, copy and delete loadouts
- [ ] Loadouts shared between characters
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3853621360); UtilsLib comes with it as a required item. Enable `[VSZ] UtilsLib` and `[VSZ] Gear Loadouts` in the mod list. On a dedicated server add `3853151885;3853621360` to `WorkshopItems=` and `VSZUtilsLib;GearLoadouts` to `Mods=`, UtilsLib first.
Manual install: copy `Contents/mods/GearLoadouts` and UtilsLib's `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.
