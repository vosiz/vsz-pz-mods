# QoL Essentials
A Project Zomboid (Build 42) collection of small things the game should do on its own: rip all clothing in one click, wash with soap from the cupboard, get your tools back after using them, load all magazines at once, and a few cooking basics.
## Motivation
Rip twenty shirts? Twenty clicks. Wash your clothes with the soap sitting right there in the cupboard? Sorry, it has to be in your pocket. Patch yourself up with a needle from the shelf? It stays in your pocket afterwards. The game can do better, so here it is: the small things it should do on its own.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- [[VSZ] UtilsLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) 1.2.0 or newer (mod id `VSZUtilsLib`)
- Singleplayer and multiplayer
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- `Rip all (T-shirt)` / `Cut all (Jeans)` on rippable clothing: every item of the same kind in your inventory, carried bags and nearby containers; `Rip all (N items)` does everything rippable at once, cloth by hand, denim and leather with scissors or a knife
- Worn, equipped and favourite items are never ripped
- Rags from ripping drop on the floor instead of filling your inventory
- Washing yourself or your items takes soap from nearby containers when you carry none, and puts it back afterwards; the wash tooltip shows the soap found nearby
- `Wash Everything` in the Wash menu: yourself, clothing, containers, weapons and bandages in one queue; `Wash Everything (incl. bags)` also washes what is inside the bags you wear and puts it back
- `Replace Bandage` on a bandaged body part: takes the old bandage off and puts a clean one on
- `Load all magazines` / `Unload all magazines`: every magazine of the same type in the container, ammo from loose rounds first, then from ammo boxes
- Items taken from nearby containers go back after first aid (disinfectant, needle and thread, tweezers), repairs (glue, duct tape, tools), drying with a towel, hair dye, wringing clothes, switching a clothing variant, vehicle work and loading magazines
- Homemade mayonnaise from an egg and oil, can be poured into an empty mayonnaise jar
- Boiled potatoes from a pot or a saucepan, usable in vanilla soups, stews, pies and salads
- English translation, Czech for the cooking items

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Rip all and rags on the floor
- [x] Soap from nearby containers
- [x] Wash Everything
- [x] Replace Bandage
- [x] Load and unload all magazines
- [x] Items return to their containers
- [x] Mayonnaise and boiled potatoes
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866063157) and enable `[VSZ] UtilsLib` and `[VSZ] QoL Essentials` in the mod list. On a dedicated server add `3853151885;3866063157` to `WorkshopItems=` and `VSZUtilsLib;VSZQoLEssentials` to `Mods=`, UtilsLib first.
Manual install: copy `Contents/mods/VSZQoLEssentials` and UtilsLib's `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.

`Load all magazines` does the same job as the Reload All Magazines mod; use one of them, not both.
