require "VSZUtilsLib/IconOverlay"
require "VSZUtilsLib/ItemSkills"

SkillStickers = SkillStickers or {}

local Stickers = {}
SkillStickers.Stickers = Stickers

local IconOverlay = VSZUtilsLib.IconOverlay
local ItemSkills  = VSZUtilsLib.ItemSkills

local TEXTURE_PATH  = "media/ui/SkillStickers/%s.png"
local LABEL_TEXTURE = "Label_Cassette"
local STICKER_RATIO = 0.5
local BAND_RATIO    = 0.125

local CASSETTE_ICON = "Cassette3"
local BOOK_ICON     = "Book"

local CASSETTE_STICKER_X = 17 / 32
local CASSETTE_STICKER_Y = 19 / 32
local BOOK_STICKER_X     = 17 / 32
local BOOK_STICKER_Y     = 13 / 32

local TIER_MID_XP  = 150
local TIER_HIGH_XP = 300

local COLOR_LOW  = { r = 0.30, g = 0.80, b = 0.30 }
local COLOR_MID  = { r = 0.95, g = 0.85, b = 0.20 }
local COLOR_HIGH = { r = 0.95, g = 0.45, b = 0.75 }

local textures = {}

function Stickers.GetTexture(name)

    local texture = textures[name]

    if texture == nil then
        texture = getTexture(string.format(TEXTURE_PATH, name))
        if texture == nil then
            texture = false
        end
        textures[name] = texture
    end

    if texture == false then
        return nil
    end

    return texture

end

function Stickers.GetTierColor(total_xp)

    if total_xp >= TIER_HIGH_XP then
        return COLOR_HIGH
    end

    if total_xp >= TIER_MID_XP then
        return COLOR_MID
    end

    return COLOR_LOW

end

function Stickers.DrawTape(ui, item, x, y, w, h, alpha, media)

    local color   = Stickers.GetTierColor(media.total_xp)
    local sticker = Stickers.GetTexture(media.main_perk)

    -- other mods' tapes may have their own icon
    if IconOverlay.GetIconName(item) ~= CASSETTE_ICON then
        IconOverlay.DrawBand(ui, x, y, w, h, BAND_RATIO, alpha, color)
        IconOverlay.DrawCorner(ui, sticker, x, y, w, h, IconOverlay.CORNER_TOP_RIGHT, STICKER_RATIO, alpha)
        return
    end

    IconOverlay.DrawTinted(ui, Stickers.GetTexture(LABEL_TEXTURE), x, y, w, h, alpha, color)
    IconOverlay.DrawAt(ui, sticker, x, y, w, h, CASSETTE_STICKER_X, CASSETTE_STICKER_Y, STICKER_RATIO, alpha)

end

-- Books carry the volume in their name, so no label
function Stickers.DrawBook(ui, item, x, y, w, h, alpha, perk)

    local sticker   = Stickers.GetTexture(perk)
    local icon_name = IconOverlay.GetIconName(item)

    if icon_name == nil or string.sub(icon_name, 1, string.len(BOOK_ICON)) ~= BOOK_ICON then
        IconOverlay.DrawCorner(ui, sticker, x, y, w, h, IconOverlay.CORNER_TOP_RIGHT, STICKER_RATIO, alpha)
        return
    end

    IconOverlay.DrawAt(ui, sticker, x, y, w, h, BOOK_STICKER_X, BOOK_STICKER_Y, STICKER_RATIO, alpha)

end

function Stickers.Draw(ui, item, x, y, w, h, alpha)

    local media = ItemSkills.ForMedia(item:getMediaData())
    if media ~= nil then
        Stickers.DrawTape(ui, item, x, y, w, h, alpha, media)
        return
    end

    local book_perk = ItemSkills.ForBook(item)
    if book_perk ~= nil then
        Stickers.DrawBook(ui, item, x, y, w, h, alpha, book_perk)
    end

end

IconOverlay.Register("SkillStickers", Stickers.Draw)
