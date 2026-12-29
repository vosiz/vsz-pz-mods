require "ISUI/ISCraftingUI"
require "ISUI/ISInventoryPaneContextMenu"
require "ISUI/ISWorldObjectContextMenu"
require "TimedActions/ISWashClothing"
require "TimedActions/ISWashYourself"
require "VSZQoLEssentials/Containers"

VSZQoLEssentials = VSZQoLEssentials or {}

if VSZQoLEssentials.OriginalOnWashYourself == nil then
    VSZQoLEssentials.OriginalOnWashYourself      = ISWorldObjectContextMenu.onWashYourself
    VSZQoLEssentials.OriginalOnWashClothing      = ISWorldObjectContextMenu.onWashClothing
    VSZQoLEssentials.OriginalWashYourselfNew     = ISWashYourself.new
    VSZQoLEssentials.OriginalWashClothingNew     = ISWashClothing.new
    VSZQoLEssentials.OriginalWashYourselfPerform = ISWashYourself.perform
    VSZQoLEssentials.OriginalWashClothingPerform = ISWashClothing.perform
end

local NearbySoap = {}
VSZQoLEssentials.NearbySoap = NearbySoap

local Containers = VSZQoLEssentials.Containers

-- Soap still on its way into the inventory
local pending        = nil
local pending_return = nil

local GOOD_COLOR  = "<RGB:0.5,1,0.5> "
local PLAIN_COLOR = " <RGB:1,1,1>"

function NearbySoap.Find(player, needed, with_liquid)

    local found = {}
    local list  = player:getInventory():getSoapList(nil, with_liquid)

    if ISWashClothing.GetSoapRemaining(list) >= needed then
        return found, ISWashClothing.GetSoapRemaining(list)
    end

    for index, container in ipairs(Containers.Nearby(player)) do
        local soaps = container:getSoapList(nil, with_liquid)
        for i = 0, soaps:size() - 1 do
            local soap = soaps:get(i)
            list:add(soap)
            table.insert(found, soap)
            if ISWashClothing.GetSoapRemaining(list) >= needed then
                return found, ISWashClothing.GetSoapRemaining(list)
            end
        end
    end

    return found, ISWashClothing.GetSoapRemaining(list)

end

-- Ids, the item object can change on the way in multiplayer
function NearbySoap.Fetch(player, soaps)

    pending        = ArrayList.new()
    pending_return = { last = nil, soaps = {} }

    for index, soap in ipairs(soaps) do
        table.insert(pending_return.soaps, { id = soap:getID(), container = soap:getContainer() })
        ISInventoryPaneContextMenu.transferIfNeeded(player, soap)
        pending:add(soap)
    end

end

function NearbySoap.Done()

    pending        = nil
    pending_return = nil

end

function NearbySoap.Remember(action)

    if pending == nil then
        return
    end

    for i = 0, pending:size() - 1 do
        action.soaps:add(pending:get(i))
    end

    action.soap_return  = pending_return
    pending_return.last = action

end

-- After the last wash, a cancel keeps the soap like vanilla
function NearbySoap.ReturnSoaps(action)

    local record = action.soap_return
    if record == nil or record.last ~= action then
        return
    end

    local inventory = action.character:getInventory()

    for index, entry in ipairs(record.soaps) do
        local soap = inventory:getItemById(entry.id)
        if soap ~= nil then
            ISCraftingUI.ReturnItemToContainer(action.character, soap, entry.container)
        end
    end

end

function NearbySoap.WithPending(soap_list)

    local list = ArrayList.new()

    if soap_list ~= nil then
        for i = 0, soap_list:size() - 1 do
            list:add(soap_list:get(i))
        end
    end

    for i = 0, pending:size() - 1 do
        list:add(pending:get(i))
    end

    return list

end

function NearbySoap.OnWashYourself(player, sink, soap_list)

    local soaps = NearbySoap.Find(player, ISWashYourself.GetRequiredSoap(player), false)
    if #soaps == 0 then
        return VSZQoLEssentials.OriginalOnWashYourself(player, sink, soap_list)
    end

    NearbySoap.Fetch(player, soaps)
    VSZQoLEssentials.OriginalOnWashYourself(player, sink, NearbySoap.WithPending(soap_list))
    NearbySoap.Done()

end

function NearbySoap.ClothingNeeded(wash_list, single_clothing)

    if wash_list ~= nil then
        return ISWorldObjectContextMenu.calculateSoapAndWaterRequired(wash_list)
    end

    if single_clothing ~= nil then
        return ISWashClothing.GetRequiredSoap(single_clothing)
    end

    return 0

