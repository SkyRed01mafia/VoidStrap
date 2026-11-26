-- ============================================================
-- CYBERSHELL V25 | ULTIMATE EDITION (MasterStrap Opt + Boombox)
-- ============================================================

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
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
uiContainer.Name = "CyberShell_" .. tostring(math.random(1000, 9999))
uiContainer.ResetOnSpawn = false
uiContainer.Parent = getSafeContainer()

-- Configurações
local Settings = {
    -- Aimbot
    Enabled = false,
    FOV = 200,
    ShowFOV = true,
    HitPart = "Head",
    AimMode = "PvP", -- "Zero Delay", "PvP", "1v4", "1v1"
    CheckWall = true, 
    
    -- ESP
    ESPEnabled = false,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPSkeleton = false,
    
    IgnoredPlayers = {},
}

local TargetPart = nil

-- ============================================================
-- OTIMIZAÇÃO (ESTILO MASTERSTRAP)
-- ============================================================
local function OptimizeGame()
    pcall(function()
        -- Desativa sombras e efeitos pesados
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.Brightness = 1
        
        -- Remove texturas e partículas do mapa para aumentar FPS
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = false
            end
        end
    end)
end

-- ============================================================
-- ESP DRAWING (Caixa, Nome, Vida, Distância e Esqueleto)
-- ============================================================
local ESP = { Drawings = {}, FOVCircle = Drawing.new("Circle") }
ESP.FOVCircle.Visible = false
ESP.FOVCircle.Thickness = 1.5
ESP.FOVCircle.Color = Color3.fromRGB(0, 255, 255)
ESP.FOVCircle.Transparency = 0.6

local function CreateESP(player)
    if player == LocalPlayer then return end
    local draw = {
        Box = Drawing.new("Square"), Name = Drawing.new("Text"),
        HealthBar = Drawing.new("Line"), HealthBack = Drawing.new("Line"), Distance = Drawing.new("Text"),
        -- Esqueleto
        HeadTorso = Drawing.new("Line"), TorsoLeft = Drawing.new("Line"), TorsoRight = Drawing.new("Line"),
        TorsoBottom = Drawing.new("Line")
    }
    
    -- Configurações da Caixa
    draw.Box.Thickness = 1; draw.Box.Color = Color3.fromRGB(255, 0, 0); draw.Box.Transparency = 1; draw.Box.Filled = false
    
    -- Configurações do Texto
    draw.Name.Center = true; draw.Name.Outline = true; draw.Name.Size = 14; draw.Name.Color = Color3.fromRGB(255, 255, 255)
    draw.Distance.Center = true; draw.Distance.Outline = true; draw.Distance.Size = 12; draw.Distance.Color = Color3.fromRGB(200, 200, 200)
    
    -- Configurações da Vida
    draw.HealthBack.Thickness = 3; draw.HealthBack.Color = Color3.fromRGB(0, 0, 0)
    draw.HealthBar.Thickness = 3; draw.HealthBar.Color = Color3.fromRGB(0, 255, 0)

    -- Configurações do Esqueleto
    for _, line in pairs({draw.HeadTorso, draw.TorsoLeft, draw.TorsoRight, draw.TorsoBottom}) do
        line.Thickness = 1; line.Color = Color3.fromRGB(255, 255, 255); line.Transparency = 1
    end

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

