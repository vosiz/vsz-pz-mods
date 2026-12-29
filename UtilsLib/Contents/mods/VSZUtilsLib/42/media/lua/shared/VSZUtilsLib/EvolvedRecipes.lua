VSZUtilsLib = VSZUtilsLib or {}

local EvolvedRecipes = {}
VSZUtilsLib.EvolvedRecipes = EvolvedRecipes

local use_full_type_cache = nil

function EvolvedRecipes.FindByResults(result_full_types)

    local found       = {}
    local all_recipes = getScriptManager():getAllEvolvedRecipesList()

    for i = 0, all_recipes:size() - 1 do

        local recipe = all_recipes:get(i)

        for index, result in ipairs(result_full_types) do
            if recipe:getFullResultItem() == result then
                table.insert(found, recipe)
            end
        end

    end

    return found

end

-- Key format read off vanilla Salad
function EvolvedRecipes.KeysUseFullType()

    if use_full_type_cache ~= nil then
        return use_full_type_cache
    end

    use_full_type_cache = false

    local all_recipes = getScriptManager():getAllEvolvedRecipesList()

    for i = 0, all_recipes:size() - 1 do

        local recipe = all_recipes:get(i)

        if recipe:getFullResultItem() == "Base.Salad" then
            use_full_type_cache = recipe:getItemsList():containsKey("Base.Pickles")
            break
        end

    end

    return use_full_type_cache

end

-- Recipe lists are built before Lua runs
function EvolvedRecipes.AddIngredient(recipes, template, full_type, use, cooked)

    local item = getScriptManager():getItem(full_type)

    if item == nil then
        return false
    end

    local evolved_recipe = string.format("%s:%d", template, use)

    if cooked then
        evolved_recipe = evolved_recipe .. "|Cooked"
    end

    item:DoParam("EvolvedRecipe = " .. evolved_recipe)

    local key = item:getName()

    if EvolvedRecipes.KeysUseFullType() then
        key = item:getFullName()
    end

    for index, recipe in ipairs(recipes) do

        local item_recipe = ItemRecipe.new(item:getName(), item:getModuleName(), use)

        recipe:getItemsList():put(key, item_recipe)
        recipe:getPossibleItems():add(item_recipe)

    end

    return true

end
