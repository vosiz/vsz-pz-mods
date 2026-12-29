# Dismantle Car Fix
A Project Zomboid (Build 42) patch for Nepenthe's "Dismantle Any Car" mod, so the dismantle action works on any vehicle again, not only on burnt or smashed wrecks.
## Motivation
Torch on, mask on, and the car you wanted to dismantle just stays there; this patch makes "Dismantle Any Car" work on any vehicle and drops what's left inside on the ground.
This mod is a temporary fix until the original mod or the game handles it. MIT, use it however you like.
## Requirements
- Project Zomboid Build 42 (tested on 42.22.2)
- [Dismantle Any Car](https://steamcommunity.com/sharedfiles/filedetails/?id=3428369137) by Nepenthe
- Works in singleplayer and multiplayer (needed on both client and server)
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
See [Roadmap](#roadmap).
## Roadmap
- [x] Dismantle action works on any vehicle
- [x] Vehicle contents dropped on the ground
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3844568710) together with Dismantle Any Car and enable `[VSZ] Dismantle Car Fix` after it in the mod list. On a dedicated server add `3844568710` to `WorkshopItems=` and `DismantleAnyCarFix` after `NepWreckWorkingCars` in `Mods=`.
Manual install: copy `Contents/mods/DismantleAnyCarFix` into your `Zomboid/mods` folder instead. Don't use both at once.
