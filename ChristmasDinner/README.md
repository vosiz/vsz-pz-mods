# Czech Christmas Dinner
A Project Zomboid (Build 42) mod that brings a traditional Czech Christmas Eve dinner to the apocalypse: breadcrumbs, breaded schnitzels, potato salad and carp. Homemade mayonnaise and boiled potatoes come from [VSZ] QoL Essentials.
## Motivation
In Czechia, Christmas Eve means potato salad and a breaded schnitzel, or carp if you're brave. Every family has the one true salad recipe and argues about it every year. The world has ended. The argument hasn't.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- [[VSZ] UtilsLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) 1.3.0 or newer (mod id `VSZUtilsLib`)
- [[VSZ] QoL Essentials](https://steamcommunity.com/sharedfiles/filedetails/?id=3866063157) 1.0.0 or newer (mod id `VSZQoLEssentials`)
- Singleplayer and multiplayer
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- Breadcrumbs grated from a loaf or a slice of bread
- Chicken, pork and fish schnitzels: bread them with flour, egg and breadcrumbs, then fry them in a pan with fat or bake them in the oven (pan-fried ones are fattier)
- Potato salad in a bowl or a pot from boiled potatoes, mayonnaise (homemade or a jar) and onion, with optional extras (pickles, carrots, peas, mustard, ham, boiled egg); a pot divides into four bowls
- Common carp, caught in rivers and lakes like other fish, filleted the vanilla way
- Recipe magazine "Czech Christmas Dinner", found rarely in bookstores and very rarely in kitchens; the game may also teach them on Cooking 2 (breadcrumbs), 4 (breading) and 6 (potato salad), this doesn't seem to work in multiplayer
- Mayonnaise and boiled potatoes from version 1.0.0 still load and still go into the salad; a pot or saucepan of potatoes from 1.0.0 drains into the new boiled potatoes
- English and Czech translation
## Roadmap
- [x] Mayonnaise, breadcrumbs, schnitzels, boiled potatoes, potato salad, carp, recipe magazine
- [x] Mayonnaise and boiled potatoes moved to QoL Essentials
- [ ] Potato salad resting overnight
- [ ] Live carp
- [ ] Mashed potatoes
- [ ] Christmas gift package as a separate mod
## Test mods
`dev/` holds two mods for testing only, never published:
- `XmasDinnerCZDebug` - a `Christmas Dinner` submenu in [Debug Tools](../DebugTools): tools, ingredients for one batch, ready-made and 1.0.0 items, carp and magazine, learn all recipes
- `XmasDinnerCZGift` - drops a test package in the Rosewood fire station kitchen and sets up the character
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3850370213) and enable `[VSZ] UtilsLib`, `[VSZ] QoL Essentials` and `[VSZ] Czech Christmas Dinner` in the mod list. On a dedicated server add `3853151885;3866063157;3850370213` to `WorkshopItems=` and `VSZUtilsLib;VSZQoLEssentials;XmasDinnerCZ` to `Mods=`, in this order.
Manual install: copy `Contents/mods/XmasDinnerCZ`, QoL Essentials' `Contents/mods/VSZQoLEssentials` and UtilsLib's `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder instead. Don't use both at once. For the test mods copy the folder from `dev/` too.
