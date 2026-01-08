-- SASHA_HUB V5.9 (SCANNER REMOVED - CORE TOOLS ONLY)
local player = game.Players.LocalPlayer
local teleportService = game:GetService("TeleportService")
local runService = game:GetService("RunService")
local httpService = game:GetService("HttpService")

-- VARIABLES
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local hum = character:WaitForChild("Humanoid")

local savedPosition = nil
local movingToPos = false
local isInvisible = false 
local antiRagdoll = false
local lowGravity = false
local spiderMode = false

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

-- INTERFAZ
local ScreenGui = Instance.new("ScreenGui", player.PlayerGui)
ScreenGui.Name = "SashaHub_V5_9"; ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 230, 0, 400)
MainFrame.Position = UDim2.new(0.5, -115, 0.4, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Draggable = true; MainFrame.Active = true
Instance.new("UICorner", MainFrame)

local TitleLabel = Instance.new("TextLabel", MainFrame)
TitleLabel.Size = UDim2.new(0.9, 0, 0, 40); TitleLabel.Position = UDim2.new(0.05, 0, 0, 10)
TitleLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25); TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Text = "SASHA HUB V5.9"; TitleLabel.Font = Enum.Font.Code; TitleLabel.TextSize = 14
Instance.new("UICorner", TitleLabel)

local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, 0, 1, -60); Content.Position = UDim2.new(0, 0, 0, 60)
Content.BackgroundTransparency = 1
Instance.new("UIListLayout", Content).HorizontalAlignment = Enum.HorizontalAlignment.Center; Instance.new("UIListLayout", Content).Padding = UDim.new(0, 4)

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
local ResetBtn = createBtn("RESET", Color3.fromRGB(130, 0, 0))

-- LOGICA
HopBtn.MouseButton1Click:Connect(ImprovedServerHop)
SaveBtn.MouseButton1Click:Connect(function() savedPosition = root.CFrame end)
TpBtn.MouseButton1Click:Connect(function() if savedPosition then movingToPos = not movingToPos end end)
InvisBtn.MouseButton1Click:Connect(function() isInvisible = not isInvisible; InvisBtn.Text = "3. INVISIBLE: "..(isInvisible and "ON" or "OFF") end)
SpBtn.MouseButton1Click:Connect(function() spiderMode = not spiderMode; SpBtn.Text = "4. SPIDER: "..(spiderMode and "ON" or "OFF") end)
GravBtn.MouseButton1Click:Connect(function() lowGravity = not lowGravity; GravBtn.Text = "5. GRAVEDAD: "..(lowGravity and "BAJA" or "OFF") end)
AntiBtn.MouseButton1Click:Connect(function() antiRagdoll = not antiRagdoll; AntiBtn.Text = "6. ANTI-RAGDOLL: "..(antiRagdoll and "ON" or "OFF") end)
ResetBtn.MouseButton1Click:Connect(function() hum.Health = 0 end)

runService.Heartbeat:Connect(function()
    if not root or not hum then return end
    if spiderMode then
        local ray = Ray.new(root.Position, root.CFrame.LookVector * 2.5)
        if workspace:FindPartOnRay(ray, character) then root.Velocity = Vector3.new(root.Velocity.X, 35, root.Velocity.Z) end
    end
    if antiRagdoll then
        hum.PlatformStand = false; if hum:GetState() == Enum.HumanoidStateType.Ragdoll then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
    if isInvisible then
        for _, v in pairs(character:GetDescendants()) do if (v:IsA("BasePart") or v:IsA("Decal")) and v.Transparency ~= 1 then v.Transparency = 1 end end
    end
    workspace.Gravity = lowGravity and 30 or 196.2
    if movingToPos and savedPosition then
        root.CFrame = root.CFrame:Lerp(savedPosition, 0.1)
        if (savedPosition.p - root.Position).Magnitude < 2 then movingToPos = false end
    end
end)

