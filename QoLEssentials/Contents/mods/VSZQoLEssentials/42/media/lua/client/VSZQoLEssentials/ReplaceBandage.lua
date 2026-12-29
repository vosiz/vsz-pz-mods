require "ISUI/ISInventoryPaneContextMenu"
require "TimedActions/ISApplyBandage"
require "TimedActions/ISTimedActionQueue"
require "XpSystem/ISUI/ISHealthPanel"

VSZQoLEssentials = VSZQoLEssentials or {}

if VSZQoLEssentials.OriginalBodyPartContextMenu == nil then
    VSZQoLEssentials.OriginalBodyPartContextMenu = ISHealthPanel.doBodyPartContextMenu
end

local ReplaceBandage = {}
VSZQoLEssentials.ReplaceBandage = ReplaceBandage

function ReplaceBandage.AddFromContainer(found, container)

    local items = container:getItems()

    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item:getBandagePower() > 0 and found[item:getFullType()] == nil then
            found[item:getFullType()] = item
        end
    end

end

-- Same places as the vanilla Bandage option
function ReplaceBandage.FindBandages(doctor)

    local found      = {}
    local containers = ISInventoryPaneContextMenu.getContainers(doctor)

    for c = 0, containers:size() - 1 do
        local container = containers:get(c)
        ReplaceBandage.AddFromContainer(found, container)
        local items = container:getItems()
        for i = 0, items:size() - 1 do
            if items:get(i):IsInventoryContainer() then
                ReplaceBandage.AddFromContainer(found, items:get(i):getInventory())
            end
        end
    end

    return found

end

-- Kahlua has no next()
function ReplaceBandage.HasAny(map)

    for key, value in pairs(map) do
        return true
    end

    return false

end

function ReplaceBandage.IsDirty(body_part)

    return body_part:bandaged() and body_part:getBandageLife() <= 0

end

-- Vanilla actions: remove, fetch the new one, apply
function ReplaceBandage.OnSelect(target, item_type)

    local bandage = ReplaceBandage.FindBandages(target.doctor)[item_type]
    if bandage == nil or not ReplaceBandage.IsDirty(target.body_part) then
        return
    end

    ISTimedActionQueue.add(ISApplyBandage:new(target.doctor, target.patient, nil, target.body_part, false))
    ISInventoryPaneContextMenu.transferIfNeeded(target.doctor, bandage)
    ISTimedActionQueue.add(ISApplyBandage:new(target.doctor, target.patient, bandage, target.body_part, true))

end

function ReplaceBandage.AddOption(panel, body_part)

    if not ReplaceBandage.IsDirty(body_part) then
        return
    end

    local doctor   = panel.otherPlayer or panel.character
    local bandages = ReplaceBandage.FindBandages(doctor)
    if not ReplaceBandage.HasAny(bandages) then
        return
    end

    local context = getPlayerContextMenu(doctor:getPlayerNum())
    local target  = { doctor = doctor, patient = panel.character, body_part = body_part }
    local option  = context:insertOptionAfter(getText("ContextMenu_Remove_Bandage"), getText("ContextMenu_VSZQoLEssentials_ReplaceBandage"), nil)
    local submenu = context:getNew(context)

    context:addSubMenu(option, submenu)

    for item_type, item in pairs(bandages) do
        local sub_option = submenu:addOption(item:getName(), target, ReplaceBandage.OnSelect, item_type)
        sub_option.itemForTexture = item
    end

end

function ISHealthPanel:doBodyPartContextMenu(bodyPart, x, y)

    VSZQoLEssentials.OriginalBodyPartContextMenu(self, bodyPart, x, y)

    ReplaceBandage.AddOption(self, bodyPart)

end
