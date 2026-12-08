VSZUtilsLib = VSZUtilsLib or {}

local ContainerRef = {}
VSZUtilsLib.ContainerRef = ContainerRef

local ID_KEY = "VSZUtilsLib_RefId"

-- Only containers of objects placed in the world
function ContainerRef.IsWorldContainer(container)

    if container == nil or container:getContainingItem() ~= nil then
        return false
    end

    local parent = container:getParent()
    if parent == nil or parent:getSquare() == nil then
        return false
    end

    if instanceof(parent, "BaseVehicle") or instanceof(parent, "IsoDeadBody") then
        return false
    end

    if instanceof(parent, "IsoGameCharacter") then
        return false
    end

    return container:getType() ~= "floor"

end

local function FindIndex(parent, container)

    for index = 0, parent:getContainerCount() - 1 do
        if parent:getContainerByIndex(index) == container then
            return index
        end
    end

    return nil

end

local function NewId(square)

    local stamp = string.format("%.0f", getTimestampMs())
    return string.format("%d,%d,%d,%s,%d", square:getX(), square:getY(), square:getZ(), stamp, ZombRand(1000000))

end

-- Nil when the object has no id yet and create is false
function ContainerRef.FromContainer(container, create)

    if not ContainerRef.IsWorldContainer(container) then
        return nil
    end

    -- getModData would create an empty table on every object asked
    local parent = container:getParent()
    if not create and not parent:hasModData() then
        return nil
    end

    local index = FindIndex(parent, container)
    if index == nil then
        return nil
    end

    local square   = parent:getSquare()
    local mod_data = parent:getModData()
    local id       = mod_data[ID_KEY]

    if id == nil then
        if not create then
            return nil
        end

        id = NewId(square)
        mod_data[ID_KEY] = id
        parent:transmitModData()
    end

    local ref = {}
    ref.id    = id
    ref.index = index
    ref.x     = square:getX()
    ref.y     = square:getY()
    ref.z     = square:getZ()

    return ref

end

function ContainerRef.Key(ref)

    return string.format("%s#%d", ref.id, ref.index)

end

-- Second result tells if the square is loaded at all
function ContainerRef.Find(ref)

    local square = getCell():getGridSquare(ref.x, ref.y, ref.z)
    if square == nil then
        return nil, false
    end

    local objects = square:getObjects()

    for i = 0, objects:size() - 1 do
        local object = objects:get(i)
        if object:hasModData() and object:getModData()[ID_KEY] == ref.id then
            return object:getContainerByIndex(ref.index), true
        end
    end

    return nil, true

end
