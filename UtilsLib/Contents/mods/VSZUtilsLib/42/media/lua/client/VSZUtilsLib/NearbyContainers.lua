VSZUtilsLib = VSZUtilsLib or {}

local NearbyContainers = {}
VSZUtilsLib.NearbyContainers = NearbyContainers

-- Containers the loot window shows, floor included
function NearbyContainers.ForPlayer(player_num, refresh)

    local list = {}
    local loot = getPlayerLoot(player_num)
    if loot == nil then
        return list
    end

    -- the floor list is rebuilt only on refresh, items dropped a moment ago are not in it yet
    if refresh then
        loot:refreshBackpacks()
    end

    for index, button in ipairs(loot.backpacks) do
        if button.inventory ~= nil then
            table.insert(list, button.inventory)
        end
    end

    return list

end
