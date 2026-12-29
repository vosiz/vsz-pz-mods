require "XmasDinnerCZGift/Utils"

XmasDinnerCZGift = XmasDinnerCZGift or {}

local Utils = XmasDinnerCZGift.Utils

-- Bump to apply the setup once more
local SETUP_VERSION = 3
local HUNGER        = 0.3
local COOKING_LEVEL = 1

-- Wait for the state the server sends after login
local DELAY_TICKS = 300

-- Player ModData from the client isn't saved in MP
local SETUP_FILE = "XmasDinnerCZGift_setup.txt"

local MAGAZINE_RECIPES = {
    "MakeBreadcrumbsFromLoaf",
    "MakeBreadcrumbsFromSlice",
    "BreadChickenSchnitzel",
    "BreadPorkSchnitzel",
    "BreadFishSchnitzel",
    "PreparePotatoSaladBowl",
    "PreparePotatoSaladPot",
    "DividePotatoSaladPot",
}

local Setup = {}
Setup.TicksLeft = 0
Setup.Player    = nil

XmasDinnerCZGift.Setup = Setup

function Setup.OnCreatePlayer(player_index, player)

    Setup.Player    = player
    Setup.TicksLeft = DELAY_TICKS

    Events.OnTick.Add(Setup.OnTick)

end

function Setup.OnTick()

    Setup.TicksLeft = Setup.TicksLeft - 1

    if Setup.TicksLeft > 0 then
        return
    end

    Events.OnTick.Remove(Setup.OnTick)
    Setup.Apply(Setup.Player)

end

-- Hungry, Nutritionist, Cooking 1 XP below 2
function Setup.Apply(player)

    if player == nil then
        return
    end

    local key             = string.format("%s@%s", player:getUsername(), getWorld():getWorld())
    local versions        = Setup.ReadVersions()
    local applied_version = versions[key] or 0

    if applied_version >= SETUP_VERSION then
        return
    end

    if not player:hasTrait(CharacterTrait.NUTRITIONIST) then
        player:getCharacterTraits():add(CharacterTrait.NUTRITIONIST)
        SyncXp(player)
    end

    player:getStats():set(CharacterStat.HUNGER, HUNGER)
    sendPlayerStat(player, CharacterStat.HUNGER)

    Setup.SetCookingBelowNextLevel(player)
    Setup.ForgetMagazineRecipes(player)

    versions[key] = SETUP_VERSION
    Setup.WriteVersions(versions)

    local cooking_level = player:getPerkLevel(Perks.Cooking)
    Utils.Log(string.format("character setup v%d applied, Cooking %d", SETUP_VERSION, cooking_level))

end

-- Same as the admin panel level buttons
function Setup.SetCookingBelowNextLevel(player)

    local perk      = PerkFactory.getPerk(Perks.Cooking)
    local target_xp = perk:getTotalXpForLevel(COOKING_LEVEL + 1) - 1
    local amount    = target_xp - player:getXp():getXP(Perks.Cooking)

    if isClient() then
        local command =
            string.format("/addxp \"%s\" %s=%s -false", player:getUsername(), tostring(Perks.Cooking), tostring(amount))
        SendCommandToServer(command)
    end

    player:getXp():AddXP(Perks.Cooking, amount, false, false, false, false)

end

function Setup.ForgetMagazineRecipes(player)

    local known_recipes = player:getKnownRecipes()

    for index, recipe in ipairs(MAGAZINE_RECIPES) do
        known_recipes:remove(recipe)
    end

    SyncXp(player)

end

-- One "username@world=version" line per character
function Setup.ReadVersions()

    local versions = {}
    local reader   = getFileReader(SETUP_FILE, true)

    if reader == nil then
        return versions
    end

    local line = reader:readLine()

    while line ~= nil do

        local key, version = line:match("^(.+)=(%d+)$")

        if key ~= nil then
            versions[key] = tonumber(version)
        end

        line = reader:readLine()

    end

    reader:close()

    return versions

end

function Setup.WriteVersions(versions)

    local writer = getFileWriter(SETUP_FILE, true, false)

    if writer == nil then
        Utils.Log(string.format("can't write %s", SETUP_FILE))
        return
    end

    for key, version in pairs(versions) do
        writer:write(string.format("%s=%d\n", key, version))
    end

    writer:close()

end

Events.OnCreatePlayer.Add(Setup.OnCreatePlayer)
