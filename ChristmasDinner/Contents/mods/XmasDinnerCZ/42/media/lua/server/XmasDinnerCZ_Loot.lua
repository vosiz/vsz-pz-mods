require "Items/ProceduralDistributions"
require "XmasDinnerCZ/Utils"

XmasDinnerCZ = XmasDinnerCZ or {}

local Utils = XmasDinnerCZ.Utils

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

        local distribution = ProceduralDistributions.list[loot.List]

        if distribution ~= nil then
            table.insert(distribution.items, MAGAZINE)
            table.insert(distribution.items, loot.Weight)
        else
            Utils.Log(string.format("loot list not found: %s", loot.List))
        end

    end

end

Events.OnPreDistributionMerge.Add(Loot.OnPreDistributionMerge)
