require "ISUI/ISCraftingUI"
require "ISUI/ISInventoryPaneContextMenu"
require "TimedActions/ISBaseTimedAction"
require "TimedActions/ISInventoryTransferUtil"
require "TimedActions/ISTimedActionQueue"
require "TimedActions/ISUnequipAction"
require "Vehicles/ISUI/ISVehicleMechanics"
require "Vehicles/ISUI/ISVehiclePartMenu"
require "XpSystem/ISUI/ISHealthPanel"

VSZQoLEssentials = VSZQoLEssentials or {}

if VSZQoLEssentials.OriginalNewTransfer == nil then
    VSZQoLEssentials.OriginalNewTransfer         = ISInventoryTransferUtil.newInventoryTransferAction
    VSZQoLEssentials.OriginalBasePerform         = ISBaseTimedAction.perform
    VSZQoLEssentials.OriginalHealthPanelPerform  = HealthPanelAction.perform
    VSZQoLEssentials.OriginalOnFix               = ISInventoryPaneContextMenu.onFix
    VSZQoLEssentials.OriginalDryMyself           = ISInventoryPaneContextMenu.dryMyself
    VSZQoLEssentials.OriginalOnDyeHair           = ISInventoryPaneContextMenu.onDyeHair
    VSZQoLEssentials.OriginalOnWringClothing     = ISInventoryPaneContextMenu.onWringClothing
    VSZQoLEssentials.OriginalOnClothingItemExtra = ISInventoryPaneContextMenu.onClothingItemExtra
    VSZQoLEssentials.OriginalOnLoadBullets       = ISInventoryPaneContextMenu.onLoadBulletsInMagazine
    VSZQoLEssentials.OriginalOnUnloadBullets     = ISInventoryPaneContextMenu.onUnloadBulletsFromMagazine
    VSZQoLEssentials.OriginalOnInstallPart       = ISVehiclePartMenu.onInstallPart
    VSZQoLEssentials.OriginalOnUninstallPart     = ISVehiclePartMenu.onUninstallPart
    VSZQoLEssentials.OriginalOnAddGasoline       = ISVehiclePartMenu.onAddGasoline
    VSZQoLEssentials.OriginalOnTakeGasoline      = ISVehiclePartMenu.onTakeGasoline
    VSZQoLEssentials.OriginalOnAddFuelNew        = ISVehiclePartMenu.onAddFuelNew
    VSZQoLEssentials.OriginalOnRepairEngine      = ISVehicleMechanics.onRepairEngine
    VSZQoLEssentials.OriginalOnTakeEngineParts   = ISVehicleMechanics.onTakeEngineParts
end

local ItemReturn = {}
VSZQoLEssentials.ItemReturn = ItemReturn

-- Health panel treatments that leave the item behind
local HEALTH_HANDLERS = {
    HDisinfect    = true,
    HStitch       = true,
    HRemoveGlass  = true,
    HRemoveBullet = true,
}

-- Items moved in while a wrapped call runs
local capture = nil

-- Item id -> full type of the item it turns into
local replacements = {}

function ItemReturn.Begin()

    capture = { character = nil, items = {}, leftover = nil }

end

-- Job leftovers of this type go here
function ItemReturn.SetLeftover(full_type, container)

    if container == nil then
        return
    end

    capture.leftover = { full_type = full_type, container = container }

end

function ItemReturn.Record(character, item, source)

    if source == nil or source == character:getInventory() then
        return
    end

    local after = replacements[item:getID()]
    if after == nil and instanceof(item, "DrainableComboItem") and item:getReplaceOnDeplete() ~= nil then
        after = ItemReturn.FullType(item, item:getReplaceOnDeplete())
    end

    capture.character = character
    table.insert(capture.items, { id = item:getID(), container = source, after = after })

end

function ItemReturn.InventoryIds(character)

    local ids   = {}
    local items = character:getInventory():getItems()

    for i = 0, items:size() - 1 do
        ids[items:get(i):getID()] = true
    end

    return ids

end

-- The record goes on the action that finishes the job
function ItemReturn.Finish(action)

    local record = capture
    capture      = nil
    replacements = {}

    if action == nil or record.character == nil then
        return
    end

    record.before            = ItemReturn.InventoryIds(record.character)
    record.claimed           = {}
    action.vsz_item_returns  = record

end

