require "ISUI/ISTextBox"
require "GearLoadouts/Storage"

local NameDialog = {}
GearLoadouts.NameDialog = NameDialog

local Storage = GearLoadouts.Storage

local MAX_NAME_LENGTH = 40
local FONT_HGT_SMALL  = getTextManager():getFontHeight(UIFont.Small)

-- Shows why the name cannot be used
local NameBox = ISTextBox:derive("GearLoadouts_NameBox")

function NameBox:prerender()

    ISTextBox.prerender(self)

    if self.reason ~= nil then
        self:drawTextCentre(self.reason, self:getWidth() / 2, self.entry:getY() - FONT_HGT_SMALL - 4, 1, 0.3, 0.3, 1, UIFont.Small)
    end

end

function NameDialog.Trim(text)

    -- gsub also returns a count, keep only the text
    local trimmed = string.gsub(text, "^%s*(.-)%s*$", "%1")
    return trimmed

end

-- Nil if usable; own_name is the loadout being renamed
function NameDialog.Problem(player, name, own_name)

    if string.len(name) > MAX_NAME_LENGTH then
        return getText("IGUI_GearLoadouts_NameTooLong", MAX_NAME_LENGTH)
    end

    if name ~= own_name and Storage.Find(player, name) ~= nil then
        return getText("IGUI_GearLoadouts_NameTaken", name)
    end

    return nil

end

-- Called every frame, the OK button follows the result
function NameDialog.Validate(modal, text, request)

    local name = NameDialog.Trim(text)

    -- an empty box needs no explanation
    if name == "" then
        modal.reason              = nil
        modal.validateTooltipText = nil
        return false
    end

    modal.reason              = NameDialog.Problem(request.player, name, request.own_name)
    modal.validateTooltipText = modal.reason

    return modal.reason == nil

end

-- First argument is the text box target, unused
function NameDialog.OnClick(target, button, request)

    if button.internal ~= "OK" then
        return
    end

    local name = NameDialog.Trim(button.parent.entry:getText())
    if name == "" or NameDialog.Problem(request.player, name, request.own_name) ~= nil then
        return
    end

    request.on_accept(request.target, request.player, name, request.source)

end

-- request: player, title, text, own_name, source,
-- target, on_accept
function NameDialog.Open(request)

    local modal = NameBox:new(0, 0, 280, 180, request.title, request.text, nil, NameDialog.OnClick, request.player:getPlayerNum(), request)
    modal:setValidateFunction(modal, NameDialog.Validate, request)
    modal:initialise()
    modal:addToUIManager()

end
