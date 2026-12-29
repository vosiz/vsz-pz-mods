XmasDinnerCZ = XmasDinnerCZ or {}

-- Fat soaked up in a pan, the oven adds none
local FRYING_FAT = {
    ["XmasDinnerCZ.ChickenSchnitzel"] = { Lipids = 12.0, Calories = 108.0 },
    ["XmasDinnerCZ.PorkSchnitzel"]    = { Lipids = 13.0, Calories = 117.0 },
    ["XmasDinnerCZ.FishSchnitzel"]    = { Lipids = 9.0,  Calories = 81.0  },
}

local Schnitzel = {}
XmasDinnerCZ.Schnitzel = Schnitzel

function Schnitzel.OnTakeOutOfPan(craft_recipe_data, character)

    local created_items = craft_recipe_data:getAllCreatedItems()

    for i = 0, created_items:size() - 1 do

        local item       = created_items:get(i)
        local frying_fat = FRYING_FAT[item:getFullType()]

        if frying_fat ~= nil then
            item:setLipids(item:getLipids() + frying_fat.Lipids)
            item:setCalories(item:getCalories() + frying_fat.Calories)
        end

    end

end
