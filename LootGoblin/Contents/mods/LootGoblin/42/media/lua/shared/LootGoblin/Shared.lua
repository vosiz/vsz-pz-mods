LootGoblin = LootGoblin or {}

LootGoblin.MODULE = "LootGoblin"

-- Single player: one owner for all characters
function LootGoblin.OwnerName(player)

    if isServer() or isClient() then
        return player:getUsername()
    end

    return "local"

end

-- Tapes and titled books: type + content
function LootGoblin.ItemKey(item)

    local key = item:getFullType()

    -- the index is stored on the item itself, server and client agree on it
    if item:isRecordedMedia() then
        return string.format("%s|%d", key, item:getRecordedMediaIndex())
    end

    if item:hasModData() then
        local title = item:getModData().literatureTitle
        if title ~= nil then
            return string.format("%s|%s", key, tostring(title))
        end
    end

    return key

end
