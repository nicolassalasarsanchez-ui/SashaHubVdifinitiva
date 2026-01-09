-- SASHA_HUB V6.0 (ANTI-MUERTE & AUTO-REBIND)
local player = game.Players.LocalPlayer
local teleportService = game:GetService("TeleportService")
local runService = game:GetService("RunService")
local httpService = game:GetService("HttpService")

-- Variables Globales
local character, root, hum
local savedPosition = nil
local movingToPos = false
local isInvisible = false 
local antiRagdoll = false
local lowGravity = false
local spiderMode = false

-- FUNCIÓN PARA ACTUALIZAR VARIABLES AL REAPARECER
local function UpdateCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    root = character:WaitForChild("HumanoidRootPart")
    hum = character:WaitForChild("Humanoid")
    movingToPos = false -- Detenemos el TP si estaba activo al morir
end

UpdateCharacter()
player.CharacterAdded:Connect(UpdateCharacter)

-- SERVER HOP REFORZADO
local function ImprovedServerHop()
    local success, result = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true")
    end)
    if success and result then
        local decoded = httpService:JSONDecode(result)
        local servers = {}
        for _, server in ipairs(decoded.data) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                table.insert(servers, server.id)
            end
        end
        if #servers > 0 then
            teleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], player)
        end
    end
end

-- INTERFAZ (ResetOnSpawn = false para que no se borre al morir)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SashaHub_Inmortal"
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false -- CRÍTICO: Esto hace que el panel no desaparezca

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 230, 0, 400)
MainFrame.Position = UDim2.new(0.5, -115, 0.4, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.Draggable = true; MainFrame.Active = true
Instance.new("UICorner", MainFrame)

local TitleLabel = Instance.new("TextLabel", MainFrame)
TitleLabel.Size = UDim2.new(1, 0, 0, 40)
TitleLabel.BackgroundColor3 = Color3.fromRGB(30, 0, 0)
TitleLabel.TextColor3 = Color3.new(1, 1, 1)
TitleLabel.Text = "SASHA HUB V6.0 (FIXED)"; TitleLabel.Font = Enum.Font.SourceSansBold
Instance.new("UICorner", TitleLabel)

local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, 0, 1, -50); Content.Position = UDim2.new(0, 0, 0, 50)
Content.BackgroundTransparency = 1
local Layout = Instance.new("UIListLayout", Content)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center; Layout.Padding = UDim.new(0, 5)

local function createBtn(txt, color)
    local btn = Instance.new("TextButton", Content)
    btn.Size = UDim2.new(0.9, 0, 0, 32); btn.Text = txt
    btn.BackgroundColor3 = color or Color3.fromRGB(40, 40, 40); btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.SourceSansBold; Instance.new("UICorner", btn)
    return btn
end

-- BOTONES
local HopBtn = createBtn("SERVER HOP", Color3.fromRGB(0, 100, 0))
local SaveBtn = createBtn("1. GUARDAR BASE")
local TpBtn = createBtn("2. VIAJAR A BASE")
local InvisBtn = createBtn("3. INVISIBLE: OFF")
local SpBtn = createBtn("4. SPIDER MODE: OFF")
local GravBtn = createBtn("5. GRAVEDAD: OFF")
local AntiBtn = createBtn("6. ANTI-RAGDOLL: OFF")
local ResetBtn = createBtn("RESET", Color3.fromRGB(150, 0, 0))

-- LOGICA DE EVENTOS
HopBtn.MouseButton1Click:Connect(ImprovedServerHop)
SaveBtn.MouseButton1Click:Connect(function() savedPosition = root.CFrame end)
TpBtn.MouseButton1Click:Connect(function() if savedPosition then movingToPos = not movingToPos end end)
InvisBtn.MouseButton1Click:Connect(function() isInvisible = not isInvisible; InvisBtn.Text = "3. INVISIBLE: "..(isInvisible and "ON" or "OFF") end)
SpBtn.MouseButton1Click:Connect(function() spiderMode = not spiderMode; SpBtn.Text = "4. SPIDER: "..(spiderMode and "ON" or "OFF") end)
GravBtn.MouseButton1Click:Connect(function() lowGravity = not lowGravity; GravBtn.Text = "5. GRAVEDAD: "..(lowGravity and "BAJA" or "OFF") end)
AntiBtn.MouseButton1Click:Connect(function() antiRagdoll = not antiRagdoll; AntiBtn.Text = "6. ANTI-RAGDOLL: "..(antiRagdoll and "ON" or "OFF") end)
ResetBtn.MouseButton1Click:Connect(function() hum.Health = 0 end)

-- BUCLE INFINITO (Control de físicas)
runService.Heartbeat:Connect(function()
    if not root or not hum then return end
    
    -- Spider Mode
    if spiderMode then
        local ray = Ray.new(root.Position, root.CFrame.LookVector * 2.5)
        if workspace:FindPartOnRay(ray, character) then root.Velocity = Vector3.new(root.Velocity.X, 35, root.Velocity.Z) end
    end
    
    -- Anti-Ragdoll (Mantiene al jugador siempre de pie)
    if antiRagdoll then
        hum.PlatformStand = false
        if hum:GetState() == Enum.HumanoidStateType.Ragdoll then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

    -- Invisibilidad
    if isInvisible then
        for _, v in pairs(character:GetDescendants()) do 
            if (v:IsA("BasePart") or v:IsA("Decal")) and v.Transparency ~= 1 then v.Transparency = 1 end 
        end
    end

    -- Gravedad
    workspace.Gravity = lowGravity and 30 or 196.2

    -- TP a Base Suave
    if movingToPos and savedPosition then
        root.CFrame = root.CFrame:Lerp(savedPosition, 0.1)
        if (savedPosition.p - root.Position).Magnitude < 2 then 
            movingToPos = false; root.CFrame = savedPosition 
        end
    end
end)
