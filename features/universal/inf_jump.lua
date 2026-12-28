local UserInputService = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer

return {
    Name = "Infinite Jump",
    Tab = "Movement",
    Order = 30,
    Elements = {
        {
            Type = "Toggle", Section = "Karakter", Title = "Infinite Jump",
            Desc = "Lompat lagi di udara",
            Callback = function(on, ctx)
                if not on then return end
                ctx.Maid:GiveTask(UserInputService.JumpRequest:Connect(function()
                    local char = player.Character
                    local hum = char and char:FindFirstChild("Humanoid")
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end))
            end,
        },
    },
}
