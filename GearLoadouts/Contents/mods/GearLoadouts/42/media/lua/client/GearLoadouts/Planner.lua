require "GearLoadouts/Items"
require "VSZUtilsLib/NearbyContainers"

local Planner = {}
GearLoadouts.Planner = Planner

local Items            = GearLoadouts.Items
local NearbyContainers = VSZUtilsLib.NearbyContainers

local function AddContainer(pool, player, container, on_player, worn_ids)

    for index, item in ipairs(Items.List(container)) do
        local id = item:getID()

        -- the loot window may list a bag on its own and inside its container too
        if pool.by_id[id] == nil then
            local record = {}
            record.item      = item
            record.on_player = on_player
            record.place     = Items.PlaceOf(player, item, worn_ids)

            pool.by_id[id] = record

            local full_type = item:getFullType()
            if pool.by_type[full_type] == nil then
                pool.by_type[full_type] = {}
            end
            table.insert(pool.by_type[full_type], record)

            if item:IsInventoryContainer() then
                AddContainer(pool, player, item:getInventory(), on_player, worn_ids)
            end
        end
    end

end

-- Everything on the player and in reach
function Planner.BuildPool(player)

    local pool = {}
    pool.by_id   = {}
    pool.by_type = {}

    local worn_ids = Items.WornIds(player)

    AddContainer(pool, player, player:getInventory(), true, worn_ids)

    for index, container in ipairs(NearbyContainers.ForPlayer(player:getPlayerNum(), true)) do
        AddContainer(pool, player, container, false, worn_ids)
    end

    return pool

end

local function AddNodes(nodes, entry, place, parent)

    local node = {}
    node.entry  = entry
    node.place  = place
    node.parent = parent

    table.insert(nodes, node)

    if entry.contents ~= nil then
        for index, inner in ipairs(entry.contents) do
            AddNodes(nodes, inner, "in", node)
        end
    end

end

-- Parents always come before their contents
local function BuildNodes(loadout)

    local nodes = {}

    for index, entry in ipairs(loadout.worn) do
        AddNodes(nodes, entry, "worn", nil)
    end

    if loadout.primary ~= nil then
        AddNodes(nodes, loadout.primary, "primary", nil)
    end

    if loadout.secondary ~= nil then
        AddNodes(nodes, loadout.secondary, "secondary", nil)
    end

    for index, entry in ipairs(loadout.attached) do
        AddNodes(nodes, entry, Items.AttachedKey(entry.slot), nil)
    end

    for index, entry in ipairs(loadout.carried) do
        AddNodes(nodes, entry, "carried", nil)
    end

    return nodes

end

-- Nil while the parent bag has no item
function Planner.PlaceKey(plan, node)

    if node.place ~= "in" then
        return node.place
    end

    local parent = plan.assigned[node.parent]
    if parent == nil then
        return nil
    end

    return Items.InPlaceKey(parent.item)

end

function Planner.IsInPlace(plan, node)

    local record = plan.assigned[node]
    if record == nil then
        return false
    end

    return record.place == Planner.PlaceKey(plan, node)

end

local function Assign(plan, node, record)

    plan.assigned[node]            = record
    plan.used[record.item:getID()] = node

end

local function FindExact(plan, node)

    local record = plan.pool.by_id[node.entry.id]
    if record == nil or plan.used[node.entry.id] ~= nil then
        return nil
    end

    -- ids are reused once an item is gone
    if record.item:getFullType() ~= node.entry.type then
        return nil
    end

    return record

end

local function FindInPlace(plan, node)

    local place = Planner.PlaceKey(plan, node)
    if place == nil then
        return nil
    end

    for index, record in ipairs(plan.pool.by_type[node.entry.type] or {}) do
        if plan.used[record.item:getID()] == nil and record.place == place then
            return record
        end
    end

    return nil

end

-- Items on the player elsewhere are not taken
local function FindBest(plan, node)

    local best = nil

    for index, record in ipairs(plan.pool.by_type[node.entry.type] or {}) do
        if plan.used[record.item:getID()] == nil and not record.on_player then
            if best == nil or Items.IsBetter(record.item, best.item) then
                best = record
            end
        end
    end

    return best

end

function Planner.Plan(player, loadout)

    local plan = {}
    plan.pool     = Planner.BuildPool(player)
    plan.nodes    = BuildNodes(loadout)
    plan.assigned = {}
    plan.used     = {}
    plan.missing  = {}

    -- exact items first, so none of them is used up as a substitute
    for index, node in ipairs(plan.nodes) do
        local record = FindExact(plan, node)
        if record ~= nil then
            Assign(plan, node, record)
        end
    end

    for index, node in ipairs(plan.nodes) do
        local has_parent = node.parent == nil or plan.assigned[node.parent] ~= nil

        if not has_parent then
            -- contents of a missing bag have nowhere to go
            local record = plan.assigned[node]
            if record ~= nil then
                plan.used[record.item:getID()] = nil
                plan.assigned[node]            = nil
            end
        elseif plan.assigned[node] == nil then
            local record = FindInPlace(plan, node)
            if record == nil then
                record = FindBest(plan, node)
            end

            if record ~= nil then
                Assign(plan, node, record)
            end
        end

        if plan.assigned[node] == nil then
            table.insert(plan.missing, node)
        end
    end

    return plan

end
