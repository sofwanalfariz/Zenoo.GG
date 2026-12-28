local RunService = game:GetService("RunService")

return {
    Name = "Noclip",
    Tab = "Movement",
    Order = 20,
    Elements = {
        {
            Type = "Toggle", Section = "Karakter", Title = "Noclip",
            Desc = "Tembus dinding",
            Callback = function(on, ctx)
                if not on then return end
                ctx:EachCharacter(function(char, maid)
                    local parts, changed = {}, {}
                    local function add(obj)
                        if obj:IsA("BasePart") then parts[obj] = true end
                    end
                    for _, obj in ipairs(char:GetDescendants()) do
                        add(obj)
                    end
                    maid:GiveTask(char.DescendantAdded:Connect(add))
                    maid:GiveTask(char.DescendantRemoving:Connect(function(obj)
                        -- tool yang di-unequip harus dapat collision-nya lagi
                        if changed[obj] then obj.CanCollide = true end
                        parts[obj], changed[obj] = nil, nil
                    end))
                    -- Stepped jalan sebelum simulasi fisika
                    maid:GiveTask(RunService.Stepped:Connect(function()
                        for part in pairs(parts) do
                            if part.CanCollide then
                                changed[part] = true
                                part.CanCollide = false
                            end
                        end
                    end))
                    maid:GiveTask(function()
                        for part in pairs(changed) do
                            part.CanCollide = true
                        end
                    end)
                end)
            end,
        },
    },
}
