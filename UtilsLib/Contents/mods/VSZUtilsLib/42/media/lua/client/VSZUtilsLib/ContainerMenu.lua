require "ISUI/ISInventoryPage"
require "ISUI/ISContextMenu"
require "VSZUtilsLib/Logger"

VSZUtilsLib = VSZUtilsLib or {}

-- Kept across a Lua reload, so the hook never wraps itself
local ContainerMenu = VSZUtilsLib.ContainerMenu or {}
VSZUtilsLib.ContainerMenu = ContainerMenu

local log = VSZUtilsLib.Logger.New("VSZUtilsLib")

ContainerMenu.handlers = ContainerMenu.handlers or {}

ContainerMenu.vanilla_right_click = ContainerMenu.vanilla_right_click or ISInventoryPage.onBackpackRightMouseDown

function ContainerMenu.Register(id, handler)

    for index, entry in ipairs(ContainerMenu.handlers) do
        if entry.id == id then
            entry.handler = handler
            return
        end
    end

    local entry = {}
    entry.id      = id
    entry.handler = handler

    table.insert(ContainerMenu.handlers, entry)

end

-- Self is the container button
function ContainerMenu.OnRightMouseDown(self, x, y)

    ContainerMenu.vanilla_right_click(self, x, y)

    if #ContainerMenu.handlers == 0 then
        return
    end

    local page = self.parent.parent
    if page == nil or self.inventory == nil then
        return
    end

    -- vanilla shows no menu when it had nothing to offer
    local context = getPlayerContextMenu(page.player)
    if context == nil or context.numOptions <= 1 then
        context = ISContextMenu.get(page.player, getMouseX(), getMouseY())
    end

    for index, entry in ipairs(ContainerMenu.handlers) do
        local ok, exc = pcall(entry.handler, context, page, self)
        if not ok then
            log:Error(string.format("container menu '%s' failed: %s", entry.id, tostring(exc)))
        end
    end

end

ISInventoryPage.onBackpackRightMouseDown = ContainerMenu.OnRightMouseDown
