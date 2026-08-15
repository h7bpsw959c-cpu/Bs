-- ============================================
-- سكربت Aim Assist مع قائمة تحكم
-- الحقوق محفوظة: tik.l64
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ============ الإعدادات ============
local aimAssistEnabled = false -- يبدأ مقفل
local aimAssistFOV = 300 -- مدى التصويب بالبكسل
local aimAssistStrength = 0.5 -- قوة السحب (0.1 = ضعيف، 1 = قوي)
local menuKey = Enum.KeyCode.LeftControl -- زر فتح القائمة
-- ==================================

-- ============ إنشاء القائمة ============
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimAssistMenu"
screenGui.Parent = player:WaitForChild("PlayerGui")

-- الخلفية الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 250, 0, 200)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

-- زوايا دائرية
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- العنوان
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "🎯 Aim Assist - tik.l64"
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- زر التفعيل
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.8, 0, 0, 50)
toggleButton.Position = UDim2.new(0.1, 0, 0.3, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Text = "❌ معطل"
toggleButton.TextScaled = true
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = mainFrame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = toggleButton

-- زر زيادة القوة
local strengthUpButton = Instance.new("TextButton")
strengthUpButton.Size = UDim2.new(0.35, 0, 0, 40)
strengthUpButton.Position = UDim2.new(0.1, 0, 0.6, 0)
strengthUpButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
strengthUpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
strengthUpButton.Text = "قوة +"
strengthUpButton.TextScaled = true
strengthUpButton.Font = Enum.Font.GothamBold
strengthUpButton.Parent = mainFrame

local strengthUpCorner = Instance.new("UICorner")
strengthUpCorner.CornerRadius = UDim.new(0, 6)
strengthUpCorner.Parent = strengthUpButton

-- زر تقليل القوة
local strengthDownButton = Instance.new("TextButton")
strengthDownButton.Size = UDim2.new(0.35, 0, 0, 40)
strengthDownButton.Position = UDim2.new(0.55, 0, 0.6, 0)
strengthDownButton.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
strengthDownButton.TextColor3 = Color3.fromRGB(255, 255, 255)
strengthDownButton.Text = "قوة -"
strengthDownButton.TextScaled = true
strengthDownButton.Font = Enum.Font.GothamBold
strengthDownButton.Parent = mainFrame

local strengthDownCorner = Instance.new("UICorner")
strengthDownCorner.CornerRadius = UDim.new(0, 6)
strengthDownCorner.Parent = strengthDownButton

-- عرض القوة الحالية
local strengthLabel = Instance.new("TextLabel")
strengthLabel.Size = UDim2.new(1, 0, 0, 30)
strengthLabel.Position = UDim2.new(0, 0, 0.82, 0)
strengthLabel.BackgroundTransparency = 1
strengthLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
strengthLabel.Text = "القوة: 0.5"
strengthLabel.TextScaled = true
strengthLabel.Font = Enum.Font.Gotham
strengthLabel.Parent = mainFrame

-- ============ وظائف القائمة ============
local function updateButton()
    if aimAssistEnabled then
        toggleButton.Text = "✅ مفعل"
        toggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        toggleButton.Text = "❌ معطل"
        toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end

toggleButton.MouseButton1Click:Connect(function()
    aimAssistEnabled = not aimAssistEnabled
    updateButton()
end)

strengthUpButton.MouseButton1Click:Connect(function()
    aimAssistStrength = math.min(1, aimAssistStrength + 0.1)
    strengthLabel.Text = "القوة: " .. string.format("%.1f", aimAssistStrength)
end)

strengthDownButton.MouseButton1Click:Connect(function()
    aimAssistStrength = math.max(0.1, aimAssistStrength - 0.1)
    strengthLabel.Text = "القوة: " .. string.format("%.1f", aimAssistStrength)
end)

-- فتح وإغلاق القائمة
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == menuKey then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- ============ نظام Aim Assist ============
local function getClosestEnemy()
    local closest = nil
    local shortestDistance = aimAssistFOV
    
    local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    for _, target in pairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local head = target.Character:FindFirstChild("Head")
            local humanoid = target.Character:FindFirstChild("Humanoid")
            
            if head and humanoid and humanoid.Health > 0 then
                local screenPos, onScreen = camera:WorldToScreenPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closest = head
                    end
                end
            end
        end
    end
    
    return closest
end

-- ============ التحديث المستمر ============
RunService.RenderStepped:Connect(function()
    if aimAssistEnabled then
        local target = getClosestEnemy()
        
        if target then
            local newCFrame = CFrame.new(camera.CFrame.Position, target.Position)
            camera.CFrame = camera.CFrame:Lerp(newCFrame, aimAssistStrength)
        end
    end
end)

-- ============ إشعار ============
local notification = Instance.new("TextLabel")
notification.Size = UDim2.new(0, 300, 0, 40)
notification.Position = UDim2.new(0.5, -150, 0, 20)
notification.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
notification.BackgroundTransparency = 0.3
notification.TextColor3 = Color3.fromRGB(255, 255, 255)
notification.Text = "🎯 Aim Assist جاهز | اضغط LeftCtrl لفتح القائمة"
notification.TextScaled = true
notification.Font = Enum.Font.GothamBold
notification.Parent = screenGui

local notifCorner = Instance.new("UICorner")
notifCorner.CornerRadius = UDim.new(0, 8)
notifCorner.Parent = notification

wait(5)
notification:Destroy()

print("✅ تم تشغيل Aim Assist مع القائمة - الحقوق: tik.l64")
