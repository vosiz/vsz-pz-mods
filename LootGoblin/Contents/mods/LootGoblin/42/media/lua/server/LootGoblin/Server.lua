require "LootGoblin/Shared"
require "VSZUtilsLib/ContainerRef"
require "VSZUtilsLib/Logger"

if isClient() then
    return
end

local Server = {}
LootGoblin.Server = Server

local ContainerRef = VSZUtilsLib.ContainerRef

local DATA_TAG   = "LootGoblin"
local MAX_MISSES = 3

local log = VSZUtilsLib.Logger.New("LootGoblin")

Server.records = nil

function Server.OnInitGlobalModData(is_new_game)

    local data = ModData.getOrCreate(DATA_TAG)
    if data.records == nil then
        data.records = {}
    end

    Server.records = data.records

end

local function CountItems(container)

    local counts = {}
    local items  = container:getItems()

    for i = 0, items:size() - 1 do
        local key = LootGoblin.ItemKey(items:get(i))
        if counts[key] == nil then
            counts[key] = 0
        end
        counts[key] = counts[key] + 1
    end

    return counts

end

local function SameCounts(a, b)

    for key, count in pairs(a) do
        if b[key] ~= count then
            return false
        end
    end

    for key, count in pairs(b) do
        if a[key] ~= count then
            return false
        end
    end

    return true

end

-- Returns true when the stored counts changed
local function Recount(record)

    local container, square_loaded = ContainerRef.Find(record.ref)

    if container == nil then
        if square_loaded then
            record.misses = record.misses + 1
        end
        return false
    end

    record.misses = 0

    local counts = CountItems(container)
    if SameCounts(counts, record.items) then
        return false
    end

    record.items = counts
    return true

end

local function SameFaction(name_a, name_b)

    local faction_a = Faction.getPlayerFaction(name_a)
    local faction_b = Faction.getPlayerFaction(name_b)

    if faction_a == nil or faction_b == nil then
        return false
    end

    return faction_a:getName() == faction_b:getName()

end

-- Kahlua has no next()
local function HasAny(map)

    for key, value in pairs(map) do
        return true
    end

    return false

end

local function IsAbandoned(record)

    return not HasAny(record.owners) and record.shared_by == nil

end

function Server.BroadcastChanged()

    sendServerCommand(LootGoblin.MODULE, "Changed", {})

end

local function ReadRef(args)

    local ref = args.ref
    if type(ref) ~= "table" or type(ref.id) ~= "string" or type(ref.index) ~= "number" then
        return nil
    end

    if type(ref.x) ~= "number" or type(ref.y) ~= "number" or type(ref.z) ~= "number" then
        return nil
    end

    return ref

end

local function GetOrCreate(ref)

    local key    = ContainerRef.Key(ref)
    local record = Server.records[key]

    if record == nil then
        record = {}
        record.ref       = ref
        record.look      = {}
        record.owners    = {}
        record.shared_by = nil
        record.items     = {}
        record.misses    = 0

        Server.records[key] = record
    end

    return record

end

local function ApplyLook(record, args)

    if type(args.look) == "table" and type(args.look.name) == "string" then
        record.look = args.look
    end

end

function Server.Track(owner, args)

    local ref = ReadRef(args)
    if ref == nil then
        return
    end

    local record = GetOrCreate(ref)
    record.owners[owner] = true
    ApplyLook(record, args)
    Recount(record)

end

function Server.Share(owner, args)

    local ref = ReadRef(args)
    if ref == nil then
        return
    end

    local record = GetOrCreate(ref)
    if record.shared_by == nil then
        record.shared_by = owner
    end
    ApplyLook(record, args)
    Recount(record)

end

local function Forget(owner, args, unshare)

    local ref = ReadRef(args)
    if ref == nil then
        return
    end

    local key    = ContainerRef.Key(ref)
    local record = Server.records[key]
    if record == nil then
        return
    end

    if unshare then
        if record.shared_by == owner then
            record.shared_by = nil
        end
    else
        record.owners[owner] = nil
    end

    if IsAbandoned(record) then
        Server.records[key] = nil
    end

end

function Server.Untrack(owner, args)

    Forget(owner, args, false)

end

function Server.Unshare(owner, args)

    Forget(owner, args, true)

end

function Server.Look(owner, args)

    local ref = ReadRef(args)
    if ref == nil then
        return
    end

    local record = Server.records[ContainerRef.Key(ref)]
    if record ~= nil then
        ApplyLook(record, args)
    end

end

function Server.SendView(player, owner)

    local view = {}

    for key, record in pairs(Server.records) do
        local tracked        = record.owners[owner] == true
        local shared_visible = false

        if record.shared_by ~= nil then
            shared_visible = record.shared_by == owner or SameFaction(owner, record.shared_by)
        end

        if tracked or shared_visible then
            local entry = {}
            entry.key       = key
            entry.ref       = record.ref
            entry.look      = record.look
            entry.items     = record.items
            entry.tracked   = tracked
            entry.shared    = shared_visible
            entry.shared_by = record.shared_by

            table.insert(view, entry)
        end
    end

    local args = {}
    args.entries = view

    sendServerCommand(player, LootGoblin.MODULE, "View", args)

end

local COMMAND_HANDLERS = {
    Track   = Server.Track,
    Untrack = Server.Untrack,
    Share   = Server.Share,
    Unshare = Server.Unshare,
    Look    = Server.Look,
}

function Server.OnClientCommand(module, command, player, args)

    if module ~= LootGoblin.MODULE or Server.records == nil then
        return
    end

    local owner = LootGoblin.OwnerName(player)

    if command == "GetView" then
        Server.SendView(player, owner)
        return
    end

    local handler = COMMAND_HANDLERS[command]
    if handler == nil then
        return
    end

    if args == nil then
        args = {}
    end

    local ok, exc = pcall(handler, owner, args)
    if not ok then
        log:Error(string.format("command '%s' failed: %s", command, tostring(exc)))
        return
    end

    Server.BroadcastChanged()

end

-- Returns true when anything changed
function Server.RecountAll()

    local changed = false
    local removed = {}

    for key, record in pairs(Server.records) do
        if Recount(record) then
            changed = true
        end

        -- loaded square without the object: picked up or destroyed
        if record.misses >= MAX_MISSES then
            table.insert(removed, key)
        end
    end

    for index, key in ipairs(removed) do
        Server.records[key] = nil
        changed = true
    end

    return changed

end

function Server.EveryOneMinute()

    if Server.records == nil then
        return
    end

    -- second result is the error on failure, else the changed flag
    local ok, result = pcall(Server.RecountAll)
    if not ok then
        log:Error(string.format("recount failed: %s", tostring(result)))
        return
    end

    if result then
        Server.BroadcastChanged()
    end

end

Events.OnInitGlobalModData.Add(Server.OnInitGlobalModData)
Events.OnClientCommand.Add(Server.OnClientCommand)
Events.EveryOneMinute.Add(Server.EveryOneMinute)
