require "ISUI/ISInventoryPane"
require "ISUI/ISInventoryPaneContextMenu"
require "VSZGunStrip/Stripper"

local Menu = {}
VSZGunStrip.Menu = Menu

local Stripper = VSZGunStrip.Stripper

function Menu.OnStripOne(weapon, player)

    Stripper.Strip(player, weapon)

end

function Menu.OnStripAll(weapons, player)

    for index, weapon in ipairs(weapons) do
        Stripper.Strip(player, weapon)
    end

end

function Menu.BuildTooltip(report)

    local lines = {}
    for index, name in ipairs(report.part_names) do
        table.insert(lines, name)
    end

    if report.magazine then
        table.insert(lines, getText("IGUI_VSZGunStrip_Magazine"))
    end

    if report.loose_rounds > 0 then
        table.insert(lines, getText("IGUI_VSZGunStrip_LooseRounds", report.loose_rounds))
    end

    if report.chamber then
        table.insert(lines, getText("IGUI_VSZGunStrip_Chamber"))
    end

    local tooltip = ISInventoryPaneContextMenu.addToolTip()
    tooltip.description = table.concat(lines, " <LINE> ")

    return tooltip

end

function Menu.OnFillInventoryObjectContextMenu(player_num, context, items)

    local player  = getSpecificPlayer(player_num)
    local weapons = {}
    local reports = {}

    for index, item in ipairs(ISInventoryPane.getActualItems(items)) do
        if Stripper.IsFirearm(item) then
            local report = Stripper.Inspect(player, item)
            if Stripper.HasWork(report) then
                table.insert(weapons, item)
                table.insert(reports, report)
            end
        end
    end

    if #weapons == 0 then
        return
    end

    local option = context:addOption(getText("ContextMenu_VSZGunStrip_One"), weapons[1], Menu.OnStripOne, player)
    option.toolTip = Menu.BuildTooltip(reports[1])

    if #weapons > 1 then
        context:addOption(getText("ContextMenu_VSZGunStrip_All", #weapons), weapons, Menu.OnStripAll, player)
    end

end

Events.OnFillInventoryObjectContextMenu.Add(Menu.OnFillInventoryObjectContextMenu)
