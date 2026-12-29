require "ISUI/ISContextMenu"
require "ISUI/ISWorldObjectContextMenu"
require "VSZDebugTools/Shared"

local Menu = {}
VSZDebugTools.Menu = Menu

local Shared = VSZDebugTools.Shared

local ICON = "media/ui/VSZDebugTools/Icon.png"

Menu.extensions = Menu.extensions or {}

-- build(root, player) adds a submenu to the Debug Tools menu
function Menu.Register(id, build)

    for index, extension in ipairs(Menu.extensions) do
        if extension.id == id then
            extension.build = build
            return
        end
    end

    table.insert(Menu.extensions, { id = id, build = build })

end

function Menu.AddExtensions(root, player)

    for index, extension in ipairs(Menu.extensions) do
        local ok, exc = pcall(extension.build, root, player)
        if not ok then
            print(string.format("[VSZDebugTools] menu extension '%s' failed: %s", extension.id, tostring(exc)))
        end
    end

end

function Menu.OnZombies(player, count)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_ZOMBIES, { count = count })

end

function Menu.OnAmmo(player)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_AMMO, {})

end

function Menu.OnWeapons(player, kind)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_WEAPONS, { kind = kind })

end

function Menu.OnKit(player)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_KIT, {})

end

function Menu.OnClearDay(player)

    sendClientCommand(player, Shared.MODULE, Shared.COMMAND_CLEAR_DAY, {})

end

function Menu.AddSubMenu(parent, text)

    local option  = parent:addOption(text)
    local submenu = ISContextMenu:getNew(parent)
    parent:addSubMenu(option, submenu)

    return submenu, option

end

function Menu.AddSpawn(parent, player)

    local spawn = Menu.AddSubMenu(parent, getText("ContextMenu_VSZDebugTools_Spawn"))

    local zombies = Menu.AddSubMenu(spawn, getText("ContextMenu_VSZDebugTools_Zombies"))
    for index, count in ipairs(Shared.ZOMBIE_COUNTS) do
        zombies:addOption(tostring(count), player, Menu.OnZombies, count)
    end

    spawn:addOption(getText("ContextMenu_VSZDebugTools_Ammo"), player, Menu.OnAmmo)

    local weapons = Menu.AddSubMenu(spawn, getText("ContextMenu_VSZDebugTools_Weapons"))
    weapons:addOption(getText("ContextMenu_VSZDebugTools_WeaponsCombo"), player, Menu.OnWeapons, Shared.WEAPONS_COMBO)
    weapons:addOption(getText("ContextMenu_VSZDebugTools_WeaponsFirearms"), player, Menu.OnWeapons, Shared.WEAPONS_FIREARMS)
    weapons:addOption(getText("ContextMenu_VSZDebugTools_WeaponsMelee"), player, Menu.OnWeapons, Shared.WEAPONS_MELEE)

    spawn:addOption(getText("ContextMenu_VSZDebugTools_Kit"), player, Menu.OnKit)

end

function Menu.AddEnvironment(parent, player)

    local environment = Menu.AddSubMenu(parent, getText("ContextMenu_VSZDebugTools_Environment"))
    environment:addOption(getText("ContextMenu_VSZDebugTools_ClearDay"), player, Menu.OnClearDay)

end

function Menu.OnFillWorldObjectContextMenu(player_num, context, worldobjects, test)

    if not Shared.IsAllowed() then
        return
    end

    if test then
        return ISWorldObjectContextMenu.setTest()
    end

    local player = getSpecificPlayer(player_num)

    local root, root_option = Menu.AddSubMenu(context, getText("ContextMenu_VSZDebugTools"))
    root_option.iconTexture = getTexture(ICON)

    Menu.AddSpawn(root, player)
    Menu.AddEnvironment(root, player)
    Menu.AddExtensions(root, player)

end

function Menu.OnServerCommand(module, command, args)

    if module ~= Shared.MODULE then
        return
    end

    if command == Shared.COMMAND_CLEAR_FOG then
        Shared.ClearFog()
    end

end

Events.OnFillWorldObjectContextMenu.Add(Menu.OnFillWorldObjectContextMenu)
Events.OnServerCommand.Add(Menu.OnServerCommand)
