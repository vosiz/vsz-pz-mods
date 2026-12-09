require "GearLoadouts/Items"

local Snapshot = {}
GearLoadouts.Snapshot = Snapshot

local Items = GearLoadouts.Items

local function NewEntry(item)

    local entry = {}
    entry.id   = item:getID()
    entry.type = item:getFullType()

    if item:IsInventoryContainer() then
        entry.contents = {}

        for index, inner in ipairs(Items.List(item:getInventory())) do
            table.insert(entry.contents, NewEntry(inner))
        end
    end

    return entry

end

function Snapshot.Take(player, name)

    local loadout = {}
    loadout.name       = name
    loadout.worn       = {}
    loadout.attached   = {}
    loadout.carried    = {}
    loadout.primary    = nil
    loadout.secondary  = nil
    loadout.two_handed = false

    local primary   = player:getPrimaryHandItem()
    local secondary = player:getSecondaryHandItem()

    if primary ~= nil and not Items.IsKey(primary) then
        loadout.primary = NewEntry(primary)
    end

    -- a two-handed item sits in both hands
    if secondary ~= nil and not Items.IsKey(secondary) then
        if secondary == primary then
            loadout.two_handed = true
        else
            loadout.secondary = NewEntry(secondary)
        end
    end

    local worn_ids = Items.WornIds(player)

    for index, item in ipairs(Items.List(player:getInventory())) do
        local place = Items.PlaceOf(player, item, worn_ids)

        if place == "worn" then
            table.insert(loadout.worn, NewEntry(item))
        elseif place == "carried" then
            table.insert(loadout.carried, NewEntry(item))
        elseif place ~= "primary" and place ~= "secondary" then
            local entry = NewEntry(item)
            entry.slot = item:getAttachedSlotType()

            table.insert(loadout.attached, entry)
        end
    end

    return loadout

end
