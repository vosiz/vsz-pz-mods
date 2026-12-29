# UtilsLib
Shared code for [VSZ] Project Zomboid (Build 42) mods. Does nothing on its own; other mods require it.
## Motivation
My mods kept needing the same bits of code, so instead of copying them from mod to mod they live here. Does nothing on its own, it just makes the other mods work. Modders are welcome to use it too; the API only grows, nothing gets renamed or removed.
MIT, use it however you like.
## Requirements
- Project Zomboid Build 42
- Singleplayer and multiplayer
## Bug tracker
No tracked issues. Report problems in [GitHub issues](https://github.com/vosiz/vsz-pz-mods/issues).
## Features
- `Logger` - log lines prefixed with the mod id
- `ItemSkills` - which skill a VHS tape or skill book teaches, and how much base XP a tape gives
- `IconOverlay` - draw your own marks over item icons in the inventory, loot, crafting and context menus; any number of mods can draw at once
- `ItemTooltip` - add your own lines to item tooltips, aligned with the game's text; any number of mods at once
- `ContainerRef` - a lasting id for a container placed in the world, and finding the container again by it
- `ContainerLook` - a container's name, icon and color, optionally from a container rename mod
- `ContainerMenu` - your own options in the right-click menu of a container button
- `ContainerButtonOverlay` - draw your own marks over container buttons in the loot window
- `NearbyContainers` - the containers the loot window shows, floor included
- `DetachAction` - take an item off a tool slot (belt, holster, back) with the right animation
- `EvolvedRecipes` - add an ingredient to an evolved recipe (salads, soups) from Lua
- `LootDistribution` - add an item to a vanilla loot list

Feature status in the [Roadmap](#roadmap).
## Roadmap
- [x] Logger
- [x] Skills taught by VHS tapes and skill books
- [x] Item icon overlays
- [x] Item tooltip lines
- [x] Container ids, names and icons
- [x] Container button menu and overlays
- [x] Nearby containers and hotbar detach
- [x] Evolved recipe ingredients and loot lists
- [x] Steam Workshop release
## Setup
Players: subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3853151885) and enable `[VSZ] UtilsLib` together with the mod that needs it. On a dedicated server add `3853151885` to `WorkshopItems=` and `VSZUtilsLib` to `Mods=`, before the mods that need it. Manual install: copy `Contents/mods/VSZUtilsLib` into your `Zomboid/mods` folder.

Modders: add `require=\VSZUtilsLib` to your `mod.info`, then `require` the module you need in your Lua file. Everything lives in the global table `VSZUtilsLib`.

**Logger** (shared)
```lua
require "VSZUtilsLib/Logger"

local log = VSZUtilsLib.Logger.New("MyMod")
log:Info("loaded")              -- [MyMod] loaded
log:Error("something broke")    -- [MyMod] ERROR: something broke
```

**ItemSkills** (shared)
- `ItemSkills.ForMedia(media_data)` - for `item:getMediaData()`; returns `nil` when the tape teaches no skill, otherwise a table with `skills` (perk name -> base XP), `main_perk` (the perk with the most XP) and `total_xp`. Base XP is 50 per point, before the game's multipliers.
- `ItemSkills.ForBook(item)` - perk name the skill book trains, or `nil`.

Perk names are the game's perk ids, e.g. `Woodwork`, `Doctor`, `PlantScavenging`.

**IconOverlay** (client)
```lua
require "VSZUtilsLib/IconOverlay"

local IconOverlay = VSZUtilsLib.IconOverlay

local function DrawMyMark(ui, item, x, y, w, h, alpha)

    IconOverlay.DrawCorner(ui, getTexture("media/ui/MyMod/Mark.png"), x, y, w, h, IconOverlay.CORNER_BOTTOM_LEFT, 0.5, alpha)

end

IconOverlay.Register("MyMod", DrawMyMark)
```
Your draw function runs after the game has drawn the icon, with the icon's position and size. Registering the same id again replaces the function. When it throws an error, the error is logged once and the function is switched off.

Drawing helpers (`ui`, `x`, `y`, `w`, `h`, `alpha` as passed to your function; ratios are parts of the icon size):
- `DrawCorner(ui, texture, x, y, w, h, corner, size_ratio, alpha)` - texture in a corner, `IconOverlay.CORNER_TOP_LEFT` / `TOP_RIGHT` / `BOTTOM_LEFT` / `BOTTOM_RIGHT`
- `DrawAt(ui, texture, x, y, w, h, center_x, center_y, size_ratio, alpha)` - texture centered on a point of the icon
- `DrawTinted(ui, texture, x, y, w, h, alpha, color)` - white mask over the whole icon, tinted by `{ r, g, b }` (0-1)
- `DrawBand(ui, x, y, w, h, height_ratio, alpha, color)` - colored band along the top edge
- `GetIconName(item)` - icon name from the item script, to fit your drawing to a known vanilla icon

**ItemTooltip** (client)
```lua
require "VSZUtilsLib/ItemTooltip"

local ItemTooltip = VSZUtilsLib.ItemTooltip

local function MyLines(item)

    if item:getFullType() ~= "Base.Hammer" then
        return nil
    end

    local lines = {}
    table.insert(lines, ItemTooltip.Text("[MyMod] - a hammer", 0, ItemTooltip.COLOR_MOD))
    table.insert(lines, ItemTooltip.Separator())
    table.insert(lines, ItemTooltip.Text("hit nails with it", 1))

    return lines

end

ItemTooltip.Register("MyMod", MyLines)
```
Your function gets the item and returns a list of lines, or `nil` for none. The lines go below the game's own text and the tooltip grows to fit them. Registering the same id again replaces the function; when it throws an error, the error is logged once and the function is switched off.
- `Text(text, indent, color)` - a text line; `indent` 0 lines up with the game's text, each level moves it further right; `color` is `{ r, g, b }` (0-1), white when `nil`
- `Separator()` - a thin horizontal line
- `COLOR_MOD` - the blue the game uses for its "Mod:" line
- a text line can also carry `icon` (a texture drawn before the text) and `icon_color` (`{ r, g, b, a }` background behind the icon)

**ContainerRef** (shared)
- `IsWorldContainer(container)` - `true` for a container of an object placed in the world (crate, shelf, fridge); `false` for bags, vehicles, bodies and the floor
- `FromContainer(container, create)` - a ref table `{ id, index, x, y, z }`; the id is kept in the object's mod data and created when `create` is `true`, otherwise `nil` is returned for an object without one
- `Key(ref)` - a string key for tables, one per container of the object
- `Find(ref)` - the container, or `nil`; the second result tells whether its square is loaded at all

**ContainerLook** (client)
```lua
local name = VSZUtilsLib.ContainerLook.GetName(container, { "SomeRenameMod_Name" })
```
`keys` is an optional list of the container object's mod data keys, tried in order; the first one with a value wins. With no keys, or when none has a value, you get what the game shows.
- `GetName(container, keys)` - custom name or the game's container title
- `GetIconName(container, keys)` / `GetIcon(container, keys)` - the icon as a name you can store, or as a texture; a key may hold an item type or a texture name
- `TextureFromName(name)` - turns a stored icon name back into a texture
- `GetColor(container, keys)` - `{ r, g, b, a }` or `nil`; the game itself has no container colors

**ContainerMenu** (client)
```lua
local function MyOptions(context, page, button)

    context:addOption("My option", button.inventory, MyMod.OnMyOption)

end

VSZUtilsLib.ContainerMenu.Register("MyMod", MyOptions)
```
Runs when a container button in the inventory or loot window is right-clicked, after the game has built its own menu; `button.inventory` is the container.

**ContainerButtonOverlay** (client)
```lua
local function DrawMyMark(button, container, w, h)

    button:drawTextureScaled(getTexture("media/ui/MyMod/Mark.png"), 1, 1, 8, 8, 1.0)

end

VSZUtilsLib.ContainerButtonOverlay.Register("MyMod", DrawMyMark)
```
Your draw function runs after the game has drawn the button, in the button's own coordinates. Same register and error rules as `IconOverlay`.

**NearbyContainers** (client)
```lua
local containers = VSZUtilsLib.NearbyContainers.ForPlayer(player:getPlayerNum(), true)
```
- `ForPlayer(player_num, refresh)` - list of the containers the player's loot window shows, the floor included; with `refresh` the window is rebuilt first, so items dropped a moment ago are in the floor list too

**DetachAction** (client)
```lua
ISTimedActionQueue.add(VSZUtilsLib.DetachAction:new(player, item))
```
The game's `ISDetachItemHotbar` waits for an animation event that only comes when the slot animation was picked before the action starts. This action picks it when it starts, so several detaches can wait in the queue at once.

**EvolvedRecipes** (shared)
```lua
require "VSZUtilsLib/EvolvedRecipes"

local EvolvedRecipes = VSZUtilsLib.EvolvedRecipes

local recipes = EvolvedRecipes.FindByResults({ "MyMod.MySaladBowl" })
EvolvedRecipes.AddIngredient(recipes, "MySalad", "Base.Pickles", 2, false)
```
Run it when the file loads, like the game's own recipe scripts.
- `FindByResults(result_full_types)` - the evolved recipes that make one of the given items
- `AddIngredient(recipes, template, full_type, use, cooked)` - lets the item go into the recipes, `use` hunger points per addition, `cooked` when it has to be cooked first; returns `false` when the item doesn't exist
- `KeysUseFullType()` - whether this game version keys recipe ingredients by full type (`Base.Pickles`) or by name (`Pickles`); `AddIngredient` handles it for you

**LootDistribution** (server)
```lua
require "VSZUtilsLib/LootDistribution"

local function OnPreDistributionMerge()

    VSZUtilsLib.LootDistribution.AddToProcedural("BookstoreCooking", "MyMod.MyMagazine", 1)

end

Events.OnPreDistributionMerge.Add(OnPreDistributionMerge)
```
- `AddToProcedural(list_name, full_type, weight)` - adds the item to a vanilla procedural loot list; returns `false` when the list doesn't exist
