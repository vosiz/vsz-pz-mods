require "GearLoadouts/Items"
require "GearLoadouts/Planner"
require "GearLoadouts/Storage"
require "VSZUtilsLib/DetachAction"

local Applier = {}
GearLoadouts.Applier = Applier

local Items   = GearLoadouts.Items
local Planner = GearLoadouts.Planner
local Storage = GearLoadouts.Storage

local ACTION_TIME = 50

function Applier.Apply(player, loadout, target)

    local job = {}
    job.loadout = loadout
    job.target  = target
    job.floor   = ISInventoryPage.GetFloorContainer(player:getPlayerNum())
    job.plan    = nil
    job.no_room = {}
    job.no_slot = {}

    Storage.SetCurrent(player, loadout.name)
    ISTimedActionQueue.add(ISQueueActionsAction:new(player, Applier.RunRemoval, job))

end

local function IsKept(plan, item)

    local node = plan.used[item:getID()]
    if node == nil then
        return false
    end

    return Planner.IsInPlace(plan, node)

end

-- Queued items are not in the container yet
local function Move(player, pending, item, destination)

    if destination:getType() ~= "floor" then
        local weight = item:getUnequippedWeight()
        local queued = pending[destination] or 0

        if not destination:isItemAllowed(item) or not destination:hasRoomFor(player, queued + weight) then
            return false
        end

        pending[destination] = queued + weight
    end

    local action = ISInventoryTransferUtil.newInventoryTransferAction(player, item, item:getContainer(), destination)
    ISTimedActionQueue.add(action)

    return true

end

-- Leaves right away, so it never piles up in the inventory
local function MoveOut(player, plan, job, pending, item)

    if plan.used[item:getID()] ~= nil then
        return
    end

    if not Move(player, pending, item, job.target) then
        Move(player, pending, item, job.floor)
    end

end

local function TakeOff(player, plan, job, pending, bags)

    local worn = player:getWornItems()

    for index = 0, worn:size() - 1 do
        local item = worn:get(index):getItem()

        if item ~= nil and not player:isHandItem(item) and not Items.IsKey(item) then
            if item:IsInventoryContainer() == bags and not IsKept(plan, item) then
                ISTimedActionQueue.add(ISUnequipAction:new(player, item, ACTION_TIME))
                MoveOut(player, plan, job, pending, item)
            end
        end
    end

end

-- Such an item leaves together with its bag
local function IsInsideSurplus(plan, record)

    local container = record.item:getContainer()
    if container == nil or container:getContainingItem() == nil then
        return false
    end

    return plan.used[container:getContainingItem():getID()] == nil

end

-- Carried or inside a bag, not worn, held or attached
local function IsLoose(record)

    return record.place == "carried" or string.sub(record.place, 1, 3) == "in:"

end

local function MoveLoose(player, plan, job, pending)

    for id, record in pairs(plan.pool.by_id) do
        if record.on_player and IsLoose(record) and not IsInsideSurplus(plan, record) then
            MoveOut(player, plan, job, pending, record.item)
        end
    end

end

local function IsInHotbar(hotbar, item)

    return hotbar ~= nil and hotbar:isItemAttached(item)

end

local function IsAttachedInLoadout(plan, item)

    local node = plan.used[item:getID()]
    if node == nil then
        return false
    end

    return node.place == Items.AttachedKey(item:getAttachedSlotType())

end

-- An item taken from a tool slot goes back there on unequip
local function EmptyHand(player, plan, job, pending, hotbar, item)

    local from_hotbar = IsInHotbar(hotbar, item)

    ISTimedActionQueue.add(ISUnequipAction:new(player, item, ACTION_TIME))

    if from_hotbar and not IsAttachedInLoadout(plan, item) then
        ISTimedActionQueue.add(VSZUtilsLib.DetachAction:new(player, item))
    end

    MoveOut(player, plan, job, pending, item)

end

