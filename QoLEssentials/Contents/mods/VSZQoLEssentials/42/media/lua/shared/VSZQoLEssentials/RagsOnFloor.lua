require "Entity/TimedActions/ISHandcraftAction"

VSZQoLEssentials = VSZQoLEssentials or {}

if VSZQoLEssentials.OriginalPerformRecipe == nil then
    VSZQoLEssentials.OriginalPerformRecipe = ISHandcraftAction.performRecipe
end

local RagsOnFloor = {}
VSZQoLEssentials.RagsOnFloor = RagsOnFloor

local RIP_RECIPES = {
    RipClothing      = true,
    RipDenimClothing = true,
}

function RagsOnFloor.ItemIds(inventory)

    local ids   = {}
    local items = inventory:getItems()

    for i = 0, items:size() - 1 do
        ids[items:get(i):getID()] = true
    end

    return ids

end

function RagsOnFloor.Drop(inventory, square, item)

    local world_item = square:AddWorldInventoryItem(item, ZombRandFloat(0.1, 0.9), ZombRandFloat(0.1, 0.9), 0.0, false)
    if world_item ~= nil and world_item:getWorldItem() ~= nil then
        world_item:getWorldItem():setIgnoreRemoveSandbox(true)
        world_item:getWorldItem():transmitCompleteItemToClients()
    end

    inventory:Remove(item)
    sendRemoveItemFromContainer(inventory, item)

end

function RagsOnFloor.DropNewItems(character, known_ids)

    local square = character:getCurrentSquare()
    if square == nil then
        return
    end

    local inventory = character:getInventory()
    local items     = inventory:getItems()
    local new_items = {}

    -- dropping shrinks the list, so collect first
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if not known_ids[item:getID()] then
            table.insert(new_items, item)
        end
    end

    for index, item in ipairs(new_items) do
        RagsOnFloor.Drop(inventory, square, item)
    end

end

-- Runs on the server in multiplayer
function ISHandcraftAction:performRecipe()

    if self.craftRecipe == nil or not RIP_RECIPES[self.craftRecipe:getName()] then
        return VSZQoLEssentials.OriginalPerformRecipe(self)
    end

    local known_ids = RagsOnFloor.ItemIds(self.character:getInventory())

    VSZQoLEssentials.OriginalPerformRecipe(self)

    RagsOnFloor.DropNewItems(self.character, known_ids)

end
