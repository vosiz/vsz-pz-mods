require "ISUI/ISInventoryPane"
require "ISUI/ISInventoryPaneContextMenu"

VSZQoLEssentials = VSZQoLEssentials or {}

local RipAll = {}
VSZQoLEssentials.RipAll = RipAll

local FABRICS = {
    { tag = ItemTag.RIP_CLOTHING_COTTON,  recipe = "RipClothing",      text = "ContextMenu_VSZQoLEssentials_RipAllType" },
    { tag = ItemTag.RIP_CLOTHING_DENIM,   recipe = "RipDenimClothing", text = "ContextMenu_VSZQoLEssentials_CutAllType" },
    { tag = ItemTag.RIP_CLOTHING_LEATHER, recipe = "RipDenimClothing", text = "ContextMenu_VSZQoLEssentials_CutAllType" },
}

function RipAll.FabricOf(item)

    for index, fabric in ipairs(FABRICS) do
        if item:hasTag(fabric.tag) then
            return fabric
        end
    end

    return nil

end

function RipAll.CanUse(item, player)

    if item:isFavorite() or player:isEquipped(item) then
        return false
    end

    return RipAll.FabricOf(item) ~= nil

end

-- Inventory, carried bags and the loot window
function RipAll.CollectCandidates(player, containers)

    local list = {}

    for c = 0, containers:size() - 1 do
        local items = containers:get(c):getItems()
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if RipAll.CanUse(item, player) then
                table.insert(list, item)
            end
        end
    end

    return list

end

function RipAll.FindRecipe(item, player, containers, name)

    local recipes = CraftRecipeManager.getUniqueRecipeItems(item, player, containers)
    if recipes == nil then
        return nil
    end

    for i = 0, recipes:size() - 1 do
        local recipe = recipes:get(i)
        if recipe:getName() == name then
            return recipe
        end
    end

    return nil

end

function RipAll.CanRip(item, recipe, player, containers)

    local logic = HandcraftLogic.new(player, nil, nil)
    logic:setContainers(containers)
    logic:setRecipeFromContextClick(recipe, item)

    return logic:canPerformCurrentRecipe()

end

-- One batch per fabric, the first item stands for the rest
function RipAll.BuildBatches(items, player, containers)

    local batches = {}
    local by_fabric = {}

    for index, item in ipairs(items) do
        local fabric = RipAll.FabricOf(item)
        local batch  = by_fabric[fabric]
        if batch == nil then
            batch = { fabric = fabric, recipe = nil, possible = false, items = {} }
            by_fabric[fabric] = batch
            table.insert(batches, batch)
        end
        table.insert(batch.items, item)
    end

    for index, batch in ipairs(batches) do
        batch.recipe = RipAll.FindRecipe(batch.items[1], player, containers, batch.fabric.recipe)
        if batch.recipe ~= nil then
            batch.possible = RipAll.CanRip(batch.items[1], batch.recipe, player, containers)
        end
    end

    return batches

end

function RipAll.CountPossible(batches)

    local count = 0

    for index, batch in ipairs(batches) do
        if batch.possible then
            count = count + #batch.items
        end
    end

    return count

end

function RipAll.OnRip(batches, player_num)

    for index, batch in ipairs(batches) do
        if batch.possible then
            for item_index, item in ipairs(batch.items) do
                ISInventoryPaneContextMenu.OnNewCraft(item, batch.recipe, player_num, false)
            end
        end
    end

end

-- Several item types share one name, e.g. four kinds of Pants
function RipAll.TypeName(item)

    return item:getScriptItem():getDisplayName()

end

function RipAll.SameType(items, name)

    local list = {}

    for index, item in ipairs(items) do
        if RipAll.TypeName(item) == name then
            table.insert(list, item)
        end
    end

    return list

end

function RipAll.AddSameTypeOption(context, clicked, same_type, player, containers, player_num)

    local fabric  = RipAll.FabricOf(clicked)
    local batches = RipAll.BuildBatches(same_type, player, containers)
    local text    = getText(fabric.text, RipAll.TypeName(clicked))

    local option = context:addOption(text, batches, RipAll.OnRip, player_num)
    if RipAll.CountPossible(batches) == 0 then
        option.notAvailable = true
    end

end

function RipAll.AddEverythingOption(context, candidates, player, containers, player_num)

    local batches = RipAll.BuildBatches(candidates, player, containers)
    local count   = RipAll.CountPossible(batches)

    local shown = count
    if count == 0 then
        shown = #candidates
    end

    local option = context:addOption(getText("ContextMenu_VSZQoLEssentials_RipAllCount", shown), batches, RipAll.OnRip, player_num)
    if count == 0 then
        option.notAvailable = true
    end

end

function RipAll.OnFillInventoryObjectContextMenu(player_num, context, items)

    local actual  = ISInventoryPane.getActualItems(items)
    local clicked = actual[1]
    local player  = getSpecificPlayer(player_num)
    if clicked == nil or not RipAll.CanUse(clicked, player) then
        return
    end

    local containers = ISInventoryPaneContextMenu.getContainers(player)
    local candidates = RipAll.CollectCandidates(player, containers)
    local same_type  = RipAll.SameType(candidates, RipAll.TypeName(clicked))
    if #same_type == 0 then
        return
    end

    RipAll.AddSameTypeOption(context, clicked, same_type, player, containers, player_num)

    -- the same list twice would be two equal options
    if #candidates > #same_type then
        RipAll.AddEverythingOption(context, candidates, player, containers, player_num)
    end

end

Events.OnFillInventoryObjectContextMenu.Add(RipAll.OnFillInventoryObjectContextMenu)