function Applier.RunRemoval(player, job)

    local plan      = Planner.Plan(player, job.loadout)
    local inventory = player:getInventory()
    local hotbar    = getPlayerHotbar(player:getPlayerNum())
    local pending   = {}

    -- loose surplus first, it only makes the character lighter
    MoveLoose(player, plan, job, pending)

    -- tool slots first, then hands, bags and clothes last
    for index, item in ipairs(Items.List(inventory)) do
        if not player:isHandItem(item) and IsInHotbar(hotbar, item) and not IsKept(plan, item) then
            ISTimedActionQueue.add(VSZUtilsLib.DetachAction:new(player, item))
            MoveOut(player, plan, job, pending, item)
        end
    end

    local primary   = player:getPrimaryHandItem()
    local secondary = player:getSecondaryHandItem()

    if primary ~= nil and not Items.IsKey(primary) and not IsKept(plan, primary) then
        EmptyHand(player, plan, job, pending, hotbar, primary)
    end

    if secondary ~= nil and secondary ~= primary and not Items.IsKey(secondary) and not IsKept(plan, secondary) then
        EmptyHand(player, plan, job, pending, hotbar, secondary)
    end

    TakeOff(player, plan, job, pending, true)
    TakeOff(player, plan, job, pending, false)

    ISTimedActionQueue.add(ISQueueActionsAction:new(player, Applier.RunDress, job))

end

local function IsSlotPlace(node)

    return node.place ~= "carried" and node.place ~= "in"

end

local function Wear(player, plan, job, bags)

    local inventory = player:getInventory()

    for index, node in ipairs(plan.nodes) do
        local record = plan.assigned[node]

        if record ~= nil and node.place == "worn" and record.place ~= "worn" then
            if record.item:IsInventoryContainer() == bags then
                local can_wear = record.item:getContainer() == inventory

                -- worn before the next one comes, no pending weight
                if not can_wear then
                    can_wear = Move(player, {}, record.item, inventory)
                end

                if can_wear then
                    ISTimedActionQueue.add(ISWearClothing:new(player, record.item))
                else
                    table.insert(job.no_room, record.item:getDisplayName())
                    plan.assigned[node] = nil
                end
            end
        end
    end

end

-- Planned again, dropped surplus may be taken back
function Applier.RunDress(player, job)

    local plan      = Planner.Plan(player, job.loadout)
    local inventory = player:getInventory()
    local pending   = {}

    job.plan = plan

    -- clothes first, belts and some clothes add tool slots
    Wear(player, plan, job, false)
    Wear(player, plan, job, true)

    for index, node in ipairs(plan.nodes) do
        local record = plan.assigned[node]

        if record ~= nil and IsSlotPlace(node) and node.place ~= "worn" and record.item:getContainer() ~= inventory then
            if not Move(player, pending, record.item, inventory) then
                table.insert(job.no_room, record.item:getDisplayName())
                plan.assigned[node] = nil
            end
        end
    end

    ISTimedActionQueue.add(ISQueueActionsAction:new(player, Applier.RunFinish, job))

end

local function DestinationOf(plan, node, inventory)

    if node.place == "carried" then
        return inventory
    end

    local parent = plan.assigned[node.parent]
    if parent == nil then
        return nil
    end

    return parent.item:getInventory()

end

local function FillContents(player, plan, job)

    local inventory = player:getInventory()
    local pending   = {}

    -- parents first, a bag that did not fit takes its contents
    for index, node in ipairs(plan.nodes) do
        local record = plan.assigned[node]

        if record ~= nil and not IsSlotPlace(node) then
            local destination = DestinationOf(plan, node, inventory)

            if destination == nil then
                plan.assigned[node] = nil
            elseif record.place ~= Planner.PlaceKey(plan, node) then
                if not Move(player, pending, record.item, destination) then
                    table.insert(job.no_room, record.item:getDisplayName())
                    plan.assigned[node] = nil
                end
            end
        end
    end

