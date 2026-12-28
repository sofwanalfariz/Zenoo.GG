local Z = ...

-- WindUI v1.6.66 dikunci ke commit. Ikonnya tetap diambil WindUI dari branch main repo Footagesus/Icons.
local WINDUI_URL = "https://raw.githubusercontent.com/Footagesus/WindUI/d2c9bac5f96f997418d680d19cb759892542e492/dist/main.lua"
local WindUI = assert(loadstring(game:HttpGet(WINDUI_URL), "=WindUI"))()

local UI = {}
local window, copyBox
local tabs = {}

function UI.Notify(title, content, duration)
    pcall(function()
        WindUI:Notify({ Title = title, Content = content, Duration = duration or 3 })
    end)
end

function UI.CreateWindow(opts)
    window = assert(WindUI:CreateWindow({
        Title = opts.Title,
        Author = string.format("GameId %d | PlaceId %d", game.GameId, game.PlaceId),
        Folder = "Zenoo.GG",
        Size = UDim2.fromOffset(580, 460),
        Theme = "Dark",
        Transparent = true, -- tampilan kaca
        Acrylic = true,     -- blur, butuh Graphics Quality tinggi
    }), "WindUI gagal membuat window")
    window:OnDestroy(opts.OnClose)
    return window
end

function UI.GetOrCreateTab(name, icon)
    local tab = tabs[name]
    if not tab then
        tab = { Raw = window:Tab({ Title = name, Icon = icon or "sliders-horizontal" }), Sections = {} }
        tabs[name] = tab
    end
    return tab
end

function UI.GetOrCreateSection(tab, name)
    if not name then return tab.Raw end
    if not tab.Sections[name] then
        local ok, section = pcall(function()
            return tab.Raw:Section({ Title = name, Opened = true })
        end)
        tab.Sections[name] = ok and section or tab.Raw
    end
    return tab.Sections[name]
end

function UI.AddElement(container, def, ctx, moduleName)
    local kind = def.Type
    local key = moduleName .. "/" .. tostring(def.Title)
    local saved = Z.Config.Get(key)
    local maid = ctx.Maid:Sub()
    local ready = false
    local element

    local function fire(value)
        if kind == "Toggle" then
            maid:Destroy() -- tiap ganti status, task toggle sebelumnya dibersihkan
            maid = ctx.Maid:Sub()
        end
        if not def.Callback then return end
        local elementCtx = setmetatable({ Maid = maid }, { __index = ctx })
        local ok, err
        if kind == "Button" then
            ok, err = xpcall(def.Callback, debug.traceback, elementCtx)
        else
            ok, err = xpcall(def.Callback, debug.traceback, value, elementCtx)
        end
        if not ok then
            Z.Logger.Error(moduleName, err)
            UI.Notify("Error: " .. moduleName, "Lihat tab Diagnostics", 4)
        end
    end

    local function changed(value)
        if not ready then return end -- WindUI bisa memanggil callback saat elemen dibuat
        Z.Config.Set(key, value)
        fire(value)
    end

    if kind == "Toggle" then
        local value = saved
        if value == nil then value = def.Default == true end
        element = container:Toggle({ Title = def.Title, Desc = def.Desc, Value = value, Callback = changed })
        ready = true
        if value then fire(value) end
    elseif kind == "Slider" then
        local value = math.clamp(tonumber(saved) or def.Default or def.Min, def.Min, def.Max)
        local title = def.Title
        if def.Suffix and def.Suffix ~= "" then title = title .. " (" .. def.Suffix .. ")" end
        element = container:Slider({
            Title = title, Desc = def.Desc, Step = def.Step or 1,
            Value = { Min = def.Min, Max = def.Max, Default = value },
            Callback = function(v) changed(tonumber(v)) end,
        })
        ready = true
        if saved ~= nil then fire(value) end
    elseif kind == "Button" then
        element = container:Button({ Title = def.Title, Desc = def.Desc, Callback = function() fire() end })
    elseif kind == "Dropdown" then
        local value = saved
        if value == nil then value = def.Default end
        if def.Multi then
            local keep = {}
            for _, v in ipairs(type(value) == "table" and value or {}) do
                if table.find(def.Options, v) then table.insert(keep, v) end
            end
            value = keep
        elseif not table.find(def.Options, value) then
            value = def.Default
        end
        element = container:Dropdown({
            Title = def.Title, Desc = def.Desc, Values = def.Options, Value = value,
            Multi = def.Multi == true, AllowNone = def.Multi == true or value == nil,
            Callback = changed,
        })
        ready = true
        if saved ~= nil then fire(value) end
    elseif kind == "Input" then
        local value = saved
        if value == nil then value = def.Default or "" end
        element = container:Input({
            Title = def.Title, Desc = def.Desc, Placeholder = def.Placeholder, Value = tostring(value),
            Callback = function(text)
                if def.Numeric then text = tonumber(text) end
                if text ~= nil then changed(text) end
            end,
        })
        ready = true
        if saved ~= nil then fire(value) end
    elseif kind == "Keybind" then
        local default = def.Default
        if typeof(default) == "EnumItem" then default = default.Name end
        element = container:Keybind({ Title = def.Title, Desc = def.Desc, Value = saved or default or "F", Callback = changed })
        ready = true
        Z.Config.Watch(key, function() return element.Value end)
    elseif kind == "Label" or kind == "Paragraph" then
        element = container:Paragraph({ Title = def.Title, Desc = def.Content or def.Desc or "" })
    else
        error("Type elemen tidak dikenal: " .. tostring(kind))
    end
    return element
end

-- true kalau masuk clipboard, false kalau ditampilkan di TextBox
function UI.Copy(container, text)
    if setclipboard and pcall(setclipboard, text) then return true end
    copyBox = copyBox or container:Input({ Title = "Salin manual", Type = "Textarea" })
    copyBox:Set(text)
    return false
end

function UI.Destroy()
    local old = window
    window, copyBox, tabs = nil, nil, {}
    if old then pcall(function() old:Destroy() end) end
end

return UI
