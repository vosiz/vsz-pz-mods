GearLoadouts = GearLoadouts or {}

local Items = {}
GearLoadouts.Items = Items

function Items.IsKey(item)

    if instanceof(item, "Key") then
        return true
    end

    return item:getType() == "KeyRing" or item:hasTag(ItemTag.KEY_RING)

end

-- Keys and key rings are never part of a loadout
function Items.List(container)

    local list  = {}
    local items = container:getItems()

    for index = 0, items:size() - 1 do
        local item = items:get(index)
        if not Items.IsKey(item) then
            table.insert(list, item)
        end
    end

    return list

end

-- Bags in hands are listed as worn too
function Items.WornIds(player)

    local ids  = {}
    local worn = player:getWornItems()

    for index = 0, worn:size() - 1 do
        local item = worn:get(index):getItem()
        if item ~= nil and not player:isHandItem(item) then
            ids[item:getID()] = true
        end
    end

    return ids

end

function Items.InPlaceKey(container_item)

    return string.format("in:%d", container_item:getID())

end

function Items.AttachedKey(slot_type)

    return string.format("attached:%s", tostring(slot_type))

end

-- Where the item is now, comparable with a loadout place
function Items.PlaceOf(player, item, worn_ids)

    if player:getPrimaryHandItem() == item then
        return "primary"
    end

    if player:getSecondaryHandItem() == item then
        return "secondary"
    end

    local container = item:getContainer()

    if container == player:getInventory() then
        if worn_ids[item:getID()] then
            return "worn"
        end

        if item:getAttachedSlot() > -1 then
            return Items.AttachedKey(item:getAttachedSlotType())
        end

        return "carried"
    end

    if container ~= nil and container:getContainingItem() ~= nil then
        return Items.InPlaceKey(container:getContainingItem())
    end

    return "world"

end

-- Higher condition first, then more uses left
function Items.IsBetter(item, other)

    local condition       = Items.ConditionRatio(item)
    local other_condition = Items.ConditionRatio(other)

    if condition ~= other_condition then
        return condition > other_condition
    end

    return Items.UsesLeft(item) > Items.UsesLeft(other)

end

function Items.ConditionRatio(item)

    local max = item:getConditionMax()
    if max <= 0 then
        return 1
    end

    return item:getCondition() / max

end

function Items.UsesLeft(item)

    if instanceof(item, "DrainableComboItem") then
        return item:getCurrentUsesFloat()
    end

    return 1

end
