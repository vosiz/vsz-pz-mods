require "VSZUtilsLib/Logger"
require "VSZUtilsLib/LootDistribution"

XmasDinnerCZ = XmasDinnerCZ or {}

local LootDistribution = VSZUtilsLib.LootDistribution
local log              = VSZUtilsLib.Logger.New("XmasDinnerCZ")

local MAGAZINE = "XmasDinnerCZ.ChristmasRecipesMag"

-- Rarer than vanilla cooking magazines (2, 2, 0.1)
local MAGAZINE_LOOT = {
    { List = "BookstoreCooking", Weight = 1    },
    { List = "BookstoreMisc",    Weight = 1    },
    { List = "KitchenBook",      Weight = 0.02 },
}

local Loot = {}
XmasDinnerCZ.Loot = Loot

function Loot.OnPreDistributionMerge()

    for index, loot in ipairs(MAGAZINE_LOOT) do

        local added = LootDistribution.AddToProcedural(loot.List, MAGAZINE, loot.Weight)

        if not added then
            log:Info(string.format("loot list not found: %s", loot.List))
        end

    end

end

Events.OnPreDistributionMerge.Add(Loot.OnPreDistributionMerge)
