-- ============================================================
-- CYBERSHELL  | ULTIMATE EDITION (Modos de Mira + ESP Fix)
-- ============================================================

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Container Seguro
local function getSafeContainer()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local uiContainer = Instance.new("ScreenGui")
uiContainer.Name = "CyberShell" .. tostring(math.random(1000, 9999))
uiContainer.ResetOnSpawn = false
uiContainer.Parent = getSafeContainer()

-- Configurações
local Settings = {
    Enabled = false,
    FOV = 300,
    ShowFOV = true, -- Nova opção: Mostrar/Esconder Círculo
    HitPart = "Head",
    Smoothness = 0.25,
    NoDelay = true, 
    CheckWall = true, 
    
    -- Modos de Mira
    AimMode = "PvP", -- "PvP", "1v1", "1v4"
    
    IgnoredPlayers = {},
    
    AutoShoot = false,
    BaseShootDelay = 0.15,
    
    ESPEnabled = false,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
}

local TargetPart = nil
local lastShootTime = 0

-- ESP Drawing
local ESP = { Drawings = {}, FOVCircle = Drawing.new("Circle") }
ESP.FOVCircle.Visible = false
ESP.FOVCircle.Thickness = 1.5
ESP.FOVCircle.Color = Color3.fromRGB(0, 255, 255)
ESP.FOVCircle.Transparency = 0.6

local function CreateESP(player)
    if player == LocalPlayer then return end
    local draw = {
        Box = Drawing.new("Square"), Name = Drawing.new("Text"),
        HealthBar = Drawing.new("Line"), HealthBack = Drawing.new("Line"), Distance = Drawing.new("Text")
    }
    draw.Box.Thickness = 1; draw.Box.Color = Color3.fromRGB(255, 0, 0); draw.Box.Transparency = 1; draw.Box.Filled = false
    draw.Name.Center = true; draw.Name.Outline = true; draw.Name.Size = 14; draw.Name.Color = Color3.fromRGB(255, 255, 255)
    draw.Distance.Center = true; draw.Distance.Outline = true; draw.Distance.Size = 12; draw.Distance.Color = Color3.fromRGB(200, 200, 200)
    draw.HealthBack.Thickness = 3; draw.HealthBack.Color = Color3.fromRGB(0, 0, 0)
    draw.HealthBar.Thickness = 3; draw.HealthBar.Color = Color3.fromRGB(0, 255, 0)
    ESP.Drawings[player] = draw
end

local function RemoveESP(player)
    if ESP.Drawings[player] then
        for _, obj in pairs(ESP.Drawings[player]) do obj:Remove() end
        ESP.Drawings[player] = nil
    end
end
for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- Loop ESP (Corrigido para Todas as Distâncias)
RunService.RenderStepped:Connect(function()
    ESP.FOVCircle.Position = Camera.ViewportSize / 2
    ESP.FOVCircle.Radius = Settings.FOV
    ESP.FOVCircle.Visible = Settings.Enabled and Settings.ShowFOV

    for player, draw in pairs(ESP.Drawings) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
            local hrp = player.Character.HumanoidRootPart
            local humanoid = player.Character.Humanoid
            
            if humanoid.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                
                -- CORREÇÃO DO ESP: Usa screenPos.Z > 0 e não depende do onScreen
                if screenPos.Z > 0 and Settings.ESPEnabled then
                    local distance = (Camera.CFrame.Position - hrp.Position).Magnitude
                    
                    -- Matemática corrigida para o tamanho da caixa (evita sumir a longa distância)
                    local headPos = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2, 0))
                    local feetPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                    local height = math.abs(headPos.Y - feetPos.Y)
                    local width = height / 2
                    
                    local isIgnored = Settings.IgnoredPlayers[string.lower(player.Name)]
                    draw.Box.Color = isIgnored and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)

                    if Settings.ESPBox then
                        draw.Box.Size = Vector2.new(width, height)
                        draw.Box.Position = Vector2.new(screenPos.X - width/2, screenPos.Y - height/2)
                        draw.Box.Visible = true
                    else draw.Box.Visible = false end
                    
                    if Settings.ESPName then
                        draw.Name.Text = player.Name
                        draw.Name.Position = Vector2.new(screenPos.X, screenPos.Y - height/2 - 20)
                        draw.Name.Visible = true
                    else draw.Name.Visible = false end
                    
                    if Settings.ESPDistance then
                        draw.Distance.Text = math.floor(distance) .. "m"
                        draw.Distance.Position = Vector2.new(screenPos.X, screenPos.Y + height/2 + 5)
                        draw.Distance.Visible = true
                    else draw.Distance.Visible = false end
                    
                    if Settings.ESPHealth then
                        local healthPct = humanoid.Health / humanoid.MaxHealth
                        local hY = screenPos.Y - height/2
                        draw.HealthBack.Visible = true; draw.HealthBar.Visible = true
                        draw.HealthBack.From = Vector2.new(screenPos.X - width/2 - 5, hY)
                        draw.HealthBack.To = Vector2.new(screenPos.X - width/2 - 5, hY + height)
                        draw.HealthBar.From = Vector2.new(screenPos.X - width/2 - 5, hY + height - (height * healthPct))
                        draw.HealthBar.To = Vector2.new(screenPos.X - width/2 - 5, hY + height)
                        draw.HealthBar.Color = Color3.fromRGB(255 * (1 - healthPct), 255 * healthPct, 0)
                    else 
                        draw.HealthBack.Visible = false; draw.HealthBar.Visible = false 
                    end
                else
                    for _, obj in pairs(draw) do obj.Visible = false end
                end
            else
                for _, obj in pairs(draw) do obj.Visible = false end
            end
        end
    end