end

function NearbySoap.OnWashClothing(player, sink, soap_list, wash_list, single_clothing)

    local soaps = NearbySoap.Find(player, NearbySoap.ClothingNeeded(wash_list, single_clothing), true)
    if #soaps == 0 then
        return VSZQoLEssentials.OriginalOnWashClothing(player, sink, soap_list, wash_list, single_clothing)
    end

    NearbySoap.Fetch(player, soaps)
    VSZQoLEssentials.OriginalOnWashClothing(player, sink, NearbySoap.WithPending(soap_list), wash_list, single_clothing)
    NearbySoap.Done()

end

function NearbySoap.ReplacePlain(text, old, new)

    local first, last = string.find(text, old, 1, true)
    if first == nil then
        return text
    end

    return string.sub(text, 1, first - 1) .. new .. string.sub(text, last + 1)

end

function NearbySoap.NearbyText(remaining, needed)

    return string.format("%s%s: %.2f / %.0f%s", GOOD_COLOR, getText("IGUI_VSZQoLEssentials_SoapNearby"), math.min(remaining, needed), needed, PLAIN_COLOR)

end

-- The tooltip text is built in Java from the inventory only
function NearbySoap.FixTooltip(option, remaining, needed)

    local tooltip = option.toolTip
    if tooltip == nil or tooltip.description == nil then
        return
    end

    tooltip.description = NearbySoap.ReplacePlain(tooltip.description, getText("IGUI_Washing_WithoutSoap"), NearbySoap.NearbyText(remaining, needed))

end

function NearbySoap.HasWarning(option)

    if option.toolTip == nil or option.toolTip.description == nil then
        return false
    end

    return string.find(option.toolTip.description, getText("IGUI_Washing_WithoutSoap"), 1, true) ~= nil

end

-- Java menu calls its own onSelect, ours is param1
function NearbySoap.CheckOption(option, player)

    if not NearbySoap.HasWarning(option) then
        return
    end

    local needed      = nil
    local with_liquid = true

    if option.param1 == NearbySoap.OnWashYourself then
        needed      = ISWashYourself.GetRequiredSoap(player)
        with_liquid = false
    elseif option.param1 == NearbySoap.OnWashClothing then
        needed = NearbySoap.ClothingNeeded(option.param5, option.param6)
    end

    if needed == nil then
        return
    end

    local soaps, remaining = NearbySoap.Find(player, needed, with_liquid)
    if #soaps > 0 and remaining >= needed then
        NearbySoap.FixTooltip(option, remaining, needed)
    end

end

function NearbySoap.CheckMenu(menu, player)

    for index, option in ipairs(menu.options) do
        NearbySoap.CheckOption(option, player)
        if option.subOption ~= nil then
            local submenu = menu:getSubMenu(option.subOption)
            if submenu ~= nil then
                NearbySoap.CheckMenu(submenu, player)
            end
        end
    end

end

function NearbySoap.OnFillWorldObjectContextMenu(player_num, context, worldobjects, test)

    if test then
        return
    end

    NearbySoap.CheckMenu(context, getSpecificPlayer(player_num))

end

function ISWashYourself:new(character, sink)

    local action = VSZQoLEssentials.OriginalWashYourselfNew(self, character, sink)
    if pending == nil then
        return action
    end

    NearbySoap.Remember(action)
    action.useSoap = ISWashYourself.GetRequiredSoap(character) <= ISWashClothing.GetSoapRemaining(action.soaps)
    action.maxTime = action:getDuration()

    return action

end

-- Vanilla names, the server rebuilds the action by them
function ISWashClothing:new(character, sink, item, bloodAmount, dirtAmount, noSoap)

    local action = VSZQoLEssentials.OriginalWashClothingNew(self, character, sink, item, bloodAmount, dirtAmount, noSoap)

    NearbySoap.Remember(action)

    return action

end

function ISWashYourself:perform()

    VSZQoLEssentials.OriginalWashYourselfPerform(self)

    NearbySoap.ReturnSoaps(self)

end

function ISWashClothing:perform()

    VSZQoLEssentials.OriginalWashClothingPerform(self)

    NearbySoap.ReturnSoaps(self)

end

ISWorldObjectContextMenu.onWashYourself = NearbySoap.OnWashYourself
ISWorldObjectContextMenu.onWashClothing = NearbySoap.OnWashClothing

Events.OnFillWorldObjectContextMenu.Add(NearbySoap.OnFillWorldObjectContextMenu)
