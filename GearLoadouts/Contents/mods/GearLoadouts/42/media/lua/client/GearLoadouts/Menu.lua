require "ISUI/ISContextMenu"
require "VSZUtilsLib/ContainerMenu"
require "GearLoadouts/Storage"
require "GearLoadouts/Snapshot"
require "GearLoadouts/Applier"
require "GearLoadouts/NameDialog"
require "GearLoadouts/Window"

local Menu = {}
GearLoadouts.Menu = Menu

local Storage       = GearLoadouts.Storage
local Snapshot      = GearLoadouts.Snapshot
local Applier       = GearLoadouts.Applier
local NameDialog    = GearLoadouts.NameDialog
local Window        = GearLoadouts.Window
local ContainerMenu = VSZUtilsLib.ContainerMenu

function Menu.OnManage(player)

    Window.Open(player)

end

-- Target and source are unused for a new loadout
function Menu.OnNameEntered(target, player, name, source)

    Storage.Add(player, Snapshot.Take(player, name))
    HaloTextHelper.addGoodText(player, getText("IGUI_GearLoadouts_Saved", name))

    if Window.instance ~= nil then
        Window.instance:Refresh(name)
    end

end

function Menu.OnNew(player)

    local request = {}
    request.player    = player
    request.title     = getText("IGUI_GearLoadouts_EnterName")
    request.text      = ""
    request.own_name  = nil
    request.source    = nil
    request.target    = nil
    request.on_accept = Menu.OnNameEntered

    NameDialog.Open(request)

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

    submenu:addOption(getText("ContextMenu_GearLoadouts_Manage"), player, Menu.OnManage)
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
