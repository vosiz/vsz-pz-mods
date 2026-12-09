require "ISUI/ISContextMenu"
require "VSZUtilsLib/ContainerMenu"
require "GearLoadouts/Storage"
require "GearLoadouts/Snapshot"
require "GearLoadouts/Applier"

local Menu = {}
GearLoadouts.Menu = Menu

local Storage       = GearLoadouts.Storage
local Snapshot      = GearLoadouts.Snapshot
local Applier       = GearLoadouts.Applier
local ContainerMenu = VSZUtilsLib.ContainerMenu

local MAX_NAME_LENGTH = 40

function Menu.OnNew(player)

    local modal = ISTextBox:new(0, 0, 280, 180, getText("IGUI_GearLoadouts_EnterName"), "", nil, Menu.OnNameEntered, player:getPlayerNum(), player)
    modal:initialise()
    modal:addToUIManager()

end

-- First argument is the text box target, unused
function Menu.OnNameEntered(target, button, player)

    if button.internal ~= "OK" then
        return
    end

    local name = string.gsub(button.parent.entry:getText(), "^%s*(.-)%s*$", "%1")
    if name == "" then
        return
    end

    if string.len(name) > MAX_NAME_LENGTH then
        HaloTextHelper.addBadText(player, getText("IGUI_GearLoadouts_NameTooLong", MAX_NAME_LENGTH))
        return
    end

    if Storage.Find(player, name) ~= nil then
        HaloTextHelper.addBadText(player, getText("IGUI_GearLoadouts_NameTaken", name))
        return
    end

    Storage.Add(player, Snapshot.Take(player, name))
    HaloTextHelper.addGoodText(player, getText("IGUI_GearLoadouts_Saved", name))

end

function Menu.OnResave(player, name)

    Storage.Replace(player, Snapshot.Take(player, name))
    HaloTextHelper.addGoodText(player, getText("IGUI_GearLoadouts_Saved", name))

end

function Menu.OnApply(player, loadout, target)

    Applier.Apply(player, loadout, target)

end

-- Target takes whatever the loadout does not use
function Menu.AddSubmenu(context, player, target)

    local option  = context:addOption(getText("ContextMenu_GearLoadouts"))
    local submenu = ISContextMenu:getNew(context)

    context:addSubMenu(option, submenu)

    submenu:addOption(getText("ContextMenu_GearLoadouts_New"), player, Menu.OnNew)

    local current = Storage.GetCurrent(player)
    if current ~= nil then
        submenu:addOption(getText("ContextMenu_GearLoadouts_Resave", current.name), player, Menu.OnResave, current.name)
    end

    for index, loadout in ipairs(Storage.List(player)) do
        submenu:addOption(loadout.name, player, Menu.OnApply, loadout, target)
    end

end

function Menu.OnFillWorldObjectContextMenu(player_num, context, worldobjects, test)

    if test then
        return
    end

    local player = getSpecificPlayer(player_num)
    Menu.AddSubmenu(context, player, ISInventoryPage.GetFloorContainer(player_num))

end

function Menu.OnContainerMenu(context, page, button)

    if page.onCharacter then
        return
    end

    Menu.AddSubmenu(context, getSpecificPlayer(page.player), button.inventory)

end

Events.OnFillWorldObjectContextMenu.Add(Menu.OnFillWorldObjectContextMenu)
ContainerMenu.Register("GearLoadouts", Menu.OnContainerMenu)
