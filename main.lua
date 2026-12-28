-- Zenoo.GG entry point
local REPO_OWNER, REPO_NAME, BRANCH = "Sofwanalfariz", "Zenoo.GG", "main"
local KEY = "__MODULAR_UI_INSTANCE"
local env = (getgenv and getgenv()) or _G

if env[KEY] then
    pcall(env[KEY].Destroy)
    task.wait(0.5)
end

local app = { Dead = false }
local Z = { App = app }
env[KEY] = app

local function fetchRaw(path)
    path = path:gsub("[^%w%-%._~/]", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
    return game:HttpGet(string.format("https://raw.githubusercontent.com/%s/%s/%s/%s?v=%d",
        REPO_OWNER, REPO_NAME, BRANCH, path, os.time()))
end
Z.Fetch = fetchRaw

function app.Destroy()
    if app.Dead then return end
    app.Dead = true
    if Z.Config then pcall(Z.Config.Close) end
    if Z.RootMaid then Z.RootMaid:Destroy() end
    if Z.UI then pcall(Z.UI.Destroy) end
    if env[KEY] == app then env[KEY] = nil end
end

function app.Reload()
    task.spawn(function()
        -- unduh dulu baru bongkar, supaya gagal jaringan tidak mematikan UI lama
        local ok, chunk = pcall(function()
            return assert(loadstring(fetchRaw("main.lua"), "=main.lua"))
        end)
        if not ok then
            Z.Logger.Error("main.lua", chunk)
            return
        end
        app.Destroy()
        task.wait(0.5)
        chunk()
    end)
end

local ok, err = xpcall(function()
    local manifest = game:GetService("HttpService"):JSONDecode(fetchRaw("manifest.json"))
    local modules = {
        { "Maid", "maid" }, { "Logger", "logger" }, { "State", "state" },
        { "Config", "config" }, { "UI", "ui_adapter" }, { "Loader", "loader" },
    }
    for _, item in ipairs(modules) do
        local path = "core/" .. item[2] .. ".lua"
        Z[item[1]] = assert(loadstring(fetchRaw(path), "=" .. path))(Z)
    end
    if app.Dead then return end
    Z.RootMaid = Z.Maid.new()
    Z.State.BuildId = manifest.build_id
    Z.Config.Load()
    Z.UI.CreateWindow({ Title = "Zenoo.GG", OnClose = app.Destroy })
    Z.Loader.LoadAll(manifest)
    if not app.Dead then Z.Loader.SystemTabs() end
end, debug.traceback)

if not ok then
    warn("[Zenoo] gagal start: " .. tostring(err))
    app.Destroy()
end