end)

-- Busca de Alvo (Modos PvP, 1v1, 1v4)
local function getTarget()
    local bestPart = nil
    local screenCenter = Camera.ViewportSize / 2
    local myChar = LocalPlayer.Character
    
    local closestScreenDist = Settings.FOV
    local closest3DDist = math.huge
    local lowestHealth = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not Settings.IgnoredPlayers[string.lower(player.Name)] and player.Character and player.Character:FindFirstChild("Humanoid") then
            local humanoid = player.Character.Humanoid
            if humanoid.Health > 0 then
                local part = player.Character:FindFirstChild(Settings.HitPart)
                if part then
                    local screenPos = Camera:WorldToViewportPoint(part.Position)
                    
                    if screenPos.Z > 0 then
                        local distScreen = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        local dist3D = (Camera.CFrame.Position - part.Position).Magnitude
                        
                        -- Checagem de Parede
                        local wallClear = true
                        if Settings.CheckWall and myChar then
                            local rayParams = RaycastParams.new()
                            rayParams.FilterType = Enum.RaycastFilterType.Exclude
                            rayParams.FilterDescendantsInstances = {myChar, player.Character}
                            rayParams.IgnoreWater = true
                            if Workspace:Raycast(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position), rayParams) then
                                wallClear = false
                            end
                        end
                        
                        if wallClear then
                            -- LÓGICA DOS MODOS DE MIRA
                            if Settings.AimMode == "PvP" then
                                -- PvP: Pega o mais próximo da mira (Crosshair)
                                if distScreen < closestScreenDist then
                                    closestScreenDist = distScreen
                                    bestPart = part
                                end
                                
                            elseif Settings.AimMode == "1v1" then
                                -- 1v1: Pega o mais próximo de você em Distância Real (3D)
                                if distScreen < 800 and dist3D < closest3DDist then
                                    closest3DDist = dist3D
                                    bestPart = part
                                end
                                
                            elseif Settings.AimMode == "1v4" then
                                -- 1v4: Foca no inimigo com a MENOR VIDA para matar rápido
                                if distScreen < 800 then
                                    if humanoid.Health < lowestHealth then
                                        lowestHealth = humanoid.Health
                                        bestPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

-- Aimlock Instantâneo e Preciso (Prioridade Máxima da Câmera)
RunService:BindToRenderStep("CyberAimlock", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if Settings.Enabled then
        TargetPart = getTarget()
        if TargetPart then
            local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, TargetPart.Position)
            
            if Settings.NoDelay then
                Camera.CFrame = targetCFrame
            else
                local alpha = 1 - math.exp(-Settings.Smoothness * (dt * 60))
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha)
            end
            
            -- Auto Shoot
            if Settings.AutoShoot then
                local randomDelay = Settings.BaseShootDelay + math.random(-20, 20) / 1000
                if tick() - lastShootTime > randomDelay then
                    local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool then
                        pcall(function() tool:Activate() end)
                        pcall(function() mouse1click() end)
                        lastShootTime = tick()
                    end
                end
            end
        end
    else
        TargetPart = nil
    end
end)

-- Gráficos Seguros
local function ToggleGraphics(state)
    pcall(function()
        if state then
            Lighting.GlobalShadows = true
            Lighting.Brightness = 2.2
            Lighting.EnvironmentDiffuseScale = 0.6
            Lighting.EnvironmentSpecularScale = 0.6
            
            local atm = Lighting:FindFirstChild("CyberAtmosphere") or Instance.new("Atmosphere")
            atm.Name = "CyberAtmosphere"; atm.Density = 0.35; atm.Offset = 0.2
            atm.Color = Color3.fromRGB(199, 199, 199); atm.Decay = Color3.fromRGB(106, 112, 125)
            atm.Glare = 0.1; atm.Haze = 1.5; atm.Parent = Lighting
            
            local cc = Lighting:FindFirstChild("CyberColor") or Instance.new("ColorCorrectionEffect")
            cc.Name = "CyberColor"; cc.Brightness = 0.05; cc.Contrast = 0.15
            cc.Saturation = 0.25; cc.TintColor = Color3.fromRGB(255, 250, 245); cc.Parent = Lighting
            
            local bloom = Lighting:FindFirstChild("CyberBloom") or Instance.new("BloomEffect")
            bloom.Name = "CyberBloom"; bloom.Intensity = 0.8; bloom.Size = 24; bloom.Threshold = 1; bloom.Parent = Lighting
        else
            Lighting.GlobalShadows = false
            for _, name in ipairs({"CyberAtmosphere", "CyberColor", "CyberBloom"}) do
                local obj = Lighting:FindFirstChild(name)
                if obj then obj:Destroy() end
            end
        end
    end)
