require "ISUI/ISInventoryPaneContextMenu"
require "TimedActions/ISTimedActionQueue"
require "TimedActions/ISEquipWeaponAction"
require "TimedActions/ISUnequipAction"
require "TimedActions/ISRemoveWeaponUpgrade"
require "TimedActions/ISEjectMagazine"
require "TimedActions/ISUnloadBulletsFromFirearm"
require "TimedActions/ISRackFirearm"

VSZGunStrip = VSZGunStrip or {}

local Stripper = {}
VSZGunStrip.Stripper = Stripper

local EQUIP_TIME = 50

local function PredicateNotBroken(item)

    return not item:isBroken()

end

function Stripper.IsFirearm(item)

    if not instanceof(item, "HandWeapon") then
        return false
    end

    return item:isRanged()

end

-- What is on the gun at the moment of the click
function Stripper.Inspect(player, weapon)

    local report = {}
    report.part_types   = {}
    report.part_names   = {}
    report.magazine     = weapon:isContainsClip()
    report.loose_rounds = 0
    report.chamber      = false

    local parts = weapon:getDetachableWeaponParts(player)
    for index = 0, parts:size() - 1 do
        local part = parts:get(index)
        table.insert(report.part_types, part:getPartType())
        table.insert(report.part_names, part:getName())
    end

    if weapon:getMagazineType() == nil then
        report.loose_rounds = weapon:getCurrentAmmoCount()
    end

    if weapon:haveChamber() then
        report.chamber = weapon:isRoundChambered() or weapon:isSpentRoundChambered() or weapon:isJammed()
    end

    return report

end

function Stripper.NeedsUnload(report)

    return report.magazine or report.loose_rounds > 0 or report.chamber

end

function Stripper.HasWork(report)

    return #report.part_types > 0 or Stripper.NeedsUnload(report)

end

function Stripper.Equip(player, item)

    local held = player:getPrimaryHandItem()
    if held ~= nil and isForceDropHeavyItem(held) then
        ISTimedActionQueue.add(ISUnequipAction:new(player, held, EQUIP_TIME))
    end

    ISTimedActionQueue.add(ISEquipWeaponAction:new(player, item, EQUIP_TIME, true, false))

end

function Stripper.QueuePartRemoval(player, weapon, part_types)

    local screwdriver = player:getInventory():getFirstTagEvalRecurse(ItemTag.SCREWDRIVER, PredicateNotBroken)
    if screwdriver ~= nil then
        ISInventoryPaneContextMenu.transferIfNeeded(player, screwdriver)
        Stripper.Equip(player, screwdriver)
    end

    for index, part_type in ipairs(part_types) do
        ISTimedActionQueue.add(ISRemoveWeaponUpgrade:new(player, weapon, part_type))
    end

end

-- Eject first or the rack chambers a new round
function Stripper.QueueUnload(player, weapon, report)

    Stripper.Equip(player, weapon)

    if report.magazine then
        ISTimedActionQueue.add(ISEjectMagazine:new(player, weapon))
    end

    if report.loose_rounds > 0 then
        ISTimedActionQueue.add(ISUnloadBulletsFromFirearm:new(player, weapon))
    end

    if report.chamber then
        ISTimedActionQueue.add(ISRackFirearm:new(player, weapon))
    end

end

function Stripper.Strip(player, weapon)

    local report = Stripper.Inspect(player, weapon)
    if not Stripper.HasWork(report) then
        return
    end

    ISInventoryPaneContextMenu.transferIfNeeded(player, weapon)

    if #report.part_types > 0 then
        Stripper.QueuePartRemoval(player, weapon, report.part_types)
    end

    if Stripper.NeedsUnload(report) then
        Stripper.QueueUnload(player, weapon, report)
    end

end
