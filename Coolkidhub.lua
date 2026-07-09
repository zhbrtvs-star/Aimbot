-- ================================================
-- ██████  DELTA PROFESSIONAL  ██████
-- Aimbot | ESP | Triggerbot | FOV | LOCK
-- Для шутеров в Роблокс
-- Версия: 3.0 PRO
-- ================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ================================================
-- ⚙️  КОНФИГУРАЦИЯ
-- ================================================
local Config = {
    Aimbot = {
        Enabled = true,
        Lock = false,
        Smoothness = 0.25,
        FOV = 180,
        VisibleCheck = true,
        TeamCheck = false,
        HitPart = "Head"
    },
    ESP = {
        Box = true,
        Name = true,
        Health = true,
        Distance = false,
        Tracer = false,
        Color = Color3.fromRGB(0, 200, 255)
    },
    Triggerbot = {
        Enabled = false,
        Delay = 0.1,
        Whitelist = {"Head", "UpperTorso"}
    },
    Visuals = {
        FOVCircle = true,
        Crosshair = true,
        Glow = false
    }
}

-- ================================================
-- 🎨  UI БИБЛИОТЕКА (Качественный интерфейс)
-- ================================================
local UI = {}

function UI:CreateWindow(title, w, h)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Name = "DeltaProUI"
    
    -- Главное окно с анимацией
    local Frame = Instance.new("Frame")
    Frame.Parent = ScreenGui
    Frame.Size = UDim2.new(0, w or 380, 0, h or 520)
    Frame.Position = UDim2.new(0.5, -w/2 or -190, 0.5, -h/2 or -260)
    Frame.BackgroundColor3 = Color3.fromRGB(8, 12, 30)
    Frame.BackgroundTransparency = 0.1
    Frame.BorderSizePixel = 0
    
    -- Стекло-эффект
    local Glass = Instance.new("Frame")
    Glass.Parent = Frame
    Glass.Size = UDim2.new(1, 0, 1, 0)
    Glass.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Glass.BackgroundTransparency = 0.92
    Glass.BorderSizePixel = 0
    
    -- Градиентный бордер
    local Border = Instance.new("Frame")
    Border.Parent = Frame
    Border.Size = UDim2.new(1, 2, 1, 2)
    Border.Position = UDim2.new(0, -1, 0, -1)
    Border.BackgroundTransparency = 1
    Border.BorderSizePixel = 2
    Border.BorderColor3 = Color3.fromRGB(0, 180, 255)
    
    -- Скругление
    local Corner = Instance.new("UICorner")
    Corner.Parent = Frame
    Corner.CornerRadius = UDim.new(0, 16)
    
    -- Тень
    local Shadow = Instance.new("ImageLabel")
    Shadow.Parent = Frame
    Shadow.Size = UDim2.new(1, 20, 1, 20)
    Shadow.Position = UDim2.new(0, -10, 0, -10)
    Shadow.BackgroundTransparency = 1
    Shadow.Image = "rbxassetid://1316044009"
    Shadow.ImageColor3 = Color3.fromRGB(0, 100, 255)
    Shadow.ImageTransparency = 0.7
    Shadow.ZIndex = 0
    
    -- Заголовок
    local Title = Instance.new("TextLabel")
    Title.Parent = Frame
    Title.Size = UDim2.new(1, 0, 0, 50)
    Title.BackgroundTransparency = 1
    Title.Text = "  ⚡ " .. title
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 22
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.TextYAlignment = Enum.TextYAlignment.Center
    
    -- Линия под заголовком
    local Line = Instance.new("Frame")
    Line.Parent = Frame
    Line.Size = UDim2.new(0.9, 0, 0, 2)
    Line.Position = UDim2.new(0.05, 0, 0, 50)
    Line.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
    Line.BackgroundTransparency = 0.5
    
    -- Контейнер для контента
    local Content = Instance.new("Frame")
    Content.Parent = Frame
    Content.Size = UDim2.new(1, -20, 1, -70)
    Content.Position = UDim2.new(0, 10, 0, 60)
    Content.BackgroundTransparency = 1
    
    -- Анимация появления
    local Tween = TweenService:Create(Frame, 
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = UDim2.new(0.5, -w/2 or -190, 0.5, -h/2 or -260), BackgroundTransparency = 0.1}
    )
    Frame.Position = UDim2.new(0.5, -w/2 or -190, 0.5, -h/2 or -300)
    Frame.BackgroundTransparency = 1
    Tween:Play()
    
    -- Перетаскивание
    local drag = {active = false, startPos = nil, startMouse = nil}
    Title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag.active = true
            drag.startMouse = input.Position
            drag.startPos = Frame.Position
        end
    end)
    Title.InputChanged:Connect(function(input)
        if drag.active and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - drag.startMouse
            Frame.Position = UDim2.new(
                drag.startPos.X.Scale,
                drag.startPos.X.Offset + delta.X,
                drag.startPos.Y.Scale,
                drag.startPos.Y.Offset + delta.Y
            )
        end
    end)
    Title.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag.active = false
        end
    end)
    
    return {
        Frame = Frame,
        Content = Content,
        ScreenGui = ScreenGui
    }
