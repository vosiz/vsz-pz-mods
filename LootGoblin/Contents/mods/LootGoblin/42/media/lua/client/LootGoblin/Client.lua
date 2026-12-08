require "LootGoblin/Shared"
require "VSZUtilsLib/ContainerRef"
require "VSZUtilsLib/ContainerLook"

local Client = {}
LootGoblin.Client = Client

local ContainerRef  = VSZUtilsLib.ContainerRef
local ContainerLook = VSZUtilsLib.ContainerLook

local NAME_KEYS  = { "SmarterStorage_Name", "renameEverything_name", "RenameContainer_CustomName" }
local ICON_KEYS  = { "SmarterStorage_Icon" }
local COLOR_KEYS = { "SmarterStorage_Color" }

-- One request for a burst of changes
local REQUEST_DELAY_TICKS = 30

Client.entries       = {}
Client.item_marks    = {}
Client.request_ticks = -1

function Client.GetEntry(ref)

    if ref == nil then
        return nil
    end

    return Client.entries[ContainerRef.Key(ref)]

end

function Client.BuildLook(container)

    local look = {}
    look.name  = ContainerLook.GetName(container, NAME_KEYS)
    look.icon  = ContainerLook.GetIconName(container, ICON_KEYS)
    look.color = ContainerLook.GetColor(container, COLOR_KEYS)

    return look

end

-- Item key -> { tracked, shared }
local function BuildItemMarks(entries)

    local marks = {}

    for key, entry in pairs(entries) do
        for item_key, count in pairs(entry.items) do
            if count > 0 then
                local mark = marks[item_key]
                if mark == nil then
                    mark = { tracked = false, shared = false }
                    marks[item_key] = mark
                end

                if entry.tracked then
                    mark.tracked = true
                end
                if entry.shared then
                    mark.shared = true
                end
            end
        end
    end

    return marks

end

-- Unwanted is per type, tapes would all go grey
function Client.MarkUnwanted(marks)

    local player = getSpecificPlayer(0)
    if player == nil then
        return
    end

    for item_key, mark in pairs(marks) do
        if string.find(item_key, "|", 1, true) == nil and not player:isUnwanted(item_key) then
            player:setUnwanted(item_key, true)
        end
    end

end

local function SameColor(a, b)

    if a == nil or b == nil then
        return a == nil and b == nil
    end

    return a.r == b.r and a.g == b.g and a.b == b.b and a.a == b.a

end

local function SameLook(a, b)

    return a.name == b.name and a.icon == b.icon and SameColor(a.color, b.color)

end

function Client.SendCommand(command, ref, look)

    local args = {}
    args.ref  = ref
    args.look = look

    sendClientCommand(getSpecificPlayer(0), LootGoblin.MODULE, command, args)

end

function Client.RequestView()

    if Client.request_ticks < 0 then
        Client.request_ticks = REQUEST_DELAY_TICKS
    end

end

function Client.OnTick()

    if Client.request_ticks < 0 then
        return
    end

    Client.request_ticks = Client.request_ticks - 1
    if Client.request_ticks > 0 then
        return
    end

    Client.request_ticks = -1
    sendClientCommand(getSpecificPlayer(0), LootGoblin.MODULE, "GetView", {})

end

function Client.OnServerCommand(module, command, args)

    if module ~= LootGoblin.MODULE then
        return
    end

    if command == "Changed" then
        Client.RequestView()
        return
    end

    if command == "View" and args ~= nil and args.entries ~= nil then
        local entries = {}
        for index, entry in ipairs(args.entries) do
            entries[entry.key] = entry
        end

        Client.entries    = entries
        Client.item_marks = BuildItemMarks(entries)
        Client.MarkUnwanted(Client.item_marks)
    end

end

-- Picks up renames done by other mods
function Client.OnRefreshInventoryWindowContainers(page, state)

    if state ~= "buttonsAdded" or page.onCharacter then
        return
    end

    for index, button in ipairs(page.backpacks) do
        local ref   = ContainerRef.FromContainer(button.inventory, false)
        local entry = Client.GetEntry(ref)

        if entry ~= nil then
            local look = Client.BuildLook(button.inventory)
            if not SameLook(look, entry.look) then
                entry.look = look
                Client.SendCommand("Look", ref, look)
            end
        end
    end

end

function Client.OnGameStart()

    Client.RequestView()

end

-- Faction changes send no event
function Client.EveryHours()

    Client.RequestView()

end

Events.OnGameStart.Add(Client.OnGameStart)
Events.OnTick.Add(Client.OnTick)
Events.OnServerCommand.Add(Client.OnServerCommand)
Events.OnRefreshInventoryWindowContainers.Add(Client.OnRefreshInventoryWindowContainers)
Events.EveryHours.Add(Client.EveryHours)
