local speed = 100
local humanoid -- terisi hanya selama toggle ON

return {
    Name = "WalkSpeed",
    Tab = "Movement",
    TabIcon = "footprints",
    Order = 10,
    Elements = {
        {
            Type = "Slider", Section = "WalkSpeed", Title = "Speed",
            Min = 16, Max = 300, Default = 100, Step = 1,
            Callback = function(value)
                speed = value
                if humanoid then humanoid.WalkSpeed = value end
            end,
        },
        {
            Type = "Toggle", Section = "WalkSpeed", Title = "Lock WalkSpeed",
            Desc = "Tahan speed walau game mencoba mengubahnya",
            Callback = function(on, ctx)
                if not on then return end
                ctx:EachCharacter(function(char, maid)
                    local hum = char:WaitForChild("Humanoid", 10)
                    if not hum or maid.Dead then return end
                    local oldSpeed, oldJump = hum.WalkSpeed, hum.AutoJumpEnabled
                    humanoid = hum
                    hum.AutoJumpEnabled = false
                    hum.WalkSpeed = speed
                    maid:GiveTask(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                        if math.abs(hum.WalkSpeed - speed) > 1 then hum.WalkSpeed = speed end
                    end))
                    maid:GiveTask(function()
                        if humanoid == hum then humanoid = nil end
                        hum.WalkSpeed, hum.AutoJumpEnabled = oldSpeed, oldJump
                    end)
                end)
            end,
        },
    },
}