-- Loop ESP
RunService.RenderStepped:Connect(function()
    ESP.FOVCircle.Position = Camera.ViewportSize / 2
    ESP.FOVCircle.Radius = Settings.FOV
    ESP.FOVCircle.Visible = Settings.Enabled and Settings.ShowFOV

    for player, draw in pairs(ESP.Drawings) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChild("Humanoid")
        
        if hrp and humanoid and humanoid.Health > 0 and Settings.ESPEnabled then
            local head = char:FindFirstChild("Head")
            local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
            local lArm = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
            local rArm = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
            local lLeg = char:FindFirstChild("LeftFoot") or char:FindFirstChild("Left Leg")
            local rLeg = char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg")

            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen and screenPos.Z > 0 then
                local distance = (Camera.CFrame.Position - hrp.Position).Magnitude
                
                -- Matemática da Caixa
                local headPos = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.5, 0))
                local feetPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                local height = math.abs(headPos.Y - feetPos.Y)
                if height < 15 then height = 15 end 
                local width = height / 2
                
                local isIgnored = Settings.IgnoredPlayers[string.lower(player.Name)]
                draw.Box.Color = isIgnored and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)

                -- Desenhar Caixa
                if Settings.ESPBox then
                    draw.Box.Size = Vector2.new(width, height)
                    draw.Box.Position = Vector2.new(screenPos.X - width/2, screenPos.Y - height/2)
                    draw.Box.Visible = true
                else draw.Box.Visible = false end
                
                -- Desenhar Nome
                if Settings.ESPName then
                    draw.Name.Text = player.Name
                    draw.Name.Position = Vector2.new(screenPos.X, screenPos.Y - height/2 - 20)
                    draw.Name.Visible = true
                else draw.Name.Visible = false end
                
                -- Desenhar Distância
                if Settings.ESPDistance then
                    draw.Distance.Text = math.floor(distance) .. "m"
                    draw.Distance.Position = Vector2.new(screenPos.X, screenPos.Y + height/2 + 5)
                    draw.Distance.Visible = true
                else draw.Distance.Visible = false end
                
                -- Desenhar Vida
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

                -- Desenhar Esqueleto
                if Settings.ESPSkeleton and head and torso and lArm and rArm and lLeg and rLeg then
                    local headP = Camera:WorldToViewportPoint(head.Position)
                    local torsoP = Camera:WorldToViewportPoint(torso.Position)
                    local lArmP = Camera:WorldToViewportPoint(lArm.Position)
                    local rArmP = Camera:WorldToViewportPoint(rArm.Position)
                    local lLegP = Camera:WorldToViewportPoint(lLeg.Position)
                    local rLegP = Camera:WorldToViewportPoint(rLeg.Position)

                    draw.HeadTorso.From = Vector2.new(headP.X, headP.Y); draw.HeadTorso.To = Vector2.new(torsoP.X, torsoP.Y)
                    draw.TorsoLeft.From = Vector2.new(torsoP.X, torsoP.Y); draw.TorsoLeft.To = Vector2.new(lArmP.X, lArmP.Y)
                    draw.TorsoRight.From = Vector2.new(torsoP.X, torsoP.Y); draw.TorsoRight.To = Vector2.new(rArmP.X, rArmP.Y)
                    draw.TorsoBottom.From = Vector2.new(torsoP.X, torsoP.Y); draw.TorsoBottom.To = Vector2.new((lLegP.X + rLegP.X)/2, (lLegP.Y + rLegP.Y)/2)

                    for _, line in pairs({draw.HeadTorso, draw.TorsoLeft, draw.TorsoRight, draw.TorsoBottom}) do
                        line.Visible = true
                    end
                else
                    for _, line in pairs({draw.HeadTorso, draw.TorsoLeft, draw.TorsoRight, draw.TorsoBottom}) do
                        line.Visible = false
                    end
                end

            else
                for _, obj in pairs(draw) do obj.Visible = false end
            end
        else
            for _, obj in pairs(draw) do obj.Visible = false end
        end
    end
end)

-- Busca de Alvo
local function getTarget()
    local bestPart = nil
    local screenCenter = Camera.ViewportSize / 2
    local myChar = LocalPlayer.Character
    
    local closestScreenDist = Settings.FOV
    local closest3DDist = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not Settings.IgnoredPlayers[string.lower(player.Name)] and player.Character and player.Character:FindFirstChild("Humanoid") then
            local humanoid = player.Character.Humanoid
            if humanoid.Health > 0 then
                local part = player.Character:FindFirstChild(Settings.HitPart)
                if part then
                    local screenPos = Camera:WorldToViewportPoint(part.Position)
                    if screenPos.Z > 0 then
                        local distScreen = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        if distScreen <= Settings.FOV then
                            local dist3D = (Camera.CFrame.Position - part.Position).Magnitude
                            
                            local wallClear = true
                            if Settings.CheckWall and myChar then
                                local rayParams = RaycastParams.new()
                                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                                rayParams.FilterDescendantsInstances = {myChar, player.Character}
                                rayParams.IgnoreWater = true
                                if Workspace:Raycast(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position), rayParams) then wallClear = false end
                            end
                            
                            if wallClear then
                                if Settings.AimMode == "1v4" then
                                    -- 1v4: Puxa para o mais próximo do personagem (3D)
                                    if dist3D < closest3DDist then
                                        closest3DDist = dist3D; bestPart = part
                                    end
                                else
                                    -- PvP / 1v1 / Zero Delay: Puxa para o mais perto da mira (Screen)
                                    if distScreen < closestScreenDist then
                                        closestScreenDist = distScreen; bestPart = part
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

