require "luautils"
require "ISUI/ISCraftingUI"
require "ISUI/ISInventoryPaneContextMenu"
require "ISUI/ISWorldObjectContextMenu"
require "TimedActions/ISTimedActionQueue"
require "TimedActions/ISWashClothing"
require "TimedActions/ISWashYourself"
require "VSZQoLEssentials/NearbySoap"

VSZQoLEssentials = VSZQoLEssentials or {}

if VSZQoLEssentials.OriginalWashClothingPerformBags == nil then
    VSZQoLEssentials.OriginalWashClothingPerformBags = ISWashClothing.perform
end

local WashEverything = {}
VSZQoLEssentials.WashEverything = WashEverything

local NearbySoap = VSZQoLEssentials.NearbySoap

-- Yourself is queued first, then the groups in this order
local GROUP_ORDER = { "clothing", "containers", "weapons", "rest" }

local GROUP_OPTIONS = {
    clothing   = "ContextMenu_WashAllClothing",
    containers = "ContextMenu_WashAllContainer",
    weapons    = "ContextMenu_WashAllWeapon",
    rest       = "ContextMenu_WashAllBandage",
}

function WashEverything.GroupOfOption(name)

    for group, text in pairs(GROUP_OPTIONS) do
        if name == getText(text) then
            return group
        end
    end

    return nil

end

-- Same filters as the vanilla Wash menu (Java)
function WashEverything.GroupOfItem(item)

    local category = item:getCategory()

    if item:hasTag(ItemTag.CAN_BE_WASHED) then
        if item:getJobDelta() == 0 then
            return "rest"
        end
    elseif category == "Clothing" then
        if not item:isHidden() and (item:hasBlood() or item:hasDirt()) and not item:hasTag(ItemTag.BREAK_WHEN_WET) then
            return "clothing"
        end
    elseif category == "Weapon" then
        if item:hasBlood() then
            return "weapons"
        end
    elseif category == "Container" then
        if not item:isHidden() and (item:hasBlood() or item:hasDirt()) then
            return "containers"
        end
    end

    return nil

end

-- The vanilla group lists, taken from its own options
function WashEverything.ReadMenu(submenu)

    local parts = { yourself = false, sink = nil, groups = {} }

    for index, option in ipairs(submenu.options) do
        if option.param1 == NearbySoap.OnWashYourself then
            parts.yourself = true
            parts.sink     = option.param3
        elseif option.param1 == NearbySoap.OnWashClothing and option.param5 ~= nil then
            local group = WashEverything.GroupOfOption(option.name)
            if group ~= nil then
                parts.groups[group] = option.param5
                parts.sink          = option.param3
            end
        end
    end

    return parts

end

function WashEverything.PartCount(parts)

    local count = 0

    if parts.yourself then
        count = count + 1
    end

    for group, list in pairs(parts.groups) do
        count = count + 1
    end

    return count

end

-- One level only: the bags the character wears
function WashEverything.BagEntries(player)

    local entries = {}
    local worn    = player:getWornItems()

    for w = 0, worn:size() - 1 do
        local bag = worn:get(w):getItem()
        if bag:IsInventoryContainer() then
            local items = bag:getInventory():getItems()
            for i = 0, items:size() - 1 do
                local item  = items:get(i)
                local group = WashEverything.GroupOfItem(item)
                if group ~= nil then
                    table.insert(entries, { item = item, bag = bag:getInventory(), group = group })
                end
            end
        end
    end

    return entries

end

function WashEverything.LessSoap(a, b)

    return ISWashClothing.GetRequiredSoap(a.item) < ISWashClothing.GetRequiredSoap(b.item)

end

-- Vanilla groups + bag items, each group sorted like vanilla
function WashEverything.Entries(player, parts, with_bags)

    local by_group = {}

    for index, group in ipairs(GROUP_ORDER) do
        by_group[group] = {}
        if parts.groups[group] ~= nil then
            for i, item in ipairs(parts.groups[group]) do
                table.insert(by_group[group], { item = item, bag = nil, group = group })
            end
        end
    end

    if with_bags then
        for index, entry in ipairs(WashEverything.BagEntries(player)) do
            table.insert(by_group[entry.group], entry)
        end
    end

    local entries = {}

    for index, group in ipairs(GROUP_ORDER) do
        table.sort(by_group[group], WashEverything.LessSoap)
        for i, entry in ipairs(by_group[group]) do
            table.insert(entries, entry)
        end
    end

    return entries

end

function WashEverything.SoapNeeded(player, yourself, entries)

    local needed = 0

    if yourself then
        needed = ISWashYourself.GetRequiredSoap(player)
    end

    for index, entry in ipairs(entries) do
        needed = needed + ISWashClothing.GetRequiredSoap(entry.item)
    end

    return needed

end

-- Copy of the amounts vanilla onWashClothing passes
function WashEverything.Amounts(item)

    local blood = 0
    local dirt  = 0

    if instanceof(item, "Clothing") or instanceof(item, "InventoryContainer") then
        local parts = BloodClothingType.getCoveredParts(item:getBloodClothingType())
        if parts ~= nil then
            for i = 0, parts:size() - 1 do
                blood = blood + item:getBlood(parts:get(i))
            end
        end
        if item:getDirtiness() > 0 then
            dirt = item:getDirtiness()
        end
    else
        blood = item:getBloodLevel()
    end

    return blood, dirt

end

