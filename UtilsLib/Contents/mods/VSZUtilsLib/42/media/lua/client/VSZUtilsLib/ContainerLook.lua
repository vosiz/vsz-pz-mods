require "Definitions/ContainerButtonIcons"

VSZUtilsLib = VSZUtilsLib or {}

local ContainerLook = {}
VSZUtilsLib.ContainerLook = ContainerLook

local DEFAULT_ICON = "media/ui/Container_Shelf.png"

local icon_cache = {}

-- First non-empty key in the parent's mod data
local function ReadKeys(container, keys)

    if keys == nil then
        return nil
    end

    local parent = container:getParent()
    if parent == nil or not parent:hasModData() then
        return nil
    end

    local mod_data = parent:getModData()

    for index, key in ipairs(keys) do
        local value = mod_data[key]
        if value ~= nil and value ~= "" then
            return value
        end
    end

    return nil

end

function ContainerLook.GetName(container, keys)

    local name = ReadKeys(container, keys)
    if name ~= nil then
        return tostring(name)
    end

    if container:getCustomName() ~= nil then
        return container:getCustomName()
    end

    local title = getTextOrNull("IGUI_ContainerTitle_" .. container:getType())
    if title == nil then
        title = getTextOrNull("IGUI_ContainerTitle_" .. container:getDisplayType())
    end

    if title == nil then
        title = container:getType()
    end

    return title

end

local function LooksLikeItemType(name)

    return string.find(name, ".", 1, true) ~= nil and string.find(name, "/", 1, true) == nil

end

-- Accepts an item type or a texture name
function ContainerLook.TextureFromName(name)

    if name == nil then
        return nil
    end

    local cached = icon_cache[name]
    if cached ~= nil then
        if cached == false then
            return nil
        end
        return cached
    end

    local texture = nil

    if LooksLikeItemType(name) then
        local item = instanceItem(name)
        if item ~= nil then
            texture = item:getTexture()
        end
    end

    if texture == nil then
        texture = getTexture(name)
    end

    -- false remembers a miss, so a bad name is not looked up every frame
    if texture == nil then
        icon_cache[name] = false
    else
        icon_cache[name] = texture
    end

    return texture

end

-- Name that TextureFromName turns back into the icon
function ContainerLook.GetIconName(container, keys)

    local name = ReadKeys(container, keys)
    if name ~= nil and ContainerLook.TextureFromName(tostring(name)) ~= nil then
        return tostring(name)
    end

    local texture = ContainerButtonIcons[container:getType()]
    if texture ~= nil then
        return texture:getName()
    end

    return DEFAULT_ICON

end

function ContainerLook.GetIcon(container, keys)

    return ContainerLook.TextureFromName(ContainerLook.GetIconName(container, keys))

end

-- Color { r, g, b, a } or nil
function ContainerLook.GetColor(container, keys)

    local color = ReadKeys(container, keys)
    if type(color) ~= "table" or color.r == nil or color.g == nil or color.b == nil then
        return nil
    end

    return color

end
