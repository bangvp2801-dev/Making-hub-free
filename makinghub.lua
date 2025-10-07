loadstring(game:HttpGet(("https://raw.githubusercontent.com/daucobonhi/Ui-Redz-V2/refs/heads/main/UiREDzV2.lua")))()

       local Window = MakeWindow({
         Hub = {
         Title = "roba hub",
         Animation = "Youtube: yes mod"
         },
        Key = {
        KeySystem = false,
        Title = "Key System",
        Description = "",
        KeyLink = "",
        Keys = {"1234"},
        Notifi = {
        Notifications = true,
        CorrectKey = "Running the Script...",
       Incorrectkey = "The key is incorrect",
       CopyKeyLink = "Copied to Clipboard"
      }
    }
  })

       MinimizeButton({
       Image = "http://www.roblox.com/asset/?id=95067142891700",
       Size = {50, 50},
       Color = Color3.fromRGB(10, 10, 10),
       Corner = true,
       Stroke = false,
       StrokeColor = Color3.fromRGB(255, 0, 0)
      })
      
------ Tab
     local Tab1 = MakeTab({Name = "farm"})

Tab1:AddButton({
    Name = "Auto Farm",
    Callback = function()
        print("Auto Farm started!")
        -- getgenv().AutoFarmLevel = true
--- Auto Level / Auto Farm template
-- Chạy trên executor (Synapse/other). Sửa phần TODO để phù hợp game.

getgenv().AutoFarmEnabled = false
getgenv().TargetLevel = 50 -- mặc định, có thể đổi từ UI

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- ========== CONFIG: chỉnh theo game ==========
-- Folder chứa NPC/quái trong workspace (ví dụ: "Monsters", "Enemies", ...)
local ENEMY_FOLDER = workspace:WaitForChild("Enemies") -- TODO: đổi tên nếu game khác

-- Cách lấy level của người chơi (nhiều game lưu ở: Player.Data.Level, leaderstats, v.v.)
local function getPlayerLevel()
    -- TODO: sửa theo game. ví dụ:
    -- local root = LocalPlayer:FindFirstChild("Data") or LocalPlayer:FindFirstChild("leaderstats")
    -- return root and root:FindFirstChild("Level") and root.Level.Value or 1
    local leader = LocalPlayer:FindFirstChild("leaderstats")
    if leader and leader:FindFirstChild("Level") then
        return leader.Level.Value
    end
    -- fallback
    return 1
end

-- Cách lấy level của quái (nhiều NPC có property "Level" hoặc "lvl")
local function getEnemyLevel(enemy)
    if not enemy then return math.huge end
    if enemy:FindFirstChild("Level") and enemy.Level.Value then
        return enemy.Level.Value
    elseif enemy:FindFirstChild("lvl") and enemy.lvl.Value then
        return enemy.lvl.Value
    end
    -- nếu không biết, coi là low-level
    return 1
end

-- Cách tấn công: mặc định sẽ cố gắng equip tool và Activate()
local function attackEnemy(enemy)
    if not enemy or not enemy.Parent then return end
    -- 1) Try using equipped tool
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local tool = Character:FindFirstChildOfClass("Tool") or (backpack and backpack:FindFirstChildOfClass("Tool"))
    if tool then
        -- equip if in backpack
        if tool.Parent == backpack then
            Humanoid:EquipTool(tool)
            task.wait(0.1)
        end
        -- try to activate a few times
        for i=1,6 do
            -- Tool:Activate() may work for some games
            pcall(function() tool:Activate() end)
            task.wait(0.15)
        end
        return
    end

    -- 2) If there's a ClickDetector on an enemy hitbox
    local hitbox = enemy:FindFirstChildWhichIsA("BasePart") or enemy:FindFirstChild("HumanoidRootPart")
    if hitbox then
        for i=1,6 do
            pcall(function()
                -- simulate touch (works in some exploit environments)
                firetouchinterest(hitbox, Character:FindFirstChild("HumanoidRootPart"), 0)
                firetouchinterest(hitbox, Character:FindFirstChild("HumanoidRootPart"), 1)
            end)
            task.wait(0.12)
        end
        return
    end

    -- 3) Game uses RemoteEvent for attack (common). You must find and replace the name below.
    -- local rem = game.ReplicatedStorage:FindFirstChild("AttackRemote") -- TODO: đổi tên remote
    -- if rem and rem.FireServer then pcall(function() rem:FireServer(enemy) end) end
end

