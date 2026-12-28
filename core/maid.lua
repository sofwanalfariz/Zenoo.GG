local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({ Tasks = {}, Dead = false }, Maid)
end

local function clean(job)
    pcall(function()
        local kind = typeof(job)
        if kind == "RBXScriptConnection" then
            job:Disconnect()
        elseif kind == "Instance" then
            job:Destroy()
        elseif kind == "function" then
            job()
        elseif kind == "thread" then
            if job ~= coroutine.running() then task.cancel(job) end
        elseif job.Destroy then
            job:Destroy()
        elseif job.Disconnect then
            job:Disconnect()
        end
    end)
end

-- Maid yang sudah Destroy langsung membersihkan task yang datang terlambat (setelah yield)
function Maid:GiveTask(job)
    if job == nil then return nil end
    if self.Dead then
        clean(job)
    else
        table.insert(self.Tasks, job)
    end
    return job
end

function Maid:Sub()
    return self:GiveTask(Maid.new())
end

-- urutan FIFO: daftarkan koneksi dulu, baru fungsi restore
function Maid:DoCleaning()
    local tasks = self.Tasks
    self.Tasks = {}
    for _, job in ipairs(tasks) do
        clean(job)
    end
end

function Maid:Destroy()
    self.Dead = true
    self:DoCleaning()
end

return Maid
