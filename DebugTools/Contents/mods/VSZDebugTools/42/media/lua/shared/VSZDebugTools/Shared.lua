VSZDebugTools = VSZDebugTools or {}

local Shared = {}
VSZDebugTools.Shared = Shared

Shared.MODULE = "VSZDebugTools"

Shared.COMMAND_ZOMBIES   = "Zombies"
Shared.COMMAND_AMMO      = "Ammo"
Shared.COMMAND_WEAPONS   = "Weapons"
Shared.COMMAND_CLEAR_DAY = "ClearDay"
Shared.COMMAND_KIT       = "Kit"
Shared.COMMAND_CLEAR_FOG = "ClearFog"

Shared.ZOMBIE_COUNTS = { 1, 2, 5, 10, 20, 100 }

Shared.WEAPONS_COMBO    = "Combo"
Shared.WEAPONS_FIREARMS = "Firearms"
Shared.WEAPONS_MELEE    = "Melee"

local CLIMATE_FOG = 5

function Shared.IsAllowed()

    if not isClient() and not isServer() then
        return true
    end

    return SandboxVars.VSZDebugTools.EnableInMultiplayer == true

end

function Shared.IsZombieCount(count)

    for index, allowed in ipairs(Shared.ZOMBIE_COUNTS) do
        if allowed == count then
            return true
        end
    end

    return false

end

-- Held until the game restarts
function Shared.ClearFog()

    local fog = getClimateManager():getClimateFloat(CLIMATE_FOG)
    fog:setEnableModded(true)
    fog:setModdedValue(0)
    fog:setModdedInterpolate(1)

end
