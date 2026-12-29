# Skill Recovery Journal - Back Where You Belong
A Project Zomboid (Build 42) add-on for [Skill Recovery Journal](https://steamcommunity.com/sharedfiles/filedetails/?id=2503622437): after reading or writing, the journal and the writing tool go back to the container they came from.
## Motivation
Read a book and the game puts it back on the shelf. Read your journal and it stays in your pocket, pen included. Every session, back to the crate by hand. Not anymore.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- [Skill Recovery Journal](https://steamcommunity.com/sharedfiles/filedetails/?id=2503622437)
- Singleplayer and multiplayer
## Bug tracker
No known issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- After `Read` or `Transcribe` finishes, the journal goes back to its crate or bag
- The writing tool goes back to where it came from as well
- A writing tool in a nearby container is enough, `Transcribe` is no longer blocked for a missing pen
- Other reasons (asleep, illiterate, someone else's journal) still block `Transcribe`
- Cancelling the action keeps the items in your inventory, like vanilla
- Disorganized characters don't put things back, like vanilla
- Only vanilla transfer actions, so it works the same in multiplayer

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Return the journal and the writing tool
- [x] Writing tool from a nearby container
- [x] Steam Workshop release
## Setup
Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866139343) together with Skill Recovery Journal and enable `[VSZ] Skill Recovery Journal - Back Where You Belong` after it in the mod list. On a dedicated server add `2503622437;3866139343` to `WorkshopItems=` and `VSZJournalReturn` after `SkillRecoveryJournal` in `Mods=`.
Manual install: copy `Contents/mods/VSZJournalReturn` into your `Zomboid/mods` folder instead. Don't use both at once.
