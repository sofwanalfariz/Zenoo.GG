local VirtualUser = game:GetService("VirtualUser")
local player = game:GetService("Players").LocalPlayer

return {
    Name = "Anti AFK",
    Tab = "Utility",
    TabIcon = "shield",
    Order = 40,
    Elements = {
        {
            Type = "Toggle", Section = "Sesi", Title = "Anti AFK", Default = true,
            Desc = "Cegah kick karena idle",
            Callback = function(on, ctx)
                if not on then return end
                local last = 0
                ctx.Maid:GiveTask(player.Idled:Connect(function()
                    if os.clock() - last < 3 then return end
                    last = os.clock()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end))
            end,
        },
    },
}
