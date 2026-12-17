# Skill Recovery Journal - Back Where You Belong
A Project Zomboid (Build 42) add-on for [Skill Recovery Journal](https://steamcommunity.com/sharedfiles/filedetails/?id=2503622437): after reading or writing, the journal and the writing tool go back to the container they came from.
## Motivation
Vanilla puts a book back into its crate after you read it. The journal stays in your inventory, and so does the pen, so after every session they had to be carried back by hand. This mod adds the same return step vanilla uses for books, nothing more. It is not a bug fix, the journal never did this.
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
- [ ] Steam Workshop release
## Setup
Manual install: copy `Contents/mods/VSZJournalReturn` into your `Zomboid/mods` folder and enable `[VSZ] Skill Recovery Journal - Back Where You Belong` after Skill Recovery Journal. On a dedicated server add `VSZJournalReturn` to `Mods=`.