function ItemReturn.LastQueued(character)

    local queue = ISTimedActionQueue.getTimedActionQueue(character).queue

    return queue[#queue]

end

-- Nested wrapped calls pass through
function ItemReturn.Call(original, ...)

    if capture ~= nil then
        original(...)
        return
    end

    ItemReturn.Begin()
    local ok, exc = pcall(original, ...)

    if capture.character ~= nil then
        ItemReturn.Finish(ItemReturn.LastQueued(capture.character))
    else
        ItemReturn.Finish(nil)
    end

    if not ok then
        error(exc)
    end

end

function ItemReturn.FindNew(character, record, full_type)

    local items = character:getInventory():getItems()

    for i = 0, items:size() - 1 do
        local item = items:get(i)
        local id   = item:getID()
        if item:getFullType() == full_type and not record.before[id] and not record.claimed[id] then
            record.claimed[id] = true
            return item
        end
    end

    return nil

end

-- Vanilla return step, Disorganized keeps all
function ItemReturn.ReturnAll(character, record)

    if character:hasTrait(CharacterTrait.DISORGANIZED) then
        return
    end

    local inventory = character:getInventory()

    for index, entry in ipairs(record.items) do
        local item = inventory:getItemById(entry.id)
        if item == nil and entry.after ~= nil then
            item = ItemReturn.FindNew(character, record, entry.after)
        end
        if item ~= nil then
            record.claimed[item:getID()] = true
            if character:isEquipped(item) then
                ISTimedActionQueue.add(ISUnequipAction:new(character, item, 50))
            end
            ISCraftingUI.ReturnItemToContainer(character, item, entry.container)
        end
    end

    if record.leftover ~= nil then
        ItemReturn.ReturnLeftover(character, record)
    end

end

function ItemReturn.ReturnLeftover(character, record)

    local leftover = record.leftover
    local item     = ItemReturn.FindNew(character, record, leftover.full_type)

    while item ~= nil do
        ISCraftingUI.ReturnItemToContainer(character, item, leftover.container)
        item = ItemReturn.FindNew(character, record, leftover.full_type)
    end

end

function ItemReturn.FullType(item, item_type)

    if string.find(item_type, ".", 1, true) ~= nil then
        return item_type
    end

    return item:getModule() .. "." .. item_type

end

function ISInventoryTransferUtil.newInventoryTransferAction(character, item, srcContainer, destContainer, time)

    if capture ~= nil and destContainer == character:getInventory() then
        ItemReturn.Record(character, item, srcContainer)
    end

    return VSZQoLEssentials.OriginalNewTransfer(character, item, srcContainer, destContainer, time)

end

-- Every vanilla action ends here when it completes
function ISBaseTimedAction:perform()

    VSZQoLEssentials.OriginalBasePerform(self)

    if self.vsz_item_returns ~= nil then
        ItemReturn.ReturnAll(self.character, self.vsz_item_returns)
    end

end

-- The treatment is queued right after this one
function HealthPanelAction:perform()

    if not HEALTH_HANDLERS[self.handler.Type] or capture ~= nil then
        VSZQoLEssentials.OriginalHealthPanelPerform(self)
        return
    end

    local queue       = ISTimedActionQueue.getTimedActionQueue(self.character).queue
    local size_before = #queue

    ItemReturn.Begin()
    local ok, exc = pcall(VSZQoLEssentials.OriginalHealthPanelPerform, self)

    -- this action left the queue, the added ones now lead it
    local added = #queue - size_before + 1
    ItemReturn.Finish(queue[added])

    if not ok then
        error(exc)
    end

end

function ISInventoryPaneContextMenu.onFix(brokenObject, player, fixingNum, fixerNum, vehiclePart)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnFix, brokenObject, player, fixingNum, fixerNum, vehiclePart)

end

-- A used up towel becomes a wet one
function ISInventoryPaneContextMenu.dryMyself(item, player)

    ItemReturn.Call(VSZQoLEssentials.OriginalDryMyself, item, player)

end

function ISInventoryPaneContextMenu.onDyeHair(hairDye, playerObj, beard)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnDyeHair, hairDye, playerObj, beard)

end

function ISInventoryPaneContextMenu.onWringClothing(items, player)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnWringClothing, items, player)

end

-- The variant is a new item of the extra type
function ISInventoryPaneContextMenu.onClothingItemExtra(item, extra, playerObj)

    replacements[item:getID()] = ItemReturn.FullType(item, extra)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnClothingItemExtra, item, extra, playerObj)

end

function ISInventoryPaneContextMenu.onLoadBulletsInMagazine(playerObj, magazine, ammoCount)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnLoadBullets, playerObj, magazine, ammoCount)

end

function ISInventoryPaneContextMenu.onUnloadBulletsFromMagazine(playerObj, magazine)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnUnloadBullets, playerObj, magazine)

end

function ISVehiclePartMenu.onInstallPart(playerObj, part, item)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnInstallPart, playerObj, part, item)

end

function ISVehiclePartMenu.onUninstallPart(playerObj, part)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnUninstallPart, playerObj, part)

end

function ISVehiclePartMenu.onAddGasoline(playerObj, part)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnAddGasoline, playerObj, part)

end

function ISVehiclePartMenu.onTakeGasoline(playerObj, part, item, fuelContainerList)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnTakeGasoline, playerObj, part, item, fuelContainerList)

end

function ISVehiclePartMenu.onAddFuelNew(worldobjects, part, fuelContainerList, fuelContainer, player)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnAddFuelNew, worldobjects, part, fuelContainerList, fuelContainer, player)

end

function ISVehicleMechanics.onRepairEngine(playerObj, part)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnRepairEngine, playerObj, part)

end

function ISVehicleMechanics.onTakeEngineParts(playerObj, part)

    ItemReturn.Call(VSZQoLEssentials.OriginalOnTakeEngineParts, playerObj, part)

end
