if isClient() then
    return
end

require "VSZDebugTools/Shared"
require "XmasDinnerCZDebug/Shared"

local Server = {}
XmasDinnerCZDebug.Server = Server

local Shared      = XmasDinnerCZDebug.Shared
local DebugShared = VSZDebugTools.Shared

-- PF_Recipes, same flag as vanilla ISResearchRecipe
local SYNC_RECIPES = 0x00000001

function Server.DropEntry(square, entry)

    for i = 1, entry.count do
        local item = instanceItem(entry.full_type)
        if item == nil then
            print(string.format("[XmasDinnerCZDebug] unknown item %s", entry.full_type))
            return
        end
        if entry.cooked then
            item:setCooked(true)
        end
        square:AddWorldInventoryItem(item, ZombRandFloat(0.1, 0.9), ZombRandFloat(0.1, 0.9), 0.0)
    end

end

function Server.Drop(player, args)

    local entries = Shared.Entries(args.set)
    if entries == nil then
        return
    end

    local square = player:getCurrentSquare()
    if square == nil then
        return
    end

    if args.index ~= nil then
        local entry = entries[args.index]
        if entry == nil then
            return
        end
        entries = { entry }
    end

    for index, entry in ipairs(entries) do
        Server.DropEntry(square, entry)
    end

    print(string.format("[XmasDinnerCZDebug] %s dropped %s (%s)", player:getUsername(), tostring(args.set), tostring(args.index or "all")))

end

function Server.Learn(player, args)

    -- read off an instance, like vanilla ISReadABook
    local magazine = instanceItem(Shared.MAGAZINE)
    local recipes  = magazine:getLearnedRecipes()

    for i = 0, recipes:size() - 1 do
        player:learnRecipe(recipes:get(i))
    end

    sendSyncPlayerFields(player, SYNC_RECIPES)

    print(string.format("[XmasDinnerCZDebug] %s learned %d recipes", player:getUsername(), recipes:size()))

end

local COMMAND_HANDLERS = {
    [Shared.COMMAND_DROP]  = Server.Drop,
    [Shared.COMMAND_LEARN] = Server.Learn,
}

function Server.OnClientCommand(module, command, player, args)

    if module ~= Shared.MODULE then
        return
    end

    local handler = COMMAND_HANDLERS[command]
    if handler == nil then
        return
    end

    if not DebugShared.IsAllowed() then
        print(string.format("[XmasDinnerCZDebug] %s denied for %s, disabled in multiplayer", command, player:getUsername()))
        return
    end

    handler(player, args)

end

Events.OnClientCommand.Add(Server.OnClientCommand)
