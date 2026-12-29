require "ISUI/ISInventoryPane"
require "ISUI/ISInventoryPaneContextMenu"
require "TimedActions/ISLoadBulletsInMagazine"
require "TimedActions/ISTimedActionQueue"
require "TimedActions/ISUnloadBulletsFromMagazine"
require "VSZQoLEssentials/Containers"
require "VSZQoLEssentials/ItemReturn"
require "VSZQoLEssentials/RipAll"

VSZQoLEssentials = VSZQoLEssentials or {}

local Magazines = {}
VSZQoLEssentials.Magazines = Magazines

local Containers = VSZQoLEssentials.Containers
local ItemReturn = VSZQoLEssentials.ItemReturn
local RipAll     = VSZQoLEssentials.RipAll

-- Vanilla ammo box recipes (recipes_ammunition.txt)
local AMMO_BOXES = {
    ["Base.Bullets9mm"]    = { box = "Base.Bullets9mmBox",    count = 50, recipe = "OpenBoxOfBullets50" },
    ["Base.Bullets45"]     = { box = "Base.Bullets45Box",     count = 50, recipe = "OpenBoxOfBullets50" },
    ["Base.Bullets38"]     = { box = "Base.Bullets38Box",     count = 50, recipe = "OpenBoxOfBullets50" },
    ["Base.Bullets357"]    = { box = "Base.Bullets357Box",    count = 50, recipe = "OpenBoxOfBullets50" },
    ["Base.Bullets44"]     = { box = "Base.Bullets44Box",     count = 20, recipe = "OpenBoxOfBullets20" },
    ["Base.308Bullets"]    = { box = "Base.308Box",           count = 20, recipe = "OpenBoxOfBullets20" },
    ["Base.556Bullets"]    = { box = "Base.556Box",           count = 20, recipe = "OpenBoxOfBullets20" },
    ["Base.3030Bullets"]   = { box = "Base.3030Box",          count = 20, recipe = "OpenBoxOfBullets20" },
    ["Base.ShotgunShells"] = { box = "Base.ShotgunShellsBox", count = 25, recipe = "OpenBoxOfShotgunShells" },
}

function Magazines.IsMagazine(item)

    return item:getMaxAmmo() > 0 and not instanceof(item, "HandWeapon")

end

-- Same type, same container as the clicked one
function Magazines.SameContainer(clicked)

    local list  = {}
    local items = clicked:getContainer():getItems()

    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item:getFullType() == clicked:getFullType() then
            table.insert(list, item)
        end
    end

    return list

end

-- Carried first (inventory, its bags), then the loot window
function Magazines.Sources(player)

    local list      = {}
    local inventory = player:getInventory()
    local items     = inventory:getItems()

    table.insert(list, inventory)

    for i = 0, items:size() - 1 do
        if items:get(i):IsInventoryContainer() then
            table.insert(list, items:get(i):getInventory())
        end
    end

    for index, container in ipairs(Containers.Nearby(player)) do
        table.insert(list, container)
    end

    return list

end

-- Loose bullets first; leftovers go where the loose ones were
function Magazines.TakeLoose(plan, sources, inventory, remaining)

    for index, container in ipairs(sources) do
        local items = container:getItems()
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if remaining > 0 and item:getFullType() == plan.ammo then
                table.insert(plan.bullets, item)
                remaining = remaining - 1
                if container ~= inventory then
                    plan.leftover_to = container
                end
            end
        end
    end

    return remaining

end

-- Then whole boxes, as many as still needed
function Magazines.TakeBoxes(plan, sources, inventory, remaining, player)

    local box = AMMO_BOXES[plan.ammo]
    if box == nil then
        return remaining
    end

    local box_container = nil

    for index, container in ipairs(sources) do
        local items = container:getItems()
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if remaining > 0 and item:getFullType() == box.box then
                table.insert(plan.boxes, item)
                remaining = remaining - box.count
                if box_container == nil then
                    box_container = container
                end
            end
        end
    end

    if #plan.boxes > 0 then
        plan.recipe = RipAll.FindRecipe(plan.boxes[1], player, ISInventoryPaneContextMenu.getContainers(player), box.recipe)
    end

    if plan.recipe == nil then
        remaining  = remaining + #plan.boxes * box.count
        plan.boxes = {}
        return remaining
    end

    if plan.leftover_to == nil and box_container ~= inventory then
        plan.leftover_to = box_container
    end

    return remaining

