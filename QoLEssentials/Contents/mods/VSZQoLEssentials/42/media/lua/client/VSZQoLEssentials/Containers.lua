require "VSZUtilsLib/NearbyContainers"

VSZQoLEssentials = VSZQoLEssentials or {}

local Containers = {}
VSZQoLEssentials.Containers = Containers

local NearbyContainers = VSZUtilsLib.NearbyContainers

function Containers.IsLocked(container, player)

    local parent = container:getParent()
    if instanceof(parent, "IsoThumpable") and parent:isLockedToCharacter(player) then
        return true
    end

    return false

end

function Containers.IsCarried(container, player)

    if container == player:getInventory() then
        return true
    end

    return container:isInCharacterInventory(player)

end

-- Loot window containers the player can open
function Containers.Nearby(player)

    local list = {}

    for index, container in ipairs(NearbyContainers.ForPlayer(player:getPlayerNum(), false)) do
        if not Containers.IsLocked(container, player) and not Containers.IsCarried(container, player) then
            table.insert(list, container)
        end
    end

    return list

end
