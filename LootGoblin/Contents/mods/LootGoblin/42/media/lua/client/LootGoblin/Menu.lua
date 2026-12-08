require "LootGoblin/Client"
require "VSZUtilsLib/ContainerRef"
require "VSZUtilsLib/ContainerMenu"

local Menu = {}
LootGoblin.Menu = Menu

local Client        = LootGoblin.Client
local ContainerRef  = VSZUtilsLib.ContainerRef
local ContainerMenu = VSZUtilsLib.ContainerMenu

local function Send(command, container)

    local ref = ContainerRef.FromContainer(container, true)
    if ref == nil then
        return
    end

    Client.SendCommand(command, ref, Client.BuildLook(container))

end

function Menu.OnTrack(container)

    Send("Track", container)

end

function Menu.OnUntrack(container)

    Send("Untrack", container)

end

function Menu.OnShare(container)

    Send("Share", container)

end

function Menu.OnUnshare(container)

    Send("Unshare", container)

end

function Menu.OnContainerMenu(context, page, button)

    local container = button.inventory
    if page.onCharacter or not ContainerRef.IsWorldContainer(container) then
        return
    end

    local player = getSpecificPlayer(page.player)
    local square = container:getParent():getSquare()
    if not SafeHouse.isSafehouseAllowInteract(square, player) then
        return
    end

    local owner = LootGoblin.OwnerName(player)
    local entry = Client.GetEntry(ContainerRef.FromContainer(container, false))

    if entry ~= nil and entry.tracked then
        context:addOption(getText("ContextMenu_LootGoblin_Untrack"), container, Menu.OnUntrack)
    else
        context:addOption(getText("ContextMenu_LootGoblin_Track"), container, Menu.OnTrack)
    end

    -- only the one who shared it can stop sharing
    if entry == nil or entry.shared_by == nil then
        context:addOption(getText("ContextMenu_LootGoblin_Share"), container, Menu.OnShare)
    elseif entry.shared_by == owner then
        context:addOption(getText("ContextMenu_LootGoblin_Unshare"), container, Menu.OnUnshare)
    end

end

ContainerMenu.Register("LootGoblin", Menu.OnContainerMenu)
