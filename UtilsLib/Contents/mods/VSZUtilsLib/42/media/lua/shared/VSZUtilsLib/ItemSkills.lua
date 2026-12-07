VSZUtilsLib = VSZUtilsLib or {}

local ItemSkills = {}
VSZUtilsLib.ItemSkills = ItemSkills

ItemSkills.MEDIA_XP_PER_POINT = 50

local MEDIA_CODE_TO_PERK = {
    AIM = "Aiming",
    BAA = "Axe",
    BLA = "Blacksmith",
    BUA = "Blunt",
    BUT = "Butchering",
    CMB = "Combat",
    COO = "Cooking",
    CRP = "Woodwork",
    CRV = "Carving",
    DOC = "Doctor",
    ELC = "Electricity",
    FIS = "Fishing",
    FKN = "FlintKnapping",
    FOR = "PlantScavenging",
    FRM = "Farming",
    GLA = "Glassmaking",
    HUS = "Husbandry",
    LBA = "LongBlade",
    LFT = "Lightfoot",
    MAS = "Masonry",
    MEC = "Mechanics",
    MTL = "MetalWelding",
    NIM = "Nimble",
    POT = "Pottery",
    REL = "Reloading",
    SBA = "SmallBlade",
    SBU = "SmallBlunt",
    SNE = "Sneak",
    SPE = "Spear",
    SPR = "Sprinting",
    TAI = "Tailoring",
    TRA = "Trapping",
    TRK = "Tracking",
}

local BOOK_SKILL_TO_PERK = {
    Aiming        = "Aiming",
    Blacksmith    = "Blacksmith",
    Butchering    = "Butchering",
    Carpentry     = "Woodwork",
    Carving       = "Carving",
    Cooking       = "Cooking",
    Electricity   = "Electricity",
    Farming       = "Farming",
    FirstAid      = "Doctor",
    Fishing       = "Fishing",
    FlintKnapping = "FlintKnapping",
    Foraging      = "PlantScavenging",
    Glassmaking   = "Glassmaking",
    Husbandry     = "Husbandry",
    LongBlade     = "LongBlade",
    Maintenance   = "Maintenance",
    Masonry       = "Masonry",
    Mechanics     = "Mechanics",
    MetalWelding  = "MetalWelding",
    Pottery       = "Pottery",
    Reloading     = "Reloading",
    Tailoring     = "Tailoring",
    Tracking      = "Tracking",
    Trapping      = "Trapping",
}

local media_cache = {}

-- Three letter code, sign, then amount
local function ParseMediaCode(code, skills)

    if string.len(code) < 5 then
        return
    end

    local perk = MEDIA_CODE_TO_PERK[string.sub(code, 1, 3)]
    if perk == nil then
        return
    end

    local amount = tonumber(string.sub(code, 5))
    if amount == nil or amount <= 0 or string.sub(code, 4, 4) == "-" then
        return
    end

    local xp = amount * ItemSkills.MEDIA_XP_PER_POINT
    if skills[perk] == nil then
        skills[perk] = 0
    end
    skills[perk] = skills[perk] + xp

end

local function ParseMedia(media_data)

    local result = {}
    result.skills    = {}
    result.main_perk = nil
    result.total_xp  = 0

    local main_xp = 0
    local count   = media_data:getLineCount()

    for index = 0, count - 1 do
        local codes = media_data:getLine(index):getCodes()
        if codes ~= nil then
            for code in string.gmatch(codes, "[^,]+") do
                ParseMediaCode(code, result.skills)
            end
        end
    end

    -- table order is unspecified, ties go to the first name alphabetically
    for perk, xp in pairs(result.skills) do
        result.total_xp = result.total_xp + xp
        if xp > main_xp or (xp == main_xp and perk < result.main_perk) then
            main_xp          = xp
            result.main_perk = perk
        end
    end

    return result

end

function ItemSkills.ForMedia(media_data)

    if media_data == nil then
        return nil
    end

    local id     = media_data:getId()
    local result = media_cache[id]

    if result == nil then
        result = ParseMedia(media_data)
        media_cache[id] = result
    end

    if result.main_perk == nil then
        return nil
    end

    return result

end

function ItemSkills.ForBook(item)

    if not item:IsLiterature() then
        return nil
    end

    local skill = item:getSkillTrained()
    if skill == nil then
        return nil
    end

    return BOOK_SKILL_TO_PERK[skill]

end
