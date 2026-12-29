# No Indoor Respawn
A Project Zomboid (Build 42) mod that stops zombies from appearing out of thin air inside rooms you have already explored, when zombie respawn is turned off.
## Motivation
Respawn is off, yet after a game update zombies show up inside your cleared base, behind doors nobody opened. This mod keeps them out.
This mod is a temporary fix until the game handles it itself. MIT, use it however you like.
## Requirements
- Project Zomboid Build 42 (tested on 42.22.2)
- Runs on the server side: singleplayer, hosted and dedicated servers
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
See [Roadmap](#roadmap).
## Roadmap
- [x] Remove zombies re-spawned on chunk load in explored rooms
- [x] Fill in missing "already populated" marks for explored rooms
- [x] Only active while zombie respawn is off
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3844557178) and enable `[VSZ] No Indoor Respawn` in the mod list. On a dedicated server add `3844557178` to `WorkshopItems=` and `NoIndoorRespawn` to `Mods=`.
Manual install: copy `Contents/mods/NoIndoorRespawn` into your `Zomboid/mods` folder instead. Don't use both at once.
The server log shows a `[NoIndoorRespawn]` line for every zombie the mod removes.
