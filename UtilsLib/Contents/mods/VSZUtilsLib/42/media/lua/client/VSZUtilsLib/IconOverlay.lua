require "ISUI/ISInventoryItem"
require "VSZUtilsLib/Logger"

VSZUtilsLib = VSZUtilsLib or {}

-- Kept across a Lua reload, so the hook never wraps itself
local IconOverlay = VSZUtilsLib.IconOverlay or {}
VSZUtilsLib.IconOverlay = IconOverlay

IconOverlay.CORNER_TOP_LEFT     = 1
IconOverlay.CORNER_TOP_RIGHT    = 2
IconOverlay.CORNER_BOTTOM_LEFT  = 3
IconOverlay.CORNER_BOTTOM_RIGHT = 4

local log = VSZUtilsLib.Logger.New("VSZUtilsLib")

IconOverlay.drawers = IconOverlay.drawers or {}

IconOverlay.vanilla_render = IconOverlay.vanilla_render or ISInventoryItem.renderItemIcon

function IconOverlay.Register(id, draw)

    for index, drawer in ipairs(IconOverlay.drawers) do
        if drawer.id == id then
            drawer.draw   = draw
            drawer.failed = false
            return
        end
    end

    local drawer = {}
    drawer.id     = id
    drawer.draw   = draw
    drawer.failed = false

    table.insert(IconOverlay.drawers, drawer)

end

function IconOverlay.DrawCorner(ui, texture, x, y, w, h, corner, size_ratio, alpha)

    if texture == nil then
        return
    end

    local size = math.floor(w * size_ratio)
    local left = x
    local top  = y

    if corner == IconOverlay.CORNER_TOP_RIGHT or corner == IconOverlay.CORNER_BOTTOM_RIGHT then
        left = x + w - size
    end

    if corner == IconOverlay.CORNER_BOTTOM_LEFT or corner == IconOverlay.CORNER_BOTTOM_RIGHT then
        top = y + h - size
    end

    ui:drawTextureScaled(texture, left, top, size, size, alpha)

end

-- Center and size as parts of the icon
function IconOverlay.DrawAt(ui, texture, x, y, w, h, center_x, center_y, size_ratio, alpha)

    if texture == nil then
        return
    end

    local size = math.floor(w * size_ratio)
    local left = math.floor(x + w * center_x - size / 2)
    local top  = math.floor(y + h * center_y - size / 2)

    ui:drawTextureScaled(texture, left, top, size, size, alpha)

end

-- White mask texture, color { r, g, b }
function IconOverlay.DrawTinted(ui, texture, x, y, w, h, alpha, color)

    if texture == nil then
        return
    end

    ui:drawTextureScaled(texture, x, y, w, h, alpha, color.r, color.g, color.b)

end

function IconOverlay.DrawBand(ui, x, y, w, h, height_ratio, alpha, color)

    local height = math.max(2, math.floor(h * height_ratio))
    ui:drawRect(x, y, w, height, alpha, color.r, color.g, color.b)

end

function IconOverlay.GetIconName(item)

    local script = item:getScriptItem()
    if script == nil then
        return nil
    end

    return script:getIcon()

end

local function RunDrawers(ui, item, x, y, w, h, alpha)

    for index, drawer in ipairs(IconOverlay.drawers) do
        if not drawer.failed then
            local ok, exc = pcall(drawer.draw, ui, item, x, y, w, h, alpha)
            if not ok then
                -- runs every frame, so one log line and the drawer stays off
                drawer.failed = true
                log:Error(string.format("icon overlay '%s' failed and was disabled: %s", drawer.id, tostring(exc)))
            end
        end
    end

end

function IconOverlay.RenderItemIcon(ui, item, x, y, alpha, w, h)

    IconOverlay.vanilla_render(ui, item, x, y, alpha, w, h)

    if item == nil or #IconOverlay.drawers == 0 then
        return
    end

    local texture = item:getTex()
    if texture == nil then
        return
    end

    if w == nil or h == nil then
        w = texture:getWidthOrig()
        h = texture:getHeightOrig()
    end

    if alpha == nil then
        alpha = 1.0
    end

    RunDrawers(ui, item, x, y, w, h, alpha)

end

ISInventoryItem.renderItemIcon = IconOverlay.RenderItemIcon
