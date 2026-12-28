local Logger = { Entries = {} }

local function add(level, source, message)
    table.insert(Logger.Entries, {
        time = os.date("%H:%M:%S"), level = level,
        source = tostring(source), message = tostring(message),
    })
    if #Logger.Entries > 200 then table.remove(Logger.Entries, 1) end
    if level ~= "INFO" then
        warn(string.format("[Zenoo] %s %s: %s", level, tostring(source), tostring(message)))
    end
    if Logger.OnChange then pcall(Logger.OnChange) end
end

function Logger.Info(source, message) add("INFO", source, message) end
function Logger.Warn(source, message) add("WARN", source, message) end
function Logger.Error(source, message) add("ERROR", source, message) end

function Logger.Recent(count)
    local list = {}
    for i = #Logger.Entries, 1, -1 do
        local e = Logger.Entries[i]
        if e.level == "ERROR" then
            table.insert(list, e.source .. ": " .. (e.message:match("[^\n]*")))
            if #list == count then break end
        end
    end
    return list
end

function Logger.FormatReport()
    local lines = { string.format("Zenoo.GG | PlaceId %d | GameId %d", game.PlaceId, game.GameId) }
    for _, e in ipairs(Logger.Entries) do
        if e.level ~= "INFO" then
            table.insert(lines, string.format("[%s] %s %s: %s", e.time, e.level, e.source, e.message))
        end
    end
    if #lines == 1 then table.insert(lines, "Tidak ada error") end
    return table.concat(lines, "\n")
end

return Logger
