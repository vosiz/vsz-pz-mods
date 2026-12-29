require "VSZDebugTools/Menu"
require "XmasDinnerCZDebug/Shared"

local Menu = {}
XmasDinnerCZDebug.Menu = Menu

local Shared    = XmasDinnerCZDebug.Shared
local DebugMenu = VSZDebugTools.Menu

function Menu.OnDrop(player, set_name, index)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_DROP, { set = set_name, index = index })

end

function Menu.OnLearn(player)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_LEARN, {})

end

function Menu.EntryText(entry)

    local text = string.format("%dx %s", entry.count, getItemNameFromFullType(entry.full_type))

    if entry.cooked then
        text = text .. " " .. getText("ContextMenu_XmasDinnerCZDebug_Cooked")
    end

    return text

end

function Menu.AddSetWithEntries(parent, player, set_name, text_key)

    local submenu = DebugMenu.AddSubMenu(parent, getText(text_key))
    submenu:addOption(getText("ContextMenu_XmasDinnerCZDebug_All"), player, Menu.OnDrop, set_name, nil)

    for index, entry in ipairs(Shared.SETS[set_name]) do
        submenu:addOption(Menu.EntryText(entry), player, Menu.OnDrop, set_name, index)
    end

end

function Menu.Build(root, player)

    local xmas = DebugMenu.AddSubMenu(root, getText("ContextMenu_XmasDinnerCZDebug"))

    xmas:addOption(getText("ContextMenu_XmasDinnerCZDebug_Whole"), player, Menu.OnDrop, Shared.SET_WHOLE, nil)
    Menu.AddSetWithEntries(xmas, player, Shared.SET_TOOLS, "ContextMenu_XmasDinnerCZDebug_Tools")
    Menu.AddSetWithEntries(xmas, player, Shared.SET_RAW, "ContextMenu_XmasDinnerCZDebug_Raw")
    Menu.AddSetWithEntries(xmas, player, Shared.SET_EXTRAS, "ContextMenu_XmasDinnerCZDebug_Extras")
    Menu.AddSetWithEntries(xmas, player, Shared.SET_READY, "ContextMenu_XmasDinnerCZDebug_Ready")
    Menu.AddSetWithEntries(xmas, player, Shared.SET_LEGACY, "ContextMenu_XmasDinnerCZDebug_Legacy")
    xmas:addOption(getText("ContextMenu_XmasDinnerCZDebug_Carp"), player, Menu.OnDrop, Shared.SET_CARP, nil)
    xmas:addOption(getText("ContextMenu_XmasDinnerCZDebug_Learn"), player, Menu.OnLearn)

end

DebugMenu.Register("XmasDinnerCZDebug", Menu.Build)
