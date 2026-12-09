GearLoadouts = GearLoadouts or {}

local Storage = {}
GearLoadouts.Storage = Storage

local MOD_DATA_KEY = "GearLoadouts"

function Storage.Data(player)

    local mod_data = player:getModData()
    local data     = mod_data[MOD_DATA_KEY]

    if data == nil then
        data = {}
        data.version      = 1
        data.next_created = 1
        data.current      = nil
        data.loadouts     = {}

        mod_data[MOD_DATA_KEY] = data
    end

    return data

end

function Storage.Find(player, name)

    return Storage.Data(player).loadouts[name]

end

local function CompareCreated(loadout, other)

    return loadout.created < other.created

end

-- Creation order, a resave keeps the place
function Storage.List(player)

    local list = {}

    for name, loadout in pairs(Storage.Data(player).loadouts) do
        table.insert(list, loadout)
    end

    table.sort(list, CompareCreated)
    return list

end

function Storage.Add(player, loadout)

    local data = Storage.Data(player)

    loadout.created   = data.next_created
    data.next_created = data.next_created + 1

    data.loadouts[loadout.name] = loadout
    data.current                = loadout.name

end

function Storage.Replace(player, loadout)

    local data     = Storage.Data(player)
    local previous = data.loadouts[loadout.name]

    if previous == nil then
        Storage.Add(player, loadout)
        return
    end

    loadout.created = previous.created

    data.loadouts[loadout.name] = loadout
    data.current                = loadout.name

end

function Storage.GetCurrent(player)

    local data = Storage.Data(player)
    if data.current == nil then
        return nil
    end

    return data.loadouts[data.current]

end

function Storage.SetCurrent(player, name)

    Storage.Data(player).current = name

end
