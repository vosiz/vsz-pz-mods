require "ISUI/ISInventoryPaneContextMenu"

VSZJournalReturn = VSZJournalReturn or {}

local Menu = {}
VSZJournalReturn.Menu = Menu

-- SRJ already searched the inventory and bags
function Menu.FindNearbyWritingTool(player)

    local containers = ISInventoryPaneContextMenu.getContainers(player)
    if containers == nil then
        return nil
    end

    for index = 0, containers:size() - 1 do
        local tool = containers:get(index):getFirstTag(ItemTag.WRITE)
        if tool ~= nil then
            return tool
        end
    end

    return nil

end

function Menu.OnFillInventoryObjectContextMenu(player_num, context, items)

    local option = context:getOptionFromName(getText("IGUI_TranscribeIntoJournal"))
    if option == nil then
        return
    end

    if option.param2 ~= nil then
        return
    end

    -- other reasons (asleep, illiterate...) stay blocked
    if option.toolTip == nil or option.toolTip.description ~= getText("Tooltip_Map_CantWrite") then
        return
    end

    local tool = Menu.FindNearbyWritingTool(getSpecificPlayer(player_num))
    if tool == nil then
        return
    end

    option.param2       = tool
    option.notAvailable = false
    option.toolTip      = nil

end

Events.OnFillInventoryObjectContextMenu.Add(Menu.OnFillInventoryObjectContextMenu)