-- Tìm quái gần nhất phù hợp với target level
local function findNearestEnemy(maxEnemyLevel)
    local best, bestDist = nil, math.huge
    for _, enemy in pairs(ENEMY_FOLDER:GetChildren()) do
        if enemy and enemy:FindFirstChild("HumanoidRootPart") then
            local eLevel = getEnemyLevel(enemy)
            if eLevel <= maxEnemyLevel then
                local d = (HRP.Position - enemy.HumanoidRootPart.Position).Magnitude
                if d < bestDist then
                    best = enemy
                    bestDist = d
                end
            end
        end
    end
    return best
end

-- Di chuyển/teleport tới quái (đi thẳng bằng CFrame)
local function gotoEnemy(enemy)
    if not enemy or not enemy:FindFirstChild("HumanoidRootPart") then return end
    -- đặt offset để không đứng chạm vào chân quái
    local offset = CFrame.new(0, 0, 6)
    pcall(function()
        HRP.CFrame = enemy.HumanoidRootPart.CFrame * offset
    end)
end

-- Main farm loop
spawn(function()
    while true do
        if getgenv().AutoFarmEnabled then
            local curLevel = getPlayerLevel()
            if curLevel >= getgenv().TargetLevel then
                getgenv().AutoFarmEnabled = false
                warn("Reached target level:", curLevel)
                break
            end

            local enemy = findNearestEnemy(getgenv().TargetLevel)
            if enemy then
                gotoEnemy(enemy)
                -- attack for a short window
                local t0 = tick()
                while tick() - t0 < 2.5 and getgenv().AutoFarmEnabled do
                    attackEnemy(enemy)
                    task.wait(0.15)
                    -- if enemy died, break
                    if not enemy.Parent then break end
                end
            else
                -- no suitable enemy found: wait and retry
                task.wait(1)
            end
        else
            task.wait(0.25)
        end
    end
end)

-- ======= SIMPLE UI (ScreenGui) =======
local function createUI()
    local screen = Instance.new("ScreenGui")
    screen.Name = "AutoFarmUI"
    screen.ResetOnSpawn = false
    screen.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame", screen)
    frame.Size = UDim2.new(0, 240, 0, 110)
    frame.Position = UDim2.new(0, 10, 0.4, 0)
    frame.BackgroundTransparency = 0.15
    frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    frame.BorderSizePixel = 0
    frame.Visible = true
    frame.Name = "MainFrame"

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, 0, 0, 28)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Auto Farm (Level)"
    title.TextScaled = true
    title.TextColor3 = Color3.new(1,1,1)

    local targetBox = Instance.new("TextBox", frame)
    targetBox.Size = UDim2.new(0.6, -10, 0, 28)
    targetBox.Position = UDim2.new(0, 10, 0, 36)
    targetBox.PlaceholderText = tostring(getgenv().TargetLevel)
    targetBox.Text = ""
    targetBox.ClearTextOnFocus = false

    local startBtn = Instance.new("TextButton", frame)
    startBtn.Size = UDim2.new(0.35, -10, 0, 28)
    startBtn.Position = UDim2.new(0.62, 0, 0, 36)
    startBtn.Text = "Start"
    startBtn.MouseButton1Click:Connect(function()
        local val = tonumber(targetBox.Text)
        if val and val > getPlayerLevel() then
            getgenv().TargetLevel = val
        end
        getgenv().AutoFarmEnabled = true
    end)

    local stopBtn = Instance.new("TextButton", frame)
    stopBtn.Size = UDim2.new(0.47, -10, 0, 28)
    stopBtn.Position = UDim2.new(0, 10, 0, 72)
    stopBtn.Text = "Stop"
    stopBtn.MouseButton1Click:Connect(function()
        getgenv().AutoFarmEnabled = false
    end)

    local status = Instance.new("TextLabel", frame)
    status.Name = "Status"
    status.Size = UDim2.new(0.47, -10, 0, 28)
    status.Position = UDim2.new(0.53, 0, 0, 72)
    status.Text = "Off"
    status.TextScaled = true
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.new(1,1,1)

    -- Update status label
    spawn(function()
        while true do
            status.Text = getgenv().AutoFarmEnabled and ("On - Target: "..tostring(getgenv().TargetLevel)) or "Off"
            task.wait(0.4)
        end
    end)
end

-- create UI if not exists
pcall(createUI)

print("AutoFarm template loaded. Edit ENEMY_FOLDER, getPlayerLevel and attackEnemy as needed.")