-- Aimlock (Modos Customizados)
RunService:BindToRenderStep("CyberAimlock", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if Settings.Enabled then
        TargetPart = getTarget()
        if TargetPart then
            local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, TargetPart.Position)
            
            -- Lógica dos Modos de Mira
            if Settings.AimMode == "Zero Delay" then
                Camera.CFrame = targetCFrame -- Segue sem delay nenhum (Snap Absoluto)
                
            elseif Settings.AimMode == "PvP" then
                -- PvP: Fluidez média/rápida
                local alpha = 1 - math.exp(-0.25 * (dt * 60))
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha)
                
            elseif Settings.AimMode == "1v1" then
                -- 1v1: Muito mais fluido e suave
                local alpha = 1 - math.exp(-0.12 * (dt * 60))
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha)
                
            elseif Settings.AimMode == "1v4" then
                -- 1v4: Rápido, puxa para quem está perto
                local alpha = 1 - math.exp(-0.35 * (dt * 60))
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha)
            end
        end
    else
        TargetPart = nil
    end
end)

-- ============================================================
-- SKYBOX E OTIMIZAÇÃO
-- ============================================================
local Skyboxes = {
    ["Padrão (Jogo)"] = "",
    ["Espaço"] = "rbxassetid://159454299",
    ["Noite Estrelada"] = "rbxassetid://4805632841",
    ["Rosa (Synthwave)"] = "rbxassetid://6159414730",
    ["Céu Limpo"] = "rbxassetid://187654995",
    ["Nuvens"] = "rbxassetid://244403524"
}

local function SetSkybox(id)
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if sky then sky:Destroy() end
    
    if id ~= "" then
        local newSky = Instance.new("Sky")
        newSky.SkyboxBk = id
        newSky.SkyboxDn = id
        newSky.SkyboxFt = id
        newSky.SkyboxLf = id
        newSky.SkyboxRt = id
        newSky.SkyboxUp = id
        newSky.Parent = Lighting
    end
end

-- ============================================================
-- BOOMBOX (MÚSICA)
-- ============================================================
local Sound = Instance.new("Sound", SoundService)
Sound.Volume = 1
Sound.Looped = true

local function PlayMusic(id)
    if id == "" then return end
    Sound.SoundId = "rbxassetid://" .. id
    Sound:Play()
end

local function StopMusic()
    Sound:Stop()
end

-- ============================================================
-- INTERFACE (WIND UI)
-- ============================================================
local Window = WindUI:CreateWindow({
    Title = "CyberShell",
    Icon = "rbxassetid://92484656766971",
    Author = "Ultimate",
    Folder = "CyberShell",
    Size = UDim2.fromOffset(520, 500),
    Transparent = true,
    Theme = "Dark",
    Parent = uiContainer,
})

-- ABA AIMBOT
local AimTab = Window:Tab({ Title = "Aimbot", Icon = "crosshair" })
local AimConfig = AimTab:Section({ Title = "Mira (Aimbot)", Opened = true })
AimConfig:Toggle({ Title = "Ativar Aimlock", Value = false, Callback = function(v) Settings.Enabled = v end })

AimConfig:Dropdown({ 
    Title = "Modo de Mira", 
    Desc = "Zero Delay: Cola na hora | PvP: Fluido | 1v4: Puxa pro mais perto | 1v1: Muito Fluido",
    Values = { "Zero Delay", "PvP", "1v4", "1v1" }, 
    Value = { "PvP" }, 
    Multi = false, 
    Callback = function(o) Settings.AimMode = typeof(o) == "table" and o[1] or o end 
})

