require "LootGoblin/Client"
require "VSZUtilsLib/ContainerLook"
require "VSZUtilsLib/ItemTooltip"

local Tooltip = {}
LootGoblin.Tooltip = Tooltip

local Client        = LootGoblin.Client
local ContainerLook = VSZUtilsLib.ContainerLook
local ItemTooltip   = VSZUtilsLib.ItemTooltip

local ROW_INDENT = 1

local function CompareRows(a, b)

    return a.name < b.name

end

local function BuildRow(entry, count)

    local name = entry.look.name
    if name == nil then
        name = "?"
    end

    if entry.shared then
        name = getText("IGUI_LootGoblin_Shared", name)
    end

    local row = ItemTooltip.Text(string.format("%s: %dx", name, count), ROW_INDENT)
    row.name       = name
    row.icon       = ContainerLook.TextureFromName(entry.look.icon)
    row.icon_color = entry.look.color

    return row

end

function Tooltip.Provide(item)

    local item_key = LootGoblin.ItemKey(item)
    local rows     = {}
    local total    = 0

    for key, entry in pairs(Client.entries) do
        local count = entry.items[item_key]
        if count ~= nil and count > 0 then
            total = total + count
            table.insert(rows, BuildRow(entry, count))
        end
    end

    if total == 0 then
        return nil
    end

    table.sort(rows, CompareRows)

    local header = ItemTooltip.Text(getText("IGUI_LootGoblin_Header", tostring(total)), 0, ItemTooltip.COLOR_MOD)
    local lines  = { header, ItemTooltip.Separator() }

    for index, row in ipairs(rows) do
        table.insert(lines, row)
    end

    return lines

end

ItemTooltip.Register("LootGoblin", Tooltip.Provide)
