-- DRAGON | ฟังก์ชันบิน (Dummy UI)

-- Load UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/x2zu/OPEN-SOURCE-UI-ROBLOX/refs/heads/main/X2ZU%20UI%20ROBLOX%20OPEN%20SOURCE/DummyUi-leak-by-x2zu/fetching-main/Tools/Framework.luau"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

--------------------------------------------------
-- ระบบบิน
--------------------------------------------------
local Fly = {
    Enabled = false,
    Speed = 50,
}

local bv, bg, flyConn
local up, down = 0, 0

-- Space = ขึ้น, LeftShift = ลง (PC)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space then
        up = 1
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        down = 1
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then
        up = 0
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        down = 0
    end
end)

local function StopFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
    end
end

local function StartFly()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    StopFly()

    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp

    bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 9e4
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp

    hum.PlatformStand = true

    flyConn = RunService.RenderStepped:Connect(function()
        if not hrp.Parent or not bv or not bg then
            StopFly()
            return
        end

        local cf = workspace.CurrentCamera.CFrame
        local md = hum.MoveDirection -- ใช้ได้ทั้ง WASD และจอยมือถือ

        local flatLook = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        local flatRight = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
        if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end
        if flatRight.Magnitude > 0 then flatRight = flatRight.Unit end

        local forward = md:Dot(flatLook)
        local side = md:Dot(flatRight)

        -- เดินหน้า = บินไปทางที่กล้องมอง (มองขึ้น = บินขึ้น)
        local dir = cf.LookVector * forward + cf.RightVector * side + Vector3.new(0, up - down, 0)
        if dir.Magnitude > 1 then
            dir = dir.Unit
        end

        bv.Velocity = dir * Fly.Speed
        bg.CFrame = cf
    end)
end

-- เกิดใหม่แล้วบินต่อถ้ายังเปิดอยู่
LP.CharacterAdded:Connect(function(char)
    StopFly()
    if Fly.Enabled then
        char:WaitForChild("HumanoidRootPart")
        task.wait(0.5)
        StartFly()
    end
end)

--------------------------------------------------
-- UI
--------------------------------------------------
local Window = Library:Window({
    Title = "DRAGON",
    Desc = "DRAGON Hub",
    Icon = 105059922903197,
    Theme = "Dark",
    Config = {
        Keybind = Enum.KeyCode.LeftControl,
        Size = UDim2.new(0, 500, 0, 400)
    },
    CloseUIButton = {
        Enabled = true,
        Text = "DRAGON"
    }
})

local MainTab = Window:Tab({Title = "Main", Icon = "star"}) do
    MainTab:Section({Title = "การเคลื่อนที่"})

    MainTab:Toggle({
        Title = "บิน",
        Desc = "Space = ขึ้น | Shift = ลง | มือถือ: มองขึ้น/ลงแล้วเดินหน้า",
        Value = false,
        Callback = function(v)
            Fly.Enabled = v
            if v then
                StartFly()
            else
                StopFly()
            end
        end
    })

    MainTab:Slider({
        Title = "ความเร็วบิน",
        Min = 10,
        Max = 300,
        Rounding = 0,
        Value = 50,
        Callback = function(val)
            Fly.Speed = val
        end
    })
end

Window:Notify({
    Title = "DRAGON",
    Desc = "โหลดเสร็จแล้ว!",
    Time = 3
})
