require "LootGoblin/Client"
require "VSZUtilsLib/ContainerRef"
require "VSZUtilsLib/IconOverlay"
require "VSZUtilsLib/ContainerButtonOverlay"

local Marks = {}
LootGoblin.Marks = Marks

local Client                 = LootGoblin.Client
local ContainerRef           = VSZUtilsLib.ContainerRef
local IconOverlay            = VSZUtilsLib.IconOverlay
local ContainerButtonOverlay = VSZUtilsLib.ContainerButtonOverlay

local TRACKED_TEXTURE = "media/ui/LootGoblin/Tracked.png"
local SHARED_TEXTURE  = "media/ui/LootGoblin/Shared.png"

local ITEM_MARK_RATIO   = 0.35
local BUTTON_MARK_RATIO = 0.3

-- Ring per side, part of the dot size
local RING_RATIO  = 0.3
local MIN_RING_PX = 2

local textures = {}

function Marks.GetTexture(path)

    local texture = textures[path]
    if texture == nil then
        texture = getTexture(path)
        textures[path] = texture
    end

    return texture

end

-- Both on: shared dot inside a grown tracked one
function Marks.DrawPair(ui, x, y, size, tracked, shared, alpha)

    -- the corner stays put, the shared dot moves in by the ring
    local ring = 0
    if tracked and shared then
        ring = math.max(MIN_RING_PX, math.floor(size * RING_RATIO))
    end

    if tracked then
        local tracked_size = size + ring * 2
        ui:drawTextureScaled(Marks.GetTexture(TRACKED_TEXTURE), x, y, tracked_size, tracked_size, alpha)
    end

    if shared then
        ui:drawTextureScaled(Marks.GetTexture(SHARED_TEXTURE), x + ring, y + ring, size, size, alpha)
    end

end

function Marks.DrawItem(ui, item, x, y, w, h, alpha)

    local mark = Client.item_marks[LootGoblin.ItemKey(item)]
    if mark == nil then
        return
    end

    local size = math.floor(w * ITEM_MARK_RATIO)
    Marks.DrawPair(ui, x, y, size, mark.tracked, mark.shared, alpha)

end

function Marks.DrawButton(button, container, w, h)

    local entry = Client.GetEntry(ContainerRef.FromContainer(container, false))
    if entry == nil then
        return
    end

    local size = math.floor(math.min(w, h) * BUTTON_MARK_RATIO)
    Marks.DrawPair(button, 1, 1, size, entry.tracked, entry.shared, 1.0)

end

IconOverlay.Register("LootGoblin", Marks.DrawItem)
ContainerButtonOverlay.Register("LootGoblin", Marks.DrawButton)
