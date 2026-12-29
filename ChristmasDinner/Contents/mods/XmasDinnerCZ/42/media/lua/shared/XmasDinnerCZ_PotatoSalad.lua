require "XmasDinnerCZ/Utils"

XmasDinnerCZ = XmasDinnerCZ or {}

local Utils = XmasDinnerCZ.Utils

local TEMPLATE = "PotatoSalad"

local RESULTS = {
    "XmasDinnerCZ.PotatoSaladBowl",
    "XmasDinnerCZ.PotatoSaladPot",
}

local EXTRAS = {
    { FullType = "Base.Pickles",            Use = 2,  Cooked = false },
    { FullType = "Base.Carrots",            Use = 4,  Cooked = true  },
    { FullType = "Base.CannedCarrots_Open", Use = 4,  Cooked = false },
    { FullType = "Base.CannedCarrotsOpen",  Use = 4,  Cooked = false },
    { FullType = "Base.Peas",               Use = 5,  Cooked = true  },
    { FullType = "Base.CannedPeasOpen",     Use = 5,  Cooked = false },
    { FullType = "Base.Mustard",            Use = 2,  Cooked = false },
    { FullType = "Base.HamSlice",           Use = 5,  Cooked = false },
    { FullType = "Base.Ham",                Use = 10, Cooked = false },
    { FullType = "Base.EggBoiled",          Use = 10, Cooked = false },
}

local PotatoSalad = {}
XmasDinnerCZ.PotatoSalad = PotatoSalad

-- Recipe lists are built before Lua runs
function PotatoSalad.RegisterExtras()

    local script_manager = getScriptManager()
    local recipes        = PotatoSalad.FindRecipes(script_manager)
    local use_full_type  = PotatoSalad.KeysUseFullType(script_manager)

    for index, extra in ipairs(EXTRAS) do

        local item = script_manager:getItem(extra.FullType)

        if item ~= nil then
            PotatoSalad.AddExtraToItem(item, extra)
            PotatoSalad.AddExtraToRecipes(recipes, item, extra, use_full_type)
        else
            Utils.Log(string.format("potato salad extra not found: %s", extra.FullType))
        end

    end

end

function PotatoSalad.AddExtraToItem(item, extra)

    local evolved_recipe = string.format("%s:%d", TEMPLATE, extra.Use)

    if extra.Cooked then
        evolved_recipe = evolved_recipe .. "|Cooked"
    end

    item:DoParam("EvolvedRecipe = " .. evolved_recipe)

end

function PotatoSalad.AddExtraToRecipes(recipes, item, extra, use_full_type)

    local key = item:getName()

    if use_full_type then
        key = item:getFullName()
    end

    for index, recipe in ipairs(recipes) do

        local item_recipe = ItemRecipe.new(item:getName(), item:getModuleName(), extra.Use)

        recipe:getItemsList():put(key, item_recipe)
        recipe:getPossibleItems():add(item_recipe)

    end

end

function PotatoSalad.FindRecipes(script_manager)

    local found       = {}
    local all_recipes = script_manager:getAllEvolvedRecipesList()

    for i = 0, all_recipes:size() - 1 do

        local recipe = all_recipes:get(i)

        for index, result in ipairs(RESULTS) do
            if recipe:getFullResultItem() == result then
                table.insert(found, recipe)
            end
        end

    end

    return found

end

-- Key format read off vanilla Salad
function PotatoSalad.KeysUseFullType(script_manager)

    local all_recipes = script_manager:getAllEvolvedRecipesList()

    for i = 0, all_recipes:size() - 1 do

        local recipe = all_recipes:get(i)

        if recipe:getFullResultItem() == "Base.Salad" then
            return recipe:getItemsList():containsKey("Base.Pickles")
        end

    end

    Utils.Log("vanilla Salad recipe not found, short ingredient keys assumed")
    return false

end

PotatoSalad.RegisterExtras()