end

local function FindNode(plan, place)

    for index, node in ipairs(plan.nodes) do
        if node.place == place then
            return node
        end
    end

    return nil

end

local function Equip(player, plan, place, primary, two_handed)

    local node = FindNode(plan, place)
    if node == nil or plan.assigned[node] == nil then
        return
    end

    local item = plan.assigned[node].item

    local current = player:getSecondaryHandItem()
    if primary then
        current = player:getPrimaryHandItem()
    end

    if current == nil or current:getID() ~= item:getID() then
        ISTimedActionQueue.add(ISEquipWeaponAction:new(player, item, ACTION_TIME, primary, two_handed))
    end

end

local function Attach(hotbar, item, slot_type, job)

    if item:getAttachedSlot() > -1 and item:getAttachedSlotType() == slot_type then
        return
    end

    local slot_index = hotbar:getThisSlotIndex(slot_type)
    if slot_index == nil then
        table.insert(job.no_slot, item:getDisplayName())
        return
    end

    local slot_def = hotbar.availableSlot[slot_index].def
    local slot     = slot_def.attachments[item:getAttachmentType()]

    if slot == nil then
        table.insert(job.no_slot, item:getDisplayName())
        return
    end

    hotbar:attachItem(item, slot, slot_index, slot_def, true)

end

local function AttachAll(player, plan, job)

    local hotbar = getPlayerHotbar(player:getPlayerNum())
    if hotbar == nil then
        return
    end

    -- the hotbar rebuilds its slots on its own update only
    hotbar:refresh()

    for index, node in ipairs(plan.nodes) do
        local record = plan.assigned[node]

        if record ~= nil and node.entry.slot ~= nil and node.parent == nil then
            Attach(hotbar, record.item, node.entry.slot, job)
        end
    end

end

-- In MP a moved item arrives as a new object, same id
local function RefreshItems(player, plan)

    local pool = Planner.BuildPool(player)

    for node, record in pairs(plan.assigned) do
        local live = pool.by_id[record.item:getID()]
        if live ~= nil then
            record.item  = live.item
            record.place = live.place
        end
    end

end

function Applier.RunFinish(player, job)

    local plan = job.plan

    RefreshItems(player, plan)

    FillContents(player, plan, job)

    Equip(player, plan, "primary", true, job.loadout.two_handed)
    Equip(player, plan, "secondary", false, false)

    AttachAll(player, plan, job)

    ISTimedActionQueue.add(ISQueueActionsAction:new(player, Applier.RunReport, job))

end

-- "Bandage x2, Pencil"
local function Summarize(names)

    local counts = {}
    local order  = {}

    for index, name in ipairs(names) do
        if counts[name] == nil then
            counts[name] = 0
            table.insert(order, name)
        end

        counts[name] = counts[name] + 1
    end

    local parts = {}

    for index, name in ipairs(order) do
        if counts[name] > 1 then
            table.insert(parts, string.format("%s x%d", name, counts[name]))
        else
            table.insert(parts, name)
        end
    end

    return table.concat(parts, ", ")

end

local function ShowList(player, text_key, names)

    if #names == 0 then
        return
    end

    HaloTextHelper.addBadText(player, getText(text_key, Summarize(names)))

end

function Applier.RunReport(player, job)

    local missing = {}

    for index, node in ipairs(job.plan.missing) do
        table.insert(missing, getItemNameFromFullType(node.entry.type))
    end

    if #missing == 0 and #job.no_room == 0 and #job.no_slot == 0 then
        HaloTextHelper.addGoodText(player, getText("IGUI_GearLoadouts_Ready", job.loadout.name))
        return
    end

    ShowList(player, "IGUI_GearLoadouts_Missing", missing)
    ShowList(player, "IGUI_GearLoadouts_NoRoom", job.no_room)
    ShowList(player, "IGUI_GearLoadouts_NoSlot", job.no_slot)

end
