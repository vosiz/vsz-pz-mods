require "VSZUtilsLib/Logger"

VSZUtilsLib = VSZUtilsLib or {}

-- Kept across a Lua reload, so the drawers stay registered
local ContainerButtonOverlay = VSZUtilsLib.ContainerButtonOverlay or {}
VSZUtilsLib.ContainerButtonOverlay = ContainerButtonOverlay

local log = VSZUtilsLib.Logger.New("VSZUtilsLib")

ContainerButtonOverlay.drawers = ContainerButtonOverlay.drawers or {}

function ContainerButtonOverlay.Register(id, draw)

    for index, drawer in ipairs(ContainerButtonOverlay.drawers) do
        if drawer.id == id then
            drawer.draw   = draw
            drawer.failed = false
            return
        end
    end

    local drawer = {}
    drawer.id     = id
    drawer.draw   = draw
    drawer.failed = false

    table.insert(ContainerButtonOverlay.drawers, drawer)

end

-- Self is the button, its original render is kept on it
function ContainerButtonOverlay.RenderButton(self)

    self.vsz_vanilla_render(self)

    if self.inventory == nil then
        return
    end

    for index, drawer in ipairs(ContainerButtonOverlay.drawers) do
        if not drawer.failed then
            local ok, exc = pcall(drawer.draw, self, self.inventory, self.width, self.height)
            if not ok then
                -- runs every frame, so one log line and the drawer stays off
                drawer.failed = true
                local message = "container button overlay '%s' failed and was disabled: %s"
                log:Error(string.format(message, drawer.id, tostring(exc)))
            end
        end
    end

end

-- Buttons are pooled and reused, so each one is wrapped once
function ContainerButtonOverlay.OnRefreshInventoryWindowContainers(page, state)

    if state ~= "end" or page.backpacks == nil then
        return
    end

    for index, button in ipairs(page.backpacks) do
        if button.vsz_vanilla_render == nil then
            button.vsz_vanilla_render = button.render
            button.render = ContainerButtonOverlay.RenderButton
        end
    end

end

Events.OnRefreshInventoryWindowContainers.Add(ContainerButtonOverlay.OnRefreshInventoryWindowContainers)