AimConfig:Toggle({ Title = "Checagem de Parede", Value = true, Callback = function(v) Settings.CheckWall = v end })
AimConfig:Toggle({ Title = "Mostrar Círculo do FOV", Value = true, Callback = function(v) Settings.ShowFOV = v end })
AimConfig:Slider({ Title = "FOV (Raio)", Step = 5, Value = { Min = 50, Max = 600, Default = 200 }, Callback = function(v) Settings.FOV = v end })
AimConfig:Dropdown({ Title = "Parte do Corpo", Values = { "Head", "UpperTorso", "HumanoidRootPart" }, Value = { "Head" }, Multi = false, Callback = function(o) Settings.HitPart = typeof(o) == "table" and o[1] or o end })

-- SEÇÃO IGNORAR AMIGOS
local IgnoreSection = AimTab:Section({ Title = "Ignorar Jogadores (Amigos)", Opened = false })
IgnoreSection:Input({
    Title = "Digite o nome EXATO",
    Placeholder = "Ex: Maxlitxz",
    Callback = function(text)
        if text and text ~= "" then
            Settings.IgnoredPlayers[string.lower(text)] = true
            WindUI:Notify({ Title = "Ignorado", Content = text .. " adicionado.", Duration = 3 })
        end
    end
})
IgnoreSection:Button({ Title = "Limpar Lista", Callback = function() Settings.IgnoredPlayers = {}; WindUI:Notify({ Title = "Lista Limpa", Duration = 3 }) end })

-- ABA ESP
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local ESPConfig = ESPTab:Section({ Title = "Visualização", Opened = true })
ESPConfig:Toggle({ Title = "Ativar ESP", Value = false, Callback = function(v) Settings.ESPEnabled = v end })
ESPConfig:Toggle({ Title = "Caixa", Value = true, Callback = function(v) Settings.ESPBox = v end })
ESPConfig:Toggle({ Title = "Nome", Value = true, Callback = function(v) Settings.ESPName = v end })
ESPConfig:Toggle({ Title = "Distância", Value = true, Callback = function(v) Settings.ESPDistance = v end })
ESPConfig:Toggle({ Title = "Barra de Vida", Value = true, Callback = function(v) Settings.ESPHealth = v end })
ESPConfig:Toggle({ Title = "Esqueleto (Skeleton)", Value = false, Callback = function(v) Settings.ESPSkeleton = v end })

-- ABA MÚSICA (BOOMBOX)
local MusicTab = Window:Tab({ Title = "Boombox", Icon = "music" })
local MusicConfig = MusicTab:Section({ Title = "Player de Música", Opened = true })

MusicConfig:Input({
    Title = "ID da Música (Roblox Audio)",
    Placeholder = "Ex: 1837879082",
    Callback = function(text) Settings.MusicID = text end
})
MusicConfig:Button({ Title = "Tocar Música", Callback = function() PlayMusic(Settings.MusicID) end })
MusicConfig:Button({ Title = "Parar Música", Callback = function() StopMusic() end })
MusicConfig:Slider({ Title = "Volume", Step = 0.1, Value = { Min = 0, Max = 3, Default = 1 }, Callback = function(v) Sound.Volume = v end })

-- ABA UTILIDADES (SKYBOX E OTIMIZAÇÃO)
local UtilTab = Window:Tab({ Title = "Utilidades", Icon = "settings" })

local OptSection = UtilTab:Section({ Title = "Otimização (MasterStrap)", Opened = true })
OptSection:Button({ Title = "Otimizar Jogo (Aumentar FPS)", Desc = "Remove texturas pesadas", Callback = function() OptimizeGame(); WindUI:Notify({Title="Otimizado", Content="Texturas removidas.", Duration=3}) end })

local SkySection = UtilTab:Section({ Title = "Skybox Personalizada", Opened = true })
SkySection:Dropdown({
    Title = "Escolha o Céu",
    Values = {"Padrão (Jogo)", "Espaço", "Noite Estrelada", "Rosa (Synthwave)", "Céu Limpo", "Nuvens"},
    Value = {"Padrão (Jogo)"},
    Multi = false,
    Callback = function(o) 
        local skyName = typeof(o) == "table" and o[1] or o
        SetSkybox(Skyboxes[skyName])
    end
})

Window:SetToggleKey(Enum.KeyCode.RightShift)

WindUI:Notify({
    Title = "CyberShell V25",
    Content = "Logo, Boombox e Otimização carregados!",
    Duration = 5,
})