end

function UI:CreateToggle(parent, label, setting, yPos)
    local Button = Instance.new("TextButton")
    Button.Parent = parent
    Button.Size = UDim2.new(1, 0, 0, 40)
    Button.Position = UDim2.new(0, 0, 0, yPos or 0)
    Button.BackgroundColor3 = Color3.fromRGB(20, 30, 60)
    Button.BackgroundTransparency = 0.6
    Button.Text = "  " .. label
    Button.TextColor3 = Color3.fromRGB(200, 210, 255)
    Button.TextSize = 16
    Button.Font = Enum.Font.Gotham
    Button.TextXAlignment = Enum.TextXAlignment.Left
    Button.BorderSizePixel = 0
    
    -- Скругление
    local Corner = Instance.new("UICorner")
    Corner.Parent = Button
    Corner.CornerRadius = UDim.new(0, 8)
    
    -- Индикатор
    local Indicator = Instance.new("Frame")
    Indicator.Parent = Button
    Indicator.Size = UDim2.new(0, 20, 0, 20)
    Indicator.Position = UDim2.new(1, -35, 0.5, -10)
    Indicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    Indicator.BorderSizePixel = 0
    
    local IndCorner = Instance.new("UICorner")
    IndCorner.Parent = Indicator
    IndCorner.CornerRadius = UDim.new(1, 0)
    
    -- Анимация при наведении
    Button.MouseEnter:Connect(function()
        TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
    end)
    Button.MouseLeave:Connect(function()
        TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundTransparency = 0.6}):Play()
    end)
    
    -- Функция обновления состояния
    local function UpdateState(state)
        if state then
            Indicator.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
            Button.TextColor3 = Color3.fromRGB(255, 255, 255)
            TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Back), 
                {Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -37, 0.5, -12)}
            ):Play()
        else
            Indicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            Button.TextColor3 = Color3.fromRGB(200, 210, 255)
            TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Back), 
                {Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(1, -35, 0.5, -10)}
            ):Play()
        end
    end
    
    -- Клик
    Button.MouseButton1Click:Connect(function()
        if type(setting) == "string" then
            local parts = {}
            for part in setting:gmatch("[^%.]+") do
                table.insert(parts, part)
            end
            local current = Config
            for i = 1, #parts - 1 do
                current = current[parts[i]]
            end
            current[parts[#parts]] = not current[parts[#parts]]
            UpdateState(current[parts[#parts]])
        end
    end)
    
    UpdateState(true)
    return Button
end

function UI:CreateSlider(parent, label, setting, min, max, yPos)
    -- Слайдер для плавности, FOV и т.д.
end

-- ================================================
-- 🎯  ОСНОВНАЯ ЛОГИКА AIMBOT
-- ================================================
local Aimbot = {}

function Aimbot:GetClosestPlayer()
    local closest = nil
    local closestDist = Config.Aimbot.FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if Config.Aimbot.TeamCheck and player.Team == LocalPlayer.Team then
                continue
            end
            
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
            if not onScreen then continue end
            
            if Config.Aimbot.VisibleCheck then
                local ray = Ray.new(Camera.CFrame.Position, (player.Character.Head.Position - Camera.CFrame.Position).unit * 1000)
                local hit = workspace:FindPartOnRay(ray, LocalPlayer.Character)
                if hit and not hit:IsDescendantOf(player.Character) then
                    continue
                end
            end
            
            local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
            if dist < closestDist then
                closestDist = dist
                closest = player
            end
        end
    end
    
    return closest
end

function Aimbot:Target(target)
    if not target or not target.Character or not target.Character:FindFirstChild("Head") then
        return
    end
    
    local targetPos = target.Character.Head.Position
    local lookAt = targetPos - Camera.CFrame.Position
    local currentCF = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + Camera.CFrame.LookVector)
    local targetCF = CFrame.new(Camera.CFrame.Position, targetPos)
    
    local smooth = Config.Aimbot.Smoothness
    if Config.Aimbot.Lock then
        smooth = 0.1
    end
    
    local newCF = currentCF:Lerp(targetCF, smooth)
    Camera.CFrame = newCF
end

-- ================================================
-- 👁️  ESP СИСТЕМА
-- ================================================
local ESP = {}

function ESP:DrawBox(player)
    if not player.Character then return end
    
    local root = player.Character:FindFirstChild("HumanoidRootPart")
    local head = player.Character:FindFirstChild("Head")
    if not root or not head then return end
    
    local bottom, _ = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 2, 0))
    local top, _ = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1, 0))
    
    local height = bottom.Y - top.Y
    local width = height * 0.5
    
    local box = Instance.new("Frame")
    box.Parent = LocalPlayer.PlayerGui.DeltaProUI
    box.Size = UDim2.new(0, width, 0, height)
    box.Position = UDim2.new(0, top.X - width/2, 0, top.Y)
    box.BackgroundTransparency = 0.7
    box.BackgroundColor3 = Config.ESP.Color
    box.BorderSizePixel = 2
    box.BorderColor3 = Config.ESP.Color
    
    -- Полоска здоровья
    if Config.ESP.Health then
        local health = player.Character:FindFirstChild("Humanoid")
        if health then
            local hp = Instance.new("Frame")
            hp.Parent = box
            hp.Size = UDim2.new(0, 4, health.Health/100, 0)
            hp.Position = UDim2.new(1, 2, 0, 0)
            hp.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            hp.BorderSizePixel = 0
        end
    end
    
    -- Имя
    if Config.ESP.Name then
        local name = Instance.new("TextLabel")
        name.Parent = box
        name.Size = UDim2.new(1, 0, 0, 20)
        name.Position = UDim2.new(0, 0, 0, -20)
        name.BackgroundTransparency = 1
        name.Text = player.Name
        name.TextColor3 = Color3.fromRGB(255, 255, 255)
        name.TextSize = 12
        name.Font = Enum.Font.GothamBold
        name.TextStrokeTransparency = 0.5
        name.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    end
    
    -- Удаление через 0.1 сек (обновление каждый кадр)
    game:GetService("Debris"):AddItem(box, 0.1)
