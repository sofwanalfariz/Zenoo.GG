local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local clockTime = 12
local LOOK = {
    Brightness = 2,
    Ambient = Color3.fromRGB(70, 70, 70),
    OutdoorAmbient = Color3.fromRGB(128, 128, 128),
    FogEnd = 100000,
    FogColor = Color3.fromRGB(192, 192, 192),
    GlobalShadows = true,
}

local function same(a, b)
    if type(a) == "number" and type(b) == "number" then
        return math.abs(a - b) < 0.01 -- readback float bukan perubahan dari game
    end
    return a == b
end

return {
    Name = "Day Lock",
    Tab = "Visual",
    TabIcon = "sun",
    Order = 50,
    Elements = {
        {
            Type = "Slider", Section = "Waktu", Title = "Jam",
            Min = 0, Max = 24, Default = 12, Step = 1,
            Callback = function(value) clockTime = value end,
        },
        {
            Type = "Toggle", Section = "Waktu", Title = "Day Lock",
            Desc = "Kunci waktu dan pencahayaan di sisi client",
            Callback = function(on, ctx)
                if not on then return end
                local original, mine = {}, {}
                local function force(obj, prop, value)
                    local current = obj[prop]
                    if same(current, value) then return end
                    original[obj] = original[obj] or {}
                    mine[obj] = mine[obj] or {}
                    -- simpan hanya nilai dari game, bukan nilai yang kita tulis sendiri
                    if not same(current, mine[obj][prop]) then original[obj][prop] = current end
                    mine[obj][prop] = value
                    obj[prop] = value
                end
                local function apply()
                    force(Lighting, "ClockTime", clockTime)
                    for prop, value in pairs(LOOK) do
                        force(Lighting, prop, value)
                    end
                    for _, child in ipairs(Lighting:GetChildren()) do
                        if child:IsA("Sky") then force(child, "StarCount", 0) end
                    end
                end
                apply()
                ctx.Maid:GiveTask(RunService.RenderStepped:Connect(apply))
                ctx.Maid:GiveTask(function()
                    for obj, props in pairs(original) do
                        for prop, value in pairs(props) do
                            obj[prop] = value
                        end
                    end
                end)
            end,
        },
    },
}
