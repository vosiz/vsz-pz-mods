require "VSZUtilsLib/Logger"
require "VSZUtilsLib/EvolvedRecipes"

XmasDinnerCZ = XmasDinnerCZ or {}

local EvolvedRecipes = VSZUtilsLib.EvolvedRecipes
local log            = VSZUtilsLib.Logger.New("XmasDinnerCZ")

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

function PotatoSalad.RegisterExtras()

    local recipes = EvolvedRecipes.FindByResults(RESULTS)

    for index, extra in ipairs(EXTRAS) do

        local added = EvolvedRecipes.AddIngredient(recipes, TEMPLATE, extra.FullType, extra.Use, extra.Cooked)

        if not added then
            log:Info(string.format("potato salad extra not found: %s", extra.FullType))
        end

    end

end

PotatoSalad.RegisterExtras()
