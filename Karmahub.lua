-- Karma Hub - MM2 Aimbot + ESP
-- Ключ: lol2
-- Исполнять через Delta Executor

local key = "lol2" -- ключ доступа
local userInput = ""
print("Введите ключ:")
userInput = io.read() -- для Delta используется read() или специальный ввод
if userInput ~= key then
    print("Неверный ключ. Доступ запрещён.")
    return
end
print("Ключ принят. Karma Hub загружается...")

-- Глобальные настройки
local aimbotEnabled = true
local espEnabled = true
local aimbotSmoothness = 5 -- чувствительность
local espColor = Color3.new(1, 0, 0) -- красный для врагов

-- Получение сервисов
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Функция поиска ближайшего врага с оружием
local function GetClosestEnemy()
    local closest = nil
    local minDist = math.huge
    local mousePos = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local char = player.Character
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local screenPos, onScreen = Camera:WorldToScreenPoint(root.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < minDist then
                        minDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

-- Aimbot (автонаведение на голову)
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = GetClosestEnemy()
        if target and target.Character then
            local head = target.Character:FindFirstChild("Head")
            if head then
                local vector, onScreen = Camera:WorldToScreenPoint(head.Position)
                if onScreen then
                    local mouse = game:GetService("UserInputService")
                    local delta = Vector2.new(vector.X - mouse.MouseX, vector.Y - mouse.MouseY) / aimbotSmoothness
                    mouse.MouseX = mouse.MouseX + delta.X
                    mouse.MouseY = mouse.MouseY + delta.Y
                end
            end
        end
    end
end)

-- ESP (подсветка через BillBoardGui)
local function CreateESP(player)
    if not espEnabled then return end
    if player == LocalPlayer then return end

    local char = player.Character
    if not char then return end

    local espGui = Instance.new("BillboardGui")
    espGui.Name = "KarmaESP"
    espGui.Size = UDim2.new(0, 200, 0, 50)
    espGui.AlwaysOnTop = true
    espGui.StudsOffset = Vector3.new(0, 2.5, 0)
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = player.Name
    textLabel.TextColor3 = espColor
    textLabel.TextStrokeTransparency = 0
    textLabel.TextSize = 18
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.Parent = espGui

    espGui.Parent = char

    -- Обновление при изменении персонажа
    player.CharacterAdded:Connect(function(newChar)
        wait(0.5)
        if espEnabled then
            local newEsp = espGui:Clone()
            newEsp.Parent = newChar
        end
    end)
end

-- Подключение ESP ко всем игрокам
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESP(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5)
        CreateESP(player)
    end)
end)

-- Тогглы (можно вызвать в консоли)
_G.KarmaHub = {
    ToggleAimbot = function(state)
        aimbotEnabled = state
        print("Aimbot: " .. tostring(state))
    end,
    ToggleESP = function(state)
        espEnabled = state
        print("ESP: " .. tostring(state))
    end,
    SetSmooth = function(val)
        aimbotSmoothness = val
        print("Smooth: " .. tostring(val))
    end
}

print("Karma Hub загружена. Команды: _G.KarmaHub:ToggleAimbot(true/false) и т.д.")