end

-- ============================================================
-- INTERFACE (WIND UI)
-- ============================================================
local Window = WindUI:CreateWindow({
    Title = "CyberShell V6",
    Icon = "shield",
    Author = "Ultimate",
    Folder = "CyberShell",
    Size = UDim2.fromOffset(500, 480),
    Transparent = true,
    Theme = "Dark",
    Parent = uiContainer,
})

-- ABA AIMBOT
local AimTab = Window:Tab({ Title = "Aimbot", Icon = "crosshair" })
local AimConfig = AimTab:Section({ Title = "Configurações de Mira", Opened = true })

AimConfig:Toggle({ Title = "Ativar Aimlock", Value = false, Callback = function(v) Settings.Enabled = v end })
AimConfig:Toggle({ Title = "Mira Instantânea (Zero Delay)", Value = true, Callback = function(v) Settings.NoDelay = v end })
AimConfig:Toggle({ Title = "Checagem de Parede", Value = true, Callback = function(v) Settings.CheckWall = v end })

-- NOVO: Dropdown para escolher o modo de mira
AimConfig:Dropdown({ 
    Title = "Modo de Mira", 
    Desc = "PvP (Mais perto da mira) | 1v1 (Mais perto de você) | 1v4 (Menor vida)",
    Values = { "PvP", "1v1", "1v4" }, 
    Value = { "PvP" }, 
    Multi = false, 
    Callback = function(o) Settings.AimMode = typeof(o) == "table" and o[1] or o end 
})

-- NOVO: Opção de esconder o círculo do FOV
AimConfig:Toggle({ Title = "Mostrar Círculo do FOV", Value = true, Callback = function(v) Settings.ShowFOV = v end })

AimConfig:Slider({ Title = "Suavidade", Step = 0.01, Value = { Min = 0.01, Max = 1, Default = 0.25 }, Callback = function(v) Settings.Smoothness = v end })
AimConfig:Toggle({ Title = "Auto Atirar", Value = false, Callback = function(v) Settings.AutoShoot = v end })
AimConfig:Slider({ Title = "Delay do Tiro", Step = 0.01, Value = { Min = 0.1, Max = 0.5, Default = 0.15 }, Callback = function(v) Settings.BaseShootDelay = v end })
AimConfig:Slider({ Title = "FOV (Raio)", Step = 5, Value = { Min = 50, Max = 1000, Default = 300 }, Callback = function(v) Settings.FOV = v end })
AimConfig:Dropdown({ Title = "Parte do Corpo", Values = { "Head", "UpperTorso", "HumanoidRootPart" }, Value = { "Head" }, Multi = false, Callback = function(o) Settings.HitPart = typeof(o) == "table" and o[1] or o end })

-- SEÇÃO IGNORAR AMIGOS
local IgnoreSection = AimTab:Section({ Title = "Ignorar Jogadores (Amigos)", Opened = false })
IgnoreSection:Input({
    Title = "Digite o nome EXATO",
    Placeholder = "Ex: Maxlitxz",
    Callback = function(text)
        if text and text ~= "" then
            Settings.IgnoredPlayers[string.lower(text)] = true
            WindUI:Notify({ Title = "Ignorado", Content = text .. " adicionado à lista.", Duration = 3 })
        end
    end
})
IgnoreSection:Button({
    Title = "Limpar Lista de Ignorados",
    Callback = function()
        Settings.IgnoredPlayers = {}
        WindUI:Notify({ Title = "Lista Limpa", Content = "Todos voltaram a ser alvos.", Duration = 3 })
    end
})

-- ABA ESP
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local ESPConfig = ESPTab:Section({ Title = "Visualização", Opened = true })
ESPConfig:Toggle({ Title = "Ativar ESP", Value = false, Callback = function(v) Settings.ESPEnabled = v end })
ESPConfig:Toggle({ Title = "Caixa (Verde = Amigo)", Value = true, Callback = function(v) Settings.ESPBox = v end })
ESPConfig:Toggle({ Title = "Nome", Value = true, Callback = function(v) Settings.ESPName = v end })
ESPConfig:Toggle({ Title = "Distância", Value = true, Callback = function(v) Settings.ESPDistance = v end })
ESPConfig:Toggle({ Title = "Barra de Vida", Value = true, Callback = function(v) Settings.ESPHealth = v end })

-- ABA UTILIDADES
local UtilTab = Window:Tab({ Title = "Utilidades", Icon = "settings" })
local GraphicsSection = UtilTab:Section({ Title = "Gráficos Realistas", Opened = true })
GraphicsSection:Toggle({ Title = "Ativar Gráficos", Desc = "Pode causar lag", Value = false, Callback = function(v) ToggleGraphics(v) end })

Window:SetToggleKey(Enum.KeyCode.RightShift)

WindUI:Notify({
    Title = "CyberShell",
    Content = "Melhor Script.",
    Duration = 5,
})
