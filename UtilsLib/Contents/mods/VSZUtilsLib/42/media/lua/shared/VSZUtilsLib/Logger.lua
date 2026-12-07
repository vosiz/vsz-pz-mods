VSZUtilsLib = VSZUtilsLib or {}

local Logger = {}
Logger.__index = Logger
VSZUtilsLib.Logger = Logger

function Logger.New(mod_id)

    local logger = {}
    logger.prefix = string.format("[%s] ", mod_id)

    setmetatable(logger, Logger)
    return logger

end

function Logger:Info(message)

    print(self.prefix .. message)

end

function Logger:Error(message)

    print(self.prefix .. "ERROR: " .. message)

end
