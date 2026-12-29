if isClient() then
    return
end

require "XmasDinnerCZGift/Utils"

XmasDinnerCZGift = XmasDinnerCZGift or {}

local Utils = XmasDinnerCZGift.Utils

-- Bump to drop a new package
local PACKAGE_VERSION = 11
local PACKAGE_TYPE    = "XmasDinnerCZGift.TestPackage"
local MOD_DATA_KEY    = "XmasDinnerCZGift"

-- Rosewood fire station, kitchen on the first floor
local KITCHEN_X = 8131
local KITCHEN_Y = 11739
local KITCHEN_Z = 1

local Delivery = {}
XmasDinnerCZGift.Delivery = Delivery

function Delivery.OnLoadGridsquare(square)

    if square:getX() ~= KITCHEN_X or square:getY() ~= KITCHEN_Y or square:getZ() ~= KITCHEN_Z then
        return
    end

    local mod_data          = ModData.getOrCreate(MOD_DATA_KEY)
    local delivered_version = mod_data.DeliveredVersion or 0

    if delivered_version >= PACKAGE_VERSION then
        return
    end

    square:AddWorldInventoryItem(PACKAGE_TYPE, 0.5, 0.5, 0.0)
    mod_data.DeliveredVersion = PACKAGE_VERSION

    Utils.Log(string.format("test package v%d dropped in the fire station kitchen", PACKAGE_VERSION))

end

Events.LoadGridsquare.Add(Delivery.OnLoadGridsquare)
