require "Fishing/fishing_properties"

XmasDinnerCZ = XmasDinnerCZ or {}

local CarpFishing = {}
XmasDinnerCZ.CarpFishing = CarpFishing

function CarpFishing.Register()

    local carp = Fishing.FishConfig:new("XmasDinnerCZ.Carp")

    carp:setLocation(true, true)    -- river, lake
    carp:setMaxLength(80)           -- cm
    carp:setTrophyLength(110)
    carp:setMaxWeight(12)           -- kg
    carp:setTrophyWeight(30)
    carp:setWeightFactor(5)
    carp:initFishSizeData()

    carp:addLures(Fishing.lure.Insect, 0.3)
    carp:addLures(Fishing.lure.Minnows, 0.0)
    carp:addLures(Fishing.lure.Leeches, 0.3)
    carp:addLures(Fishing.lure.Worms, 0.7)
    carp:addLures(Fishing.lure.Flesh, 0.1)
    carp:addLures(Fishing.lure.Plant, 0.8)
    carp.lure["Base.CannedCornOpen"] = 0.9
    carp.lure["Base.JigLure"]        = 0.1
    carp.lure["Base.MinnowLure"]     = 0.0

    table.insert(Fishing.fishes, carp)

end

CarpFishing.Register()
