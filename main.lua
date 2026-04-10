-- LOAD UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--------------------------------------------------
-- 📦 จุด
--------------------------------------------------
local farmPoints = {
    CFrame.new(584.401245,2.81524086,595.514954),
    CFrame.new(577.878235,2.81524086,586.535767),
    CFrame.new(570.847717,2.81524086,595.100098),
    CFrame.new(557.259155,2.81524086,595.144714)
}

local sellPos = CFrame.new(578.476624,2.42187476,565.714111)

--------------------------------------------------
-- ⚙️ ค่า
--------------------------------------------------
local farming = false
local lockEnabled = false
local espEnabled = false
local rainbow = false
local antiKillEnabled = false

local FOV = 120
local pullStrength = 0.75

local delayTime = 0.2
local holdTime = 1.1

local drawings = {}
local safe = false

--------------------------------------------------
-- 🛡️ กันโดนยิง
--------------------------------------------------
local function goSafe(root)
    root.CFrame = root.CFrame + Vector3.new(0,120,0)
end

task.spawn(function()
    while true do
        task.wait(0.1)

        if farming and antiKillEnabled then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then

                local hum = char.Humanoid
                local root = char.HumanoidRootPart

                if hum.Health < hum.MaxHealth then
                    safe = true
                    goSafe(root)

                    repeat task.wait(0.5)
                    until hum.Health >= hum.MaxHealth or not farming

                    safe = false
                end
            end
        end
    end
end)

--------------------------------------------------
-- 🔄 Respawn
--------------------------------------------------
local function getCharacter()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    while not char:FindFirstChild("HumanoidRootPart") do
        char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        task.wait()
    end
    return char
end

--------------------------------------------------
-- 🎯 ล็อกหัว
--------------------------------------------------
RunService.RenderStepped:Connect(function()
    if not lockEnabled then return end

    local closest = nil
    local shortest = FOV

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer
        and plr.Team ~= LocalPlayer.Team
        and plr.Character
        and plr.Character:FindFirstChild("Head") then

            local pos, vis = Camera:WorldToViewportPoint(plr.Character.Head.Position)
            if vis then
                local dist = (Vector2.new(pos.X,pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude

                if dist < shortest then
                    shortest = dist
                    closest = plr
                end
            end
        end
    end

    if closest and closest.Character then
        local head = closest.Character:FindFirstChild("Head")
        if head then
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.new(Camera.CFrame.Position, head.Position),
                pullStrength
            )
        end
    end
end)

--------------------------------------------------
-- 🟦 ESP
--------------------------------------------------
RunService.RenderStepped:Connect(function()
    local hue = (tick()*0.2)%1

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then

            if espEnabled and Drawing then
                if not drawings[plr] then
                    local line = Drawing.new("Line")
                    line.Thickness = 2
                    drawings[plr] = line
                end

                local char = plr.Character
                local line = drawings[plr]

                if char and char:FindFirstChild("HumanoidRootPart") then
                    local pos, vis = Camera:WorldToViewportPoint(char.HumanoidRootPart.Position)

                    if vis then
                        line.Visible = true
                        line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                        line.To = Vector2.new(pos.X,pos.Y)

                        if rainbow then
                            line.Color = Color3.fromHSV(hue,1,1)
                        else
                            line.Color = Color3.fromRGB(0,255,255)
                        end
                    else
                        line.Visible = false
                    end
                end

            else
                if drawings[plr] then
                    drawings[plr]:Remove()
                    drawings[plr] = nil
                end
            end
        end
    end
end)

--------------------------------------------------
-- ⭕ FOV
--------------------------------------------------
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = true
FOVCircle.Thickness = 2
FOVCircle.Filled = false

RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Radius = FOV
end)

--------------------------------------------------
-- 🤖 ฟาร์ม
--------------------------------------------------
local function holdE()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(holdTime)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end

task.spawn(function()
    while true do
        if farming then

            local char = getCharacter()
            local root = char:FindFirstChild("HumanoidRootPart")

            if root then
                for i = 1,10 do
                    if not farming then break end
                    if safe then repeat task.wait() until not safe end

                    local pos = farmPoints[(i-1)%#farmPoints+1]
                    root.CFrame = pos
                    task.wait(delayTime)
                    holdE()
                end

                for i = 1,10 do
                    if not farming then break end
                    if safe then repeat task.wait() until not safe end

                    root.CFrame = sellPos
                    task.wait(delayTime)
                    holdE()
                end
            end
        end
        task.wait(0.1)
    end
end)

--------------------------------------------------
-- 🎮 UI (ครบเหมือนเดิม)
--------------------------------------------------
local Window = Rayfield:CreateWindow({
    Name = "Reczssa324",
})

local Tab = Window:CreateTab("เมนู")

local label = Tab:CreateLabel("FOV: 120 | Power: 75%")

Tab:CreateButton({
    Name = "➕ FOV",
    Callback = function()
        FOV = math.clamp(FOV + 10,50,300)
        label:Set("FOV: "..FOV.." | Power: "..math.floor(pullStrength*100).."%")
    end
})

Tab:CreateButton({
    Name = "➖ FOV",
    Callback = function()
        FOV = math.clamp(FOV - 10,50,300)
        label:Set("FOV: "..FOV.." | Power: "..math.floor(pullStrength*100).."%")
    end
})

Tab:CreateButton({
    Name = "➕ แรงดูด",
    Callback = function()
        pullStrength = math.clamp(pullStrength + 0.05,0.1,1)
        label:Set("FOV: "..FOV.." | Power: "..math.floor(pullStrength*100).."%")
    end
})

Tab:CreateButton({
    Name = "➖ แรงดูด",
    Callback = function()
        pullStrength = math.clamp(pullStrength - 0.05,0.1,1)
        label:Set("FOV: "..FOV.." | Power: "..math.floor(pullStrength*100).."%")
    end
})

Tab:CreateToggle({
    Name = "🤖 ฟาร์ม",
    Callback = function(v) farming = v end
})

Tab:CreateToggle({
    Name = "🎯 ล็อกหัว",
    Callback = function(v) lockEnabled = v end
})

Tab:CreateToggle({
    Name = "🟦 ESP",
    Callback = function(v) espEnabled = v end
})

Tab:CreateToggle({
    Name = "🌈 เรนโบว์",
    Callback = function(v) rainbow = v end
})

Tab:CreateToggle({
    Name = "🛡️ กันโดนยิง",
    Callback = function(v) antiKillEnabled = v end
})
Tab:CreateButton({
    Name = "🛑 หยุดทั้งหมด",
    Callback = function()
        farming = false
        lockEnabled = false
        espEnabled = false
        rainbow = false
        antiKillEnabled = false
        safe = false

        -- ลบเส้น ESP
        for _,v in pairs(drawings) do
            v:Remove()
        end
        drawings = {}

        -- ลบ FOV
        if FOVCircle then
            FOVCircle:Remove()
        end

        print("หยุดทั้งหมดแล้ว")
    end
})
