-- =============================================
-- Bloxburg Teacher Auto Farm (Xeno / Delta)
-- Стиль Atlas — с GUI и Toggle
-- =============================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local isRunning = false
local speed = 1.2  -- задержка (меньше = быстрее, но рискованнее)

-- === GUI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeacherFarmGUI"
ScreenGui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 300, 0, 200)
Frame.Position = UDim2.new(0.5, -150, 0.5, -100)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Text = "Bloxburg Teacher Farm"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Frame

local Toggle = Instance.new("TextButton")
Toggle.Text = "OFF"
Toggle.Size = UDim2.new(0.9, 0, 0, 50)
Toggle.Position = UDim2.new(0.05, 0, 0.3, 0)
Toggle.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
Toggle.TextColor3 = Color3.new(1,1,1)
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 18
Toggle.Parent = Frame

local Status = Instance.new("TextLabel")
Status.Text = "Статус: Остановлен"
Status.Size = UDim2.new(0.9, 0, 0, 30)
Status.Position = UDim2.new(0.05, 0, 0.65, 0)
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.new(1,1,1)
Status.Font = Enum.Font.Gotham
Status.TextSize = 14
Status.Parent = Frame

-- Рандомизация задержек (анти-детект)
local function rDelay(min, max)
    task.wait(math.random(min * 80, max * 120) / 100)
end

-- Основной цикл ферма
local function TeacherFarm()
    while isRunning and character and character:FindFirstChild("Humanoid") do
        pcall(function()
            -- 1. Teach / Chalkboard (ProximityPrompt)
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and 
                   (obj.ActionText:lower():find("teach") or 
                    obj.ActionText:lower():find("board") or 
                    obj.ActionText:lower():find("lesson")) then
                    fireproximityprompt(obj)
                    rDelay(0.6, 1.2)
                end
            end

            -- 2. Grade Papers / Help Students (PlayerGui кнопки)
            local pgui = player:FindFirstChild("PlayerGui")
            if pgui then
                for _, btn in pairs(pgui:GetDescendants()) do
                    if btn:IsA("TextButton") or btn:IsA("ImageButton") then
                        local text = btn.Text:lower()
                        if text:find("grade") or text:find("help") or text:find("student") or text:find("pass") then
                            firesignal(btn.MouseButton1Click)
                            rDelay(0.7, 1.3)
                        end
                    end
                end
            end

            -- 3. Restroom Pass / Scold Student
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and 
                   (obj.ActionText:lower():find("pass") or obj.ActionText:lower():find("scold") or obj.ActionText:lower():find("student")) then
                    fireproximityprompt(obj)
                    rDelay(0.5, 1.1)
                end
            end

            -- Anti-AFK
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0,0))
        end)

        rDelay(speed * 0.8, speed * 1.6)
        task.wait(0.8)
    end
end-- Toggle
Toggle.MouseButton1Click:Connect(function()
    isRunning = not isRunning
    
    if isRunning then
        Toggle.Text = "ON"
        Toggle.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        Status.Text = "Статус: Работает (Teacher Farm)"
        spawn(TeacherFarm)
    else
        Toggle.Text = "OFF"
        Toggle.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        Status.Text = "Статус: Остановлен"
    end
end)

-- Hotkey (Right Ctrl)
game:GetService("UserInputService").InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightControl then
        Toggle.MouseButton1Click:Fire()
    end
end)

print("✅ Bloxburg Teacher Farm загружен для Xeno!")
print("Нажми кнопку или Right Ctrl для старта")
