-- +1 Speed Keyboard Escape - Простая версия для Delta (Планшет)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local root = nil

-- Обновление root
local function getRoot()
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        root = player.Character.HumanoidRootPart
    end
end

player.CharacterAdded:Connect(getRoot)
if player.Character then getRoot() end

local autoEnabled = false
local connection = nil

local function getTrophyValue(obj)
    if not obj then return 0 end
    local gui = obj:FindFirstChildWhichIsA("BillboardGui") or obj:FindFirstChildWhichIsA("SurfaceGui")
    if gui then
        local label = gui:FindFirstChildWhichIsA("TextLabel")
        if label and label.Text then
            return tonumber(label.Text:match("%d+")) or 0
        end
    end
    return tonumber(obj.Name:match("%d+")) or 0
end

local function teleportToMax()
    if not root then getRoot() end
    if not root then return end

    local maxVal = 0
    local best = nil

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local n = obj.Name:lower()
            if n:find("win") or n:find("trophy") or n:find("button") or n:find("finish") then
                local val = getTrophyValue(obj)
                if val > maxVal then
                    maxVal = val
                    best = obj:IsA("BasePart") and obj or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                end
            end
        end
    end

    if best then
        root.CFrame = best.CFrame * CFrame.new(0, 10, 0)
    end
end

-- ==================== GUI ====================
local sg = Instance.new("ScreenGui")
sg.ResetOnSpawn = false
sg.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 140)
frame.Position = UDim2.new(0.5, -130, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 15)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "Max Trophies TP"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.8,0,0,60)
btn.Position = UDim2.new(0.1,0,0.45,0)
btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
btn.Text = "START"
btn.TextColor3 = Color3.new(1,1,1)
btn.TextScaled = true
btn.Font = Enum.Font.GothamBold
btn.Parent = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

-- Draggable
local dragging = false
frame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        local startPos = frame.Position
        local startMouse = i.Position
        local conn
        conn = UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - startMouse
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then
                conn:Disconnect()
                dragging = false
            end
        end)
    end
end)

-- Кнопка
btn.MouseButton1Click:Connect(function()
    autoEnabled = not autoEnabled
    if autoEnabled then
        btn.Text = "STOP"
        btn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        connection = RunService.Heartbeat:Connect(function()
            if autoEnabled then
                pcall(teleportToMax)
            end
        end)
    else
        btn.Text = "START"
        btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        if connection then
            connection:Disconnect()
            connection = nil
        end
    end
end)

print("✅ Простая версия для Delta загружена!")
print("Нажми START и перетаскивай окно пальцем")
