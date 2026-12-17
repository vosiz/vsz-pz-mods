require "ISUI/ISCraftingUI"
require "Skill Recovery Journal Action"

if SkillRecoveryJournalAction == nil then
    return
end

VSZJournalReturn = VSZJournalReturn or {}

if VSZJournalReturn.OriginalNew == nil then
    VSZJournalReturn.OriginalNew       = SkillRecoveryJournalAction.new
    VSZJournalReturn.OriginalForceStop = SkillRecoveryJournalAction.forceStop
    VSZJournalReturn.OriginalPerform   = SkillRecoveryJournalAction.perform
    VSZJournalReturn.OriginalStop      = SkillRecoveryJournalAction.stop
end

local Returner = {}
VSZJournalReturn.Returner = Returner

function Returner.ReturnItems(action)

    local record = action.journal_return
    if record == nil then
        return
    end

    -- perform and stop can both run for one action
    if record.returned then
        return
    end

    record.returned = true

    if record.journal_container ~= nil then
        ISCraftingUI.ReturnItemToContainer(action.character, record.journal, record.journal_container)
    end

    if record.tool_container ~= nil then
        ISCraftingUI.ReturnItemToContainer(action.character, record.tool, record.tool_container)
    end

end

-- Items still sit in their source containers here
function SkillRecoveryJournalAction:new(character, item, do_reading, writing_tool)

    local action = VSZJournalReturn.OriginalNew(self, character, item, do_reading, writing_tool)

    local record = {}
    record.finished          = false
    record.returned          = false
    record.journal           = item
    record.journal_container = nil
    record.tool              = writing_tool
    record.tool_container    = nil

    if item ~= nil then
        record.journal_container = item:getContainer()
    end

    if writing_tool ~= nil then
        record.tool_container = writing_tool:getContainer()
    end

    action.journal_return = record

    return action

end

-- Only SRJ itself ends the action this way
function SkillRecoveryJournalAction:forceStop()

    if self.journal_return ~= nil then
        self.journal_return.finished = true
    end

    VSZJournalReturn.OriginalForceStop(self)

end

function SkillRecoveryJournalAction:perform()

    VSZJournalReturn.OriginalPerform(self)

    Returner.ReturnItems(self)

end

-- A player cancel keeps the items, like vanilla
function SkillRecoveryJournalAction:stop()

    VSZJournalReturn.OriginalStop(self)

    if self.journal_return ~= nil and self.journal_return.finished then
        Returner.ReturnItems(self)
    end

end