-- Bag items go in, get washed and go back to their bag
function WashEverything.QueueItem(player, sink, entry, no_soap, run)

    local item        = entry.item
    local blood, dirt = WashEverything.Amounts(item)

    if entry.bag ~= nil then
        ISInventoryPaneContextMenu.transferIfNeeded(player, item)
    end

    local action = ISWashClothing:new(player, sink, item, blood, dirt, no_soap)
    ISTimedActionQueue.add(action)

    if entry.bag == nil then
        return
    end

    -- a dirty bandage becomes a new item, found in perform
    if item:getItemAfterCleaning() == nil then
        ISCraftingUI.ReturnItemToContainer(player, item, entry.bag)
    else
        action.bag_return = { bag = entry.bag, after = item:getItemAfterCleaning(), run = run }
    end

end

function WashEverything.InventoryIds(player)

    local ids   = {}
    local items = player:getInventory():getItems()

    for i = 0, items:size() - 1 do
        ids[items:get(i):getID()] = true
    end

    return ids

end

-- Soap is split item by item, like vanilla onWashClothing
function WashEverything.Queue(player, parts, entries)

    local soap_list = NearbySoap.WithPending(player:getInventory():getSoapList(nil, true))
    local remaining = ISWashClothing.GetSoapRemaining(soap_list)
    local run       = { before = WashEverything.InventoryIds(player), claimed = {} }

    if parts.yourself then
        ISTimedActionQueue.add(ISWashYourself:new(player, parts.sink))
        remaining = remaining - math.min(remaining, ISWashYourself.GetRequiredSoap(player))
    end

    for index, entry in ipairs(entries) do
        local no_soap = true
        if remaining > 0 then
            no_soap   = false
            remaining = remaining - math.min(remaining, ISWashClothing.GetRequiredSoap(entry.item))
        end
        WashEverything.QueueItem(player, parts.sink, entry, no_soap, run)
    end

end

function WashEverything.Run(player, parts, with_bags)

    local entries = WashEverything.Entries(player, parts, with_bags)
    local needed  = WashEverything.SoapNeeded(player, parts.yourself, entries)
    local soaps   = NearbySoap.Find(player, needed, true)

    NearbySoap.Fetch(player, soaps)
    if luautils.walkAdjObject(player, parts.sink, true, true) then
        WashEverything.Queue(player, parts, entries)
    end
    NearbySoap.Done()

end

-- The new clean item: right type, not there before the wash
function WashEverything.ReturnCleaned(action)

    local record = action.bag_return
    if record == nil then
        return
    end

    local items = action.character:getInventory():getItems()

    for i = 0, items:size() - 1 do
        local item = items:get(i)
        local id   = item:getID()
        if item:getFullType() == record.after and not record.run.before[id] and not record.run.claimed[id] then
            record.run.claimed[id] = true
            ISCraftingUI.ReturnItemToContainer(action.character, item, record.bag)
            return
        end
    end

end

function WashEverything.WaterNeeded(player, yourself, entries)

    local needed = 0

    if yourself then
        needed = ISWashYourself.GetRequiredWater(player)
    end

    for index, entry in ipairs(entries) do
        needed = needed + ISWashClothing.GetRequiredWater(entry.item)
    end

    return needed

end

-- Same lines as the vanilla wash tooltips
function WashEverything.Tooltip(option, player, parts, with_bags)

    local entries      = WashEverything.Entries(player, parts, with_bags)
    local soap_needed  = WashEverything.SoapNeeded(player, parts.yourself, entries)
    local water_needed = WashEverything.WaterNeeded(player, parts.yourself, entries)
    local water_left   = parts.sink:getFluidAmount()

    local soaps, soap_left = NearbySoap.Find(player, soap_needed, true)

    local soap_line = nil
    if soap_left < soap_needed then
        soap_line = getText("IGUI_Washing_WithoutSoap")
    elseif #soaps > 0 then
        soap_line = NearbySoap.NearbyText(soap_left, soap_needed)
    else
        soap_line = string.format("%s: %.2f / %.0f", getText("IGUI_Washing_Soap"), math.min(soap_left, soap_needed), soap_needed)
    end

    local tooltip = ISWorldObjectContextMenu.addToolTip()
    tooltip.description = string.format("%s <LINE> %s: %.2f / %.0f", soap_line, getText("ContextMenu_WaterName"), math.min(water_left, water_needed), water_needed)
    option.toolTip = tooltip

end

function WashEverything.AddOptions(submenu, player)

    local parts = WashEverything.ReadMenu(submenu)
    if parts.sink == nil then
        return
    end

    if #WashEverything.BagEntries(player) > 0 then
        local option = submenu:addOptionOnTop(getText("ContextMenu_VSZQoLEssentials_WashEverythingBags"), player, WashEverything.Run, parts, true)
        WashEverything.Tooltip(option, player, parts, true)
    end

    if WashEverything.PartCount(parts) >= 2 then
        local option = submenu:addOptionOnTop(getText("ContextMenu_VSZQoLEssentials_WashEverything"), player, WashEverything.Run, parts, false)
        WashEverything.Tooltip(option, player, parts, false)
    end

end

function WashEverything.CheckMenu(menu, player)

    for index, option in ipairs(menu.options) do
        if option.subOption ~= nil then
            local submenu = menu:getSubMenu(option.subOption)
            if submenu ~= nil then
                if option.name == getText("ContextMenu_Wash") then
                    WashEverything.AddOptions(submenu, player)
                else
                    WashEverything.CheckMenu(submenu, player)
                end
            end
        end
    end

end

function WashEverything.OnFillWorldObjectContextMenu(player_num, context, worldobjects, test)

    if test then
        return
    end

    WashEverything.CheckMenu(context, getSpecificPlayer(player_num))

end

function ISWashClothing:perform()

    VSZQoLEssentials.OriginalWashClothingPerformBags(self)

    WashEverything.ReturnCleaned(self)

end

Events.OnFillWorldObjectContextMenu.Add(WashEverything.OnFillWorldObjectContextMenu)
