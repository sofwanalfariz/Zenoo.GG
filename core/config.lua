local Z = ...
local HttpService = game:GetService("HttpService")
local env = (getgenv and getgenv()) or _G

local FOLDER = "Zenoo.GG"
local PATH = FOLDER .. "/config_" .. tostring(game.GameId) .. ".json"
local hasFiles = writefile and readfile and isfile and isfolder and makefolder

local Config = {}
local data, watchers, loaded, pending = {}, {}, false, false

function Config.Load()
    data = env.ZenooMemoryConfig or {} -- fallback memori, bertahan saat hot-reload
    if hasFiles then
        local ok, result = pcall(function()
            if isfile(PATH) then return HttpService:JSONDecode(readfile(PATH)) end
            return nil
        end)
        if ok and type(result) == "table" then
            data = result
        elseif not ok then
            Z.Logger.Warn("config", result)
        end
    end
    loaded = true
end

function Config.Get(key)
    return data[key]
end

-- untuk nilai yang bisa berubah tanpa callback (rebind Keybind)
function Config.Watch(key, getter)
    watchers[key] = getter
end

function Config.Save()
    if not loaded then return false end -- jangan timpa file sebelum sempat dibaca
    for key, get in pairs(watchers) do
        data[key] = get()
    end
    env.ZenooMemoryConfig = data
    if hasFiles then
        local ok, err = pcall(function()
            if not isfolder(FOLDER) then makefolder(FOLDER) end
            writefile(PATH, HttpService:JSONEncode(data))
        end)
        if not ok then
            Z.Logger.Warn("config", err)
            return false
        end
    end
    return true
end

function Config.Set(key, value)
    data[key] = value
    if not pending then
        pending = true
        task.delay(1, function()
            pending = false
            Config.Save()
        end)
    end
end

function Config.Reset()
    data, watchers = {}, {}
    return Config.Save()
end

function Config.Close()
    Config.Save()
    loaded = false
end

return Config
