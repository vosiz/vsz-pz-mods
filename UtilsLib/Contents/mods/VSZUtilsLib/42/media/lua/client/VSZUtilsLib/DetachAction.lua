require "TimedActions/ISDetachItemHotbar"

VSZUtilsLib = VSZUtilsLib or {}

-- Picks the slot animation vanilla waits for
local DetachAction = ISDetachItemHotbar:derive("VSZUtilsLib_DetachAction")
VSZUtilsLib.DetachAction = DetachAction

function DetachAction:start()

    -- set here, not when queued, several detaches may wait in the queue
    if self.hotbar ~= nil then
        self.hotbar:setAttachAnim(self.item)
    end

    ISDetachItemHotbar.start(self)

end
