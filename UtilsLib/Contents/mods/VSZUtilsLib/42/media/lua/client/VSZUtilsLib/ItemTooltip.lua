require "ISUI/ISToolTipInv"
require "VSZUtilsLib/Logger"

VSZUtilsLib = VSZUtilsLib or {}

-- Kept across a Lua reload, so the hook never wraps itself
local ItemTooltip = VSZUtilsLib.ItemTooltip or {}
VSZUtilsLib.ItemTooltip = ItemTooltip

local ICON_GAP     = 4
local SEPARATOR_H  = 5
local INDENT_CHARS = 2

local WHITE = { r = 1.0, g = 1.0, b = 1.0 }

-- Vanilla "Mod:" line color (CornFlowerBlue)
ItemTooltip.COLOR_MOD = { r = 100 / 255, g = 149 / 255, b = 237 / 255 }

local log = VSZUtilsLib.Logger.New("VSZUtilsLib")

ItemTooltip.providers = ItemTooltip.providers or {}

ItemTooltip.vanilla_render     = ItemTooltip.vanilla_render or ISToolTipInv.render
ItemTooltip.vanilla_set_width  = ItemTooltip.vanilla_set_width or ISToolTipInv.setWidth
ItemTooltip.vanilla_set_height = ItemTooltip.vanilla_set_height or ISToolTipInv.setHeight

function ItemTooltip.Register(id, provider)

    for index, entry in ipairs(ItemTooltip.providers) do
        if entry.id == id then
            entry.provider = provider
            entry.failed   = false
            return
        end
    end

    local entry = {}
    entry.id       = id
    entry.provider = provider
    entry.failed   = false

    table.insert(ItemTooltip.providers, entry)

end

local function CollectLines(item)

    local lines = {}

    for index, entry in ipairs(ItemTooltip.providers) do
        if not entry.failed then
            -- second result is the error on failure, else the lines
            local ok, result = pcall(entry.provider, item)
            if not ok then
                -- runs every frame, so one log line and the provider stays off
                entry.failed = true
                log:Error(string.format("tooltip provider '%s' failed and was disabled: %s", entry.id, tostring(result)))
            elseif result ~= nil then
                for line_index, line in ipairs(result) do
                    table.insert(lines, line)
                end
            end
        end
    end

    return lines

end

function ItemTooltip.Text(text, indent, color)

    local line = {}
    line.text   = text
    line.indent = indent
    line.color  = color

    return line

end

function ItemTooltip.Separator()

    local line = {}
    line.separator = true

    return line

end

-- Vanilla text font and padding (font option)
local function GetMetrics(tooltip)

    local text_manager = getTextManager()
    local font         = tooltip:getFont()
    local pad          = text_manager:MeasureStringX(font, "0")

    local metrics = {}
    metrics.font     = font
    metrics.pad      = pad
    metrics.line_h   = text_manager:getFontHeight(font)
    metrics.indent_w = pad * INDENT_CHARS

    return metrics

end

local function LineHeight(line, metrics)

    if line.separator then
        return SEPARATOR_H
    end

    return metrics.line_h

end

local function LineLeft(line, metrics)

    local indent = line.indent
    if indent == nil then
        indent = 0
    end

    return metrics.pad + indent * metrics.indent_w

end

local function Measure(lines, metrics)

    local text_manager = getTextManager()
    local width        = 0
    local height       = 0

    for index, line in ipairs(lines) do
        if not line.separator then
            local line_w = LineLeft(line, metrics) + text_manager:MeasureStringX(metrics.font, line.text)
            if line.icon ~= nil then
                line_w = line_w + metrics.line_h + ICON_GAP
            end
            width = math.max(width, line_w)
        end

        height = height + LineHeight(line, metrics)
    end

    local size = {}
    size.width   = width + metrics.pad
    size.height  = height + math.floor(metrics.pad / 2)
    size.metrics = metrics

    return size

end

local function DrawLines(ui, lines, top, metrics)

    local line_h = metrics.line_h
    local y      = top

    for index, line in ipairs(lines) do
        if line.separator then
            local middle = y + math.floor(SEPARATOR_H / 2)
            ui:drawRect(metrics.pad, middle, ui.width - metrics.pad * 2, 1, 0.6, 0.6, 0.6, 0.6)
        else
            local x = LineLeft(line, metrics)

            if line.icon ~= nil then
                local back = line.icon_color
                if back ~= nil then
                    local alpha = back.a
                    if alpha == nil then
                        alpha = 1.0
                    end
                    ui:drawRect(x, y, line_h, line_h, alpha, back.r, back.g, back.b)
                end

                ui:drawTextureScaledAspect(line.icon, x, y, line_h, line_h, 1.0, 1.0, 1.0, 1.0)
                x = x + line_h + ICON_GAP
            end

            local color = line.color
            if color == nil then
                color = WHITE
            end

            ui:drawText(line.text, x, y, color.r, color.g, color.b, 1.0, metrics.font)
        end

        y = y + LineHeight(line, metrics)
    end

end

-- Keep-on-screen moves only the panel, not the text
local function SyncTooltip(self)

    -- vanilla's setY already clamps with the last frame's height
    self:setX(self.x)
    self:setY(self.y)
    self.tooltip:setX(self.x)
    self.tooltip:setY(self.y)

end

-- Vanilla sizes the panel during render
function ItemTooltip.SetWidth(self, width)

    if self.vsz_extra == nil then
        ItemTooltip.vanilla_set_width(self, width)
        return
    end

    ItemTooltip.vanilla_set_width(self, math.max(width, self.vsz_extra.width))
    SyncTooltip(self)

end

function ItemTooltip.SetHeight(self, height)

    -- the last frame may still have been the taller one
    if self.vsz_extra == nil then
        ItemTooltip.vanilla_set_height(self, height)
        if self.tooltip ~= nil then
            SyncTooltip(self)
        end
        return
    end

    self.vsz_extra.top = height

    local total = height + self.vsz_extra.height

    local screen_h = getCore():getScreenHeight()
    if self.y + total > screen_h then
        self.y = math.max(0, screen_h - total - 1)
    end

    ItemTooltip.vanilla_set_height(self, total)
    SyncTooltip(self)

end

function ItemTooltip.Render(self)

    self.vsz_extra = nil

    local lines = {}
    if self.item ~= nil and #ItemTooltip.providers > 0 then
        lines = CollectLines(self.item)
    end

    if #lines > 0 then
        self.vsz_extra = Measure(lines, GetMetrics(self.tooltip))
    end

    ItemTooltip.vanilla_render(self)

    local extra = self.vsz_extra
    self.vsz_extra = nil

    -- no top means vanilla skipped drawing, e.g. a context menu is open
    if extra == nil or extra.top == nil then
        return
    end

    DrawLines(self, lines, extra.top, extra.metrics)

end

ISToolTipInv.render    = ItemTooltip.Render
ISToolTipInv.setWidth  = ItemTooltip.SetWidth
ISToolTipInv.setHeight = ItemTooltip.SetHeight
