require "Items/ProceduralDistributions"

VSZUtilsLib = VSZUtilsLib or {}

local LootDistribution = {}
VSZUtilsLib.LootDistribution = LootDistribution

-- Call from OnPreDistributionMerge
function LootDistribution.AddToProcedural(list_name, full_type, weight)

    local distribution = ProceduralDistributions.list[list_name]

    if distribution == nil then
        return false
    end

    table.insert(distribution.items, full_type)
    table.insert(distribution.items, weight)

    return true

end
