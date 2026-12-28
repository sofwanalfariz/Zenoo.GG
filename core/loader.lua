local Z = ...
local Players = game:GetService("Players")
local Loader = {}

-- ctx:EachCharacter(fn(char, maid)): karakter sekarang dan tiap respawn
local function eachCharacter(ctx, fn)
    local maid, current = ctx.Maid, nil
    local player = Players.LocalPlayer
    local function run(char)
        if current then current:Destroy() end
        current = maid:Sub()
        local mine = current
        task.spawn(function()
            local ok, err = xpcall(fn, debug.traceback, char, mine)
            if not ok then ctx.Logger.Error(ctx.Name, err) end
        end)
    end
    maid:GiveTask(player.CharacterAdded:Connect(run))
    if player.Character then run(player.Character) end
end

local function makeCtx(name)
    return {
        Name = name, State = Z.State, Maid = Z.RootMaid:Sub(),
        Logger = Z.Logger, Notify = Z.UI.Notify, EachCharacter = eachCharacter,
    }
end

local function anyMatch(placeIds, gameIds)
    return table.find(placeIds or {}, game.PlaceId) ~= nil or table.find(gameIds or {}, game.GameId) ~= nil
end

local function wrongGame(mod)
    local restricted = #(mod.PlaceIds or {}) + #(mod.GameIds or {}) > 0
    return restricted and not anyMatch(mod.PlaceIds, mod.GameIds)
end

local function compile(source, name)
    return assert(loadstring(source, "=" .. name))
end

local function asModule(result, entry)
    if type(result) == "function" then
        return { Elements = { { Type = "Button", Title = entry.name, Callback = result } } }
    end
    assert(type(result) == "table", "modul harus return table atau function")
    return result
end

local function gameName()
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
    end)
    return ok and info.Name or tostring(game.PlaceId)
end

-- tiap builder mengembalikan modul, atau nil kalau bukan untuk game ini
local builders = {}

function builders.universal(entry)
    local mod = asModule(compile(Z.Fetch(entry.path), entry.path)(), entry)
    if wrongGame(mod) then return nil end
    return mod
end

function builders.games(entry)
    local ids = entry.ids or {}
    local listed = anyMatch(ids, ids)
    if #ids > 0 and not listed then return nil end -- tidak diunduh sama sekali
    local mod = asModule(compile(Z.Fetch(entry.path), entry.path)(), entry)
    if not listed and not anyMatch(mod.PlaceIds, mod.GameIds) then return nil end
    mod.Tab = mod.Tab or ("Game: " .. (mod.GameName or gameName()))
    return mod
end

function builders.external(entry)
    local source = Z.Fetch(entry.path):gsub("^\239\187\191", ""):match("^%s*(.-)%s*$")
    local url = source:match("^(https?://%S+)$")
    local run
    if url then
        run = function() compile(game:HttpGet(url), entry.name)() end
    else
        local chunk = compile(source, entry.path) -- hanya compile, belum dijalankan
        -- shortcut: modul standar dikenali dari `return {` di awal baris + field Elements
        if ("\n" .. source):find("\nreturn%s*{") and source:find("Elements%s*=") then
            local mod = asModule(chunk(), entry)
            if wrongGame(mod) then return nil end
            mod.Tab = mod.Tab or "External Scripts"
            return mod
        end
        run = chunk
    end
    return {
        Tab = "External Scripts",
        Elements = { {
            Type = "Button", Section = entry.group or "Loaded Scripts", Title = entry.name,
            Callback = function(ctx)
                ctx.Notify(entry.name, "Memuat...")
                run()
                ctx.Notify(entry.name, "Selesai dijalankan")
            end,
        } },
    }
end

local function fail(entry, err)
    Z.State.Failed += 1
    Z.Logger.Error(entry.path, err)
end

local function render(mod, ctx)
    if mod.Init then mod.Init(ctx) end
    local tab = Z.UI.GetOrCreateTab(mod.Tab or "Misc", mod.TabIcon)
    for _, def in ipairs(mod.Elements or {}) do
        Z.UI.AddElement(Z.UI.GetOrCreateSection(tab, def.Section), def, ctx, ctx.Name)
    end
end

function Loader.LoadAll(manifest)
    local queue = {}
    -- shortcut: unduh satu per satu, paralelkan kalau modul sudah puluhan
    for _, category in ipairs({ "universal", "games", "external" }) do
        for _, entry in ipairs(manifest[category] or {}) do
            if Z.RootMaid.Dead then return end
            local ok, mod = xpcall(builders[category], debug.traceback, entry)
            if not ok then
                fail(entry, mod)
            elseif mod == nil then
                Z.Logger.Info(entry.path, "dilewati: beda game")
            elseif mod.Enabled ~= false then
                table.insert(queue, { mod = mod, entry = entry, category = category })
            end
        end
    end

    table.sort(queue, function(a, b)
        local x, y = a.mod.Order or 100, b.mod.Order or 100
        if x ~= y then return x < y end
        return a.entry.path < b.entry.path
    end)

    for _, item in ipairs(queue) do
        if Z.RootMaid.Dead then return end
        local ctx = makeCtx(item.mod.Name or item.entry.name)
        local ok, err = xpcall(render, debug.traceback, item.mod, ctx)
        if ok then
            Z.State.Loaded[item.category] += 1
            table.insert(Z.State.Modules, ctx.Name)
        else
            ctx.Maid:Destroy()
            fail(item.entry, err)
        end
    end
end

function Loader.SystemTabs()
    local UI = Z.UI
    local ctx = makeCtx("_system")
    local function add(tab, section, def)
        return UI.AddElement(UI.GetOrCreateSection(tab, section), def, ctx, "_system")
    end

    local settings = UI.GetOrCreateTab("Settings", "settings")
    add(settings, "Modul", { Type = "Button", Title = "Hot-Reload Modules",
        Desc = "Unduh ulang dari GitHub tanpa rejoin", Callback = function() Z.App.Reload() end })
    add(settings, "Modul", { Type = "Button", Title = "Unload UI",
        Desc = "Matikan semua fitur dan tutup UI", Callback = function() task.spawn(Z.App.Destroy) end })
    add(settings, "Config", { Type = "Button", Title = "Save Config Now", Callback = function()
        UI.Notify("Config", Z.Config.Save() and "Tersimpan" or "Gagal menyimpan")
    end })
    add(settings, "Config", { Type = "Button", Title = "Reset Config", Callback = function()
        Z.Config.Reset()
        Z.App.Reload()
    end })

    local diag = UI.GetOrCreateTab("Diagnostics", "activity")
    local summary = add(diag, "Status", { Type = "Paragraph", Title = "Modul termuat" })
    local errors = add(diag, "Status", { Type = "Paragraph", Title = "Error terakhir" })
    local function refresh()
        local s = Z.State
        summary:SetDesc(string.format("Universal %d | Game-Specific %d | External %d | Gagal %d | build %s",
            s.Loaded.universal, s.Loaded.games, s.Loaded.external, s.Failed, tostring(s.BuildId)))
        local list = Z.Logger.Recent(5)
        errors:SetDesc(#list > 0 and table.concat(list, "\n") or "Tidak ada error")
    end
    Z.Logger.OnChange = refresh
    refresh()
    add(diag, "Status", { Type = "Button", Title = "Copy Error Log", Callback = function()
        if UI.Copy(UI.GetOrCreateSection(diag, "Status"), Z.Logger.FormatReport()) then
            UI.Notify("Diagnostics", "Log disalin")
        end
    end })
end

return Loader
