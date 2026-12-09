# Skill Stickers
A Project Zomboid (Build 42) mod that puts stickers on skill VHS tapes and skill books, so you can tell at a glance which skill they teach and how much a tape is worth.
## Motivation
All VHS tapes look the same in the inventory, and you only find out what a tape teaches by reading its title or watching it. Skill books are a bit better, but in a long list of loot they still blend together. A small sticker with the skill's pictogram fixes that.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
- [[VSZ] UtilsLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) (mod id `VSZUtilsLib`)
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- Sticker with the skill's pictogram on every VHS tape that gives skill XP and on every skill book, 27 skills in total
- Colored label on the tape by the base XP it gives: green up to 100, yellow 150-250, pink 300 and more
- A tape teaching several skills shows the one with the most XP; the label color counts all of them
- Books get no label, their volume is already in the title
- Tapes that teach no skill stay as they are

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Stickers on skill VHS tapes and skill books
- [x] XP label on tapes
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3853161714); UtilsLib comes with it as a required item. Enable `[VSZ] UtilsLib` and `[VSZ] Skill Stickers` in the mod list. On a dedicated server add `3853151885;3853161714` to `WorkshopItems=` and `VSZUtilsLib;SkillStickers` to `Mods=`, UtilsLib first.
Manual install: copy `Contents/mods/SkillStickers` and UtilsLib's `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.