end

function Magazines.PlanLoad(player, magazines)

    local plan = { ammo = magazines[1]:getAmmoType():getItemKey(), loads = {}, bullets = {}, boxes = {}, recipe = nil, leftover_to = nil, available = 0 }

    local needed = 0
    local spaces = {}

    for index, magazine in ipairs(magazines) do
        local space = magazine:getMaxAmmo() - magazine:getCurrentAmmoCount()
        if space > 0 then
            table.insert(spaces, { magazine = magazine, space = space })
            needed = needed + space
        end
    end

    local sources   = Magazines.Sources(player)
    local inventory = player:getInventory()
    local remaining = Magazines.TakeLoose(plan, sources, inventory, needed)

    if remaining > 0 then
        remaining = Magazines.TakeBoxes(plan, sources, inventory, remaining, player)
    end

    plan.available = needed - math.max(remaining, 0)

    -- fill one by one, the last may stay part full
    local left = plan.available
    for index, entry in ipairs(spaces) do
        local count = math.min(entry.space, left)
        if count > 0 then
            table.insert(plan.loads, { magazine = entry.magazine, count = count })
            left = left - count
        end
    end

    return plan, #spaces

end

function Magazines.QueueLoad(player, plan)

    ItemReturn.SetLeftover(plan.ammo, plan.leftover_to)

    for index, bullet in ipairs(plan.bullets) do
        ISInventoryPaneContextMenu.transferIfNeeded(player, bullet)
    end

    for index, box in ipairs(plan.boxes) do
        ISInventoryPaneContextMenu.OnNewCraft(box, plan.recipe, player:getPlayerNum(), false)
    end

    for index, load in ipairs(plan.loads) do
        ISInventoryPaneContextMenu.transferIfNeeded(player, load.magazine)
        ISTimedActionQueue.add(ISLoadBulletsInMagazine:new(player, load.magazine, load.count))
    end

end

function Magazines.QueueUnload(player, magazines)

    for index, magazine in ipairs(magazines) do
        if magazine:getCurrentAmmoCount() > 0 then
            ISInventoryPaneContextMenu.transferIfNeeded(player, magazine)
            ISTimedActionQueue.add(ISUnloadBulletsFromMagazine:new(player, magazine))
        end
    end

end

-- Planned again, things may have moved
function Magazines.OnLoadAll(player, clicked)

    local plan = Magazines.PlanLoad(player, Magazines.SameContainer(clicked))
    if #plan.loads == 0 then
        return
    end

    ItemReturn.Call(Magazines.QueueLoad, player, plan)

end

function Magazines.OnUnloadAll(player, clicked)

    ItemReturn.Call(Magazines.QueueUnload, player, Magazines.SameContainer(clicked))

end

function Magazines.CountLoaded(magazines)

    local count = 0

    for index, magazine in ipairs(magazines) do
        if magazine:getCurrentAmmoCount() > 0 then
            count = count + 1
        end
    end

    return count

end

function Magazines.OnFillInventoryObjectContextMenu(player_num, context, items)

    local actual  = ISInventoryPane.getActualItems(items)
    local clicked = actual[1]
    if clicked == nil or clicked:getContainer() == nil or not Magazines.IsMagazine(clicked) then
        return
    end

    local player     = getSpecificPlayer(player_num)
    local magazines  = Magazines.SameContainer(clicked)
    local plan, open = Magazines.PlanLoad(player, magazines)

    if open > 0 then
        local option = context:addOption(getText("ContextMenu_VSZQoLEssentials_LoadAllMagazines", open), player, Magazines.OnLoadAll, clicked)
        if plan.available == 0 then
            option.notAvailable = true
        end
    end

    local loaded = Magazines.CountLoaded(magazines)
    if loaded > 0 then
        context:addOption(getText("ContextMenu_VSZQoLEssentials_UnloadAllMagazines", loaded), player, Magazines.OnUnloadAll, clicked)
    end

end

Events.OnFillInventoryObjectContextMenu.Add(Magazines.OnFillInventoryObjectContextMenu)
