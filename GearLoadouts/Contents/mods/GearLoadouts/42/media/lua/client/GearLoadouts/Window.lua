require "ISUI/ISCollapsableWindow"
require "ISUI/ISScrollingListBox"
require "ISUI/ISButton"
require "ISUI/ISModalDialog"
require "GearLoadouts/Storage"
require "GearLoadouts/NameDialog"

local Storage    = GearLoadouts.Storage
local NameDialog = GearLoadouts.NameDialog

local WIDTH          = 320
local HEIGHT         = 340
local PADDING        = 10
local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)
local BUTTON_HEIGHT  = FONT_HGT_SMALL + 6

local Window = ISCollapsableWindow:derive("GearLoadouts_Window")
GearLoadouts.Window = Window

-- Only one window at a time
Window.instance = nil

function Window.Open(player)

    if Window.instance ~= nil then
        Window.instance:close()
    end

    local x = (getCore():getScreenWidth() - WIDTH) / 2
    local y = (getCore():getScreenHeight() - HEIGHT) / 2

    local window = Window:new(x, y, player)
    window:initialise()
    window:addToUIManager()
    window:Refresh(nil)

    Window.instance = window

end

function Window:new(x, y, player)

    local window = ISCollapsableWindow.new(self, x, y, WIDTH, HEIGHT)
    window.player    = player
    window.title     = getText("IGUI_GearLoadouts_Title")
    window.resizable = false

    return window

end

function Window:AddButton(index, count, text, on_click)

    local width = (self.width - PADDING * (count + 1)) / count
    local x     = PADDING + (index - 1) * (width + PADDING)
    local y     = self.height - PADDING - BUTTON_HEIGHT

    local button = ISButton:new(x, y, width, BUTTON_HEIGHT, text, self, on_click)
    button:initialise()
    button:instantiate()
    self:addChild(button)

    return button

end

function Window:createChildren()

    ISCollapsableWindow.createChildren(self)

    local top         = self:titleBarHeight() + PADDING
    local list_height = self.height - top - PADDING * 2 - BUTTON_HEIGHT

    self.list = ISScrollingListBox:new(PADDING, top, self.width - PADDING * 2, list_height)
    self.list:initialise()
    self.list:instantiate()
    self.list.font       = UIFont.Small
    self.list.fontHgt    = FONT_HGT_SMALL
    self.list.itemheight = FONT_HGT_SMALL + 8
    self.list.drawBorder = true
    self:addChild(self.list)

    self.rename_button = self:AddButton(1, 3, getText("IGUI_GearLoadouts_Rename"), Window.OnRename)
    self.copy_button   = self:AddButton(2, 3, getText("IGUI_GearLoadouts_Copy"), Window.OnCopy)
    self.delete_button = self:AddButton(3, 3, getText("IGUI_GearLoadouts_Delete"), Window.OnDelete)
    self.delete_button:enableCancelColor()

end

function Window:Refresh(select_name)

    self.list:clear()

    for index, loadout in ipairs(Storage.List(self.player)) do
        self.list:addItem(loadout.name, loadout)

        if loadout.name == select_name then
            self.list.selected = index
        end
    end

end

function Window:Selected()

    local row = self.list.items[self.list.selected]
    if row == nil then
        return nil
    end

    return row.item

end

function Window:prerender()

    ISCollapsableWindow.prerender(self)

    local has_selection = self:Selected() ~= nil

    self.rename_button:setEnable(has_selection)
    self.copy_button:setEnable(has_selection)
    self.delete_button:setEnable(has_selection)

end

function Window:close()

    ISCollapsableWindow.close(self)
    self:removeFromUIManager()

    if Window.instance == self then
        Window.instance = nil
    end

end

function Window.OnRenamed(window, player, name, source)

    Storage.Rename(player, source, name)
    window:Refresh(name)

end

function Window:OnRename()

    local loadout = self:Selected()
    if loadout == nil then
        return
    end

    local request = {}
    request.player    = self.player
    request.title     = getText("IGUI_GearLoadouts_RenameTo")
    request.text      = loadout.name
    request.own_name  = loadout.name
    request.source    = loadout.name
    request.target    = self
    request.on_accept = Window.OnRenamed

    NameDialog.Open(request)

end

function Window.OnCopied(window, player, name, source)

    Storage.Copy(player, source, name)
    window:Refresh(name)

end

function Window:OnCopy()

    local loadout = self:Selected()
    if loadout == nil then
        return
    end

    local request = {}
    request.player    = self.player
    request.title     = getText("IGUI_GearLoadouts_CopyAs")
    request.text      = getText("IGUI_GearLoadouts_CopyName", loadout.name)
    request.own_name  = nil
    request.source    = loadout.name
    request.target    = self
    request.on_accept = Window.OnCopied

    NameDialog.Open(request)

end

function Window.OnDeleteConfirmed(window, button, name)

    if button.internal ~= "YES" then
        return
    end

    Storage.Remove(window.player, name)
    window:Refresh(nil)

end

function Window:OnDelete()

    local loadout = self:Selected()
    if loadout == nil then
        return
    end

    local text  = getText("IGUI_GearLoadouts_ConfirmDelete", loadout.name)
    local modal = ISModalDialog:new(0, 0, 300, 150, text, true, self, Window.OnDeleteConfirmed, self.player:getPlayerNum(), loadout.name)
    modal:initialise()
    modal:addToUIManager()

end