end

-- ================================================
-- 🔫  TRIGGERBOT
-- ================================================
local Triggerbot = {}

function Triggerbot:Check()
    if not Config.Triggerbot.Enabled then return end
    
    local target = Aimbot:GetClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local pos, onScreen = Camera:WorldToViewportPoint(target.Character.Head.Position)
        if onScreen then
            local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
            if dist < 30 then
                Mouse1Click()
                wait(Config.Triggerbot.Delay)
            end
        end
    end
end

-- ================================================
-- 🎨  FOV КРУГ
-- ================================================
local function DrawFOV()
    if not Config.Visuals.FOVCircle then return end
    
    local fov = Instance.new("Frame")
    fov.Parent = LocalPlayer.PlayerGui
    fov.Size = UDim2.new(0, Config.Aimbot.FOV * 2, 0, Config.Aimbot.FOV * 2)
    fov.Position = UDim2.new(0, Mouse.X - Config.Aimbot.FOV, 0, Mouse.Y - Config.Aimbot.FOV)
    fov.BackgroundTransparency = 1
    fov.BorderSizePixel = 2
    fov.BorderColor3 = Color3.fromRGB(0, 180, 255)
    fov.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
    fov.BackgroundTransparency = 0.95
    fov.ZIndex = 999
    
    local Corner = Instance.new("UICorner")
    Corner.Parent = fov
    Corner.CornerRadius = UDim.new(1, 0)
    
    game:GetService("Debris"):AddItem(fov, 0.1)
end

-- ================================================
-- 🔄  ОСНОВНОЙ ЦИКЛ
-- ================================================
local function OnRenderStep()
    if Config.Aimbot.Enabled then
        local target = Aimbot:GetClosestPlayer()
        if target then
            Aimbot:Target(target)
        end
    end
    
    if Config.ESP.Box then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ESP:DrawBox(player)
            end
        end
    end
    
    if Config.Visuals.FOVCircle then
        DrawFOV()
    end
    
    Triggerbot:Check()
end

-- ================================================
-- 🚀  ЗАПУСК
-- ================================================
local function Initialize()
    -- Создаем UI
    local window = UI:CreateWindow("DELTA PRO", 380, 500)
    
    -- Добавляем кнопки
    local y = 0
    UI:CreateToggle(window.Content, "🎯 Aimbot", "Aimbot.Enabled", y); y = y + 45
    UI:CreateToggle(window.Content, "🔒 Lock Target", "Aimbot.Lock", y); y = y + 45
    UI:CreateToggle(window.Content, "👁️ ESP Box", "ESP.Box", y); y = y + 45
    UI:CreateToggle(window.Content, "📛 ESP Name", "ESP.Name", y); y = y + 45
    UI:CreateToggle(window.Content, "❤️ ESP Health", "ESP.Health", y); y = y + 45
    UI:CreateToggle(window.Content, "🎯 Triggerbot", "Triggerbot.Enabled", y); y = y + 45
    UI:CreateToggle(window.Content, "⭕ FOV Circle", "Visuals.FOVCircle", y); y = y + 45
    
    -- Статус
    local Status = Instance.new("TextLabel")
    Status.Parent = window.Frame
    Status.Size = UDim2.new(1, 0, 0, 30)
    Status.Position = UDim2.new(0, 0, 1, -30)
    Status.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    Status.BackgroundTransparency = 0.8
    Status.Text = "  ✅ SYSTEM READY"
    Status.TextColor3 = Color3.fromRGB(0, 255, 150)
    Status.TextSize = 14
    Status.Font = Enum.Font.GothamBold
    Status.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Запускаем рендер
    RunService.RenderStepped:Connect(OnRenderStep)
    
    print("✅ DELTA PRO загружен!")
end

-- Запускаем
pcall(Initialize)
