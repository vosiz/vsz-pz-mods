if isClient() then
    return
end

require "VSZDebugTools/Shared"

local Server = {}
VSZDebugTools.Server = Server

local Shared = VSZDebugTools.Shared

local MIN_DISTANCE = 10
local MAX_DISTANCE = 15
local SPOT_TRIES   = 30
local AMMO_BOXES   = 2
local MAGAZINES    = 2
local BARE_HANDS   = "Base.BareHands"

-- food that needs no opener, a gas mask with spare filters
local KIT_ITEMS = {
    { full_type = "Base.BeefJerky",     count = 3 },
    { full_type = "Base.GranolaBar",    count = 3 },
    { full_type = "Base.Hat_GasMask",   count = 1 },
    { full_type = "Base.GasmaskFilter", count = 3 },
}

local KIT_WATER_BOTTLE = "Base.WaterBottle"
local KIT_WATER_COUNT  = 3

-- Filled on first use, scripts are loaded by then
local firearms   = nil
local melee      = nil
local ammo_boxes = nil

function Server.IsWeapon(script)

    if script:getModuleName() ~= "Base" or script:getDisplayCategory() ~= "Weapon" then
        return false
    end

    if script:getObsolete() or script:isHidden() then
        return false
    end

    return script:getFullName() ~= BARE_HANDS

end

function Server.CollectWeapons()

    firearms   = {}
    melee      = {}
    ammo_boxes = {}

    local seen_boxes = {}
    local scripts    = getAllItems()

    for i = 0, scripts:size() - 1 do
        local script = scripts:get(i)
        if Server.IsWeapon(script) then
            local full_type = script:getFullName()
            if script:isRanged() then
                -- the script keeps these private, a weapon instance has them
                local weapon = instanceItem(full_type)
                table.insert(firearms, { full_type = full_type, magazine = weapon:getMagazineType() })

                local box = weapon:getAmmoBox()
                if box ~= nil and not seen_boxes[box] then
                    seen_boxes[box] = true
                    table.insert(ammo_boxes, box)
                end
            else
                table.insert(melee, full_type)
            end
        end
    end

    print(string.format("[VSZDebugTools] found %d firearms, %d melee weapons, %d ammo boxes", #firearms, #melee, #ammo_boxes))

end

function Server.EnsureWeapons()

    if firearms == nil then
        Server.CollectWeapons()
    end

end

function Server.Drop(square, full_type, count)

    for i = 1, count do
        square:AddWorldInventoryItem(full_type, ZombRandFloat(0.1, 0.9), ZombRandFloat(0.1, 0.9), 0.0)
    end

end

function Server.FindSpot(player)

    local z = player:getZ()

    for i = 1, SPOT_TRIES do
        local angle    = ZombRandFloat(0, 2 * math.pi)
        local distance = ZombRandFloat(MIN_DISTANCE, MAX_DISTANCE)
        local x        = math.floor(player:getX() + math.cos(angle) * distance)
        local y        = math.floor(player:getY() + math.sin(angle) * distance)
        local square   = getCell():getGridSquare(x, y, z)

        if square ~= nil and square:isOutside() and square:isFree(false) then
            return x, y, z
        end
    end

    return nil

end

-- B42 MP: a reused zombie can keep an old owner
function Server.ClearStaleOwner(zombie)

    if zombie:getOwner() == nil then
        return false
    end

    zombie:setOwner(nil)
    zombie:setOwnerPlayer(nil)
    return true

end

function Server.SpawnZombies(player, args)

    if not Shared.IsZombieCount(args.count) then
        return
    end

    local spawned = 0
    local stale   = 0

    for i = 1, args.count do
        local x, y, z = Server.FindSpot(player)
        if x ~= nil then
            local zombies = addZombiesInOutfit(x, y, z, 1, nil, 50)
            for j = 0, zombies:size() - 1 do
                if Server.ClearStaleOwner(zombies:get(j)) then
                    stale = stale + 1
                end
            end
            spawned = spawned + zombies:size()
        end
    end

    print(string.format("[VSZDebugTools] %s spawned %d of %d zombies at %d,%d (%d had a stale owner)", player:getUsername(), spawned, args.count, math.floor(player:getX()), math.floor(player:getY()), stale))

end

function Server.DropAmmo(player, args)

    local square = player:getCurrentSquare()
    if square == nil then
        return
    end

    Server.EnsureWeapons()

    for index, box in ipairs(ammo_boxes) do
        Server.Drop(square, box, AMMO_BOXES)
    end

    print(string.format("[VSZDebugTools] %s dropped ammo boxes", player:getUsername()))

end

function Server.DropWeapons(player, args)

    local square = player:getCurrentSquare()
    if square == nil then
        return
    end

    Server.EnsureWeapons()

    local with_firearms = args.kind == Shared.WEAPONS_COMBO or args.kind == Shared.WEAPONS_FIREARMS
    local with_melee    = args.kind == Shared.WEAPONS_COMBO or args.kind == Shared.WEAPONS_MELEE

    if with_firearms then
        for index, firearm in ipairs(firearms) do
            Server.Drop(square, firearm.full_type, 1)
            if firearm.magazine ~= nil then
                Server.Drop(square, firearm.magazine, MAGAZINES)
            end
        end
    end

    if with_melee then
        for index, full_type in ipairs(melee) do
            Server.Drop(square, full_type, 1)
        end
    end

    print(string.format("[VSZDebugTools] %s dropped weapons (%s)", player:getUsername(), tostring(args.kind)))

end

-- New bottles hold water or soda at random
function Server.DropWater(square, count)

    for i = 1, count do
        local bottle    = instanceItem(KIT_WATER_BOTTLE)
        local container = bottle:getFluidContainer()
        container:Empty()
        container:addFluid(FluidType.Water, container:getCapacity())
        square:AddWorldInventoryItem(bottle, ZombRandFloat(0.1, 0.9), ZombRandFloat(0.1, 0.9), 0.0)
    end

end

function Server.DropKit(player, args)

    local square = player:getCurrentSquare()
    if square == nil then
        return
    end

    for index, item in ipairs(KIT_ITEMS) do
        Server.Drop(square, item.full_type, item.count)
    end

    Server.DropWater(square, KIT_WATER_COUNT)

    print(string.format("[VSZDebugTools] %s dropped a kit", player:getUsername()))

end

function Server.ClearDay(player, args)

    getGameTime():setTimeOfDay(10.0)
    getClimateManager():transmitServerStopWeather()
    Shared.ClearFog()

    -- fog is computed on every client too
    sendServerCommand(Shared.MODULE, Shared.COMMAND_CLEAR_FOG, {})

    print(string.format("[VSZDebugTools] %s set a clear day", player:getUsername()))

end

local COMMAND_HANDLERS = {
    [Shared.COMMAND_ZOMBIES]   = Server.SpawnZombies,
    [Shared.COMMAND_AMMO]      = Server.DropAmmo,
    [Shared.COMMAND_WEAPONS]   = Server.DropWeapons,
    [Shared.COMMAND_KIT]       = Server.DropKit,
    [Shared.COMMAND_CLEAR_DAY] = Server.ClearDay,
}

function Server.OnClientCommand(module, command, player, args)

    if module ~= Shared.MODULE then
        return
    end

    local handler = COMMAND_HANDLERS[command]
    if handler == nil then
        return
    end

    if not Shared.IsAllowed() then
        print(string.format("[VSZDebugTools] %s denied for %s, disabled in multiplayer", command, player:getUsername()))
        return
    end

    handler(player, args)

end

Events.OnClientCommand.Add(Server.OnClientCommand)
