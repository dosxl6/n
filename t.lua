local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Variables dari script asli
local getpart = 300
local currentMode = 2
local radius = 50
local speed = 2
local isActive = false
local lastValidPosition = Vector3.new(0, 0, 0)
local UPDATE_INTERVAL = 0
local lastUpdate = tick()
local ringParts = {}
local humanoidRootPart
local blackHoleActive = false
local bhradius = 8
local angleSpeed = 10
local angle = 1
local currentTargetPlayer = LocalPlayer
local Folder, Attachment1
local controlledParts = {}
local descendantConnection = nil
local renderLoop = nil

local modes = {
    "VERTICAL", "HORIZONTAL", "VERTICAL & HORIZONTAL",
    "Left Tilt", "Right Tilt", "Left & Right Tilt", "Spiral", "Figure 8",
    "HELIX", "Flower Pattern", "Galaxy Spiral", "Infinity", "Wave Pattern",
    "Atomic Orbit", "Butterfly", "Tornado", "Heart", "Vortex", "Pendulum",
    "Lemniscate 3D", "Star Pattern", "Trefoil Knot", "Double Spiral",
    "Mobius Strip", "Hypocycloid", "Sphere Spiral", "Asteroid Belt",
    "Rose Curve", "Lissajous", "Polygonal Orbit"
}

-- Network setup
if not getgenv().Network then
    getgenv().Network = {
        BaseParts = {},
        FPS = 20,
        Velocity = Vector3.new(25.1, 0, 0)
    }
    
    local function EnableNetwork()
        local function UpdateNetwork()
            if not isActive then return end
            pcall(function()
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", getpart)
                sethiddenproperty(LocalPlayer, "SimulationRadius", getpart)
            end)
            local partsToProcess = {}
            for part in pairs(Network.BaseParts) do
                table.insert(partsToProcess, part)
            end
            for _, part in ipairs(partsToProcess) do
                if not part or not part.Parent then
                    Network.BaseParts[part] = nil
                    continue
                end
                pcall(function()
                    sethiddenproperty(part, "NetworkOwnership", Enum.NetworkOwnership.Manual)
                    sethiddenproperty(part, "CustomPhysicalProperties", PhysicalProperties.new(0.7, 0.3, 0.5))
                    part.Velocity = Network.Velocity
                end)
            end
        end
        RunService.Heartbeat:Connect(UpdateNetwork)
    end
    EnableNetwork()
end

-- Fungsi helper
local function GetPlayer(name)
    if not name or name == "" then return LocalPlayer end
    if string.lower(name) == "You" then return LocalPlayer end
    name = string.lower(name)
    for _, plr in pairs(Players:GetPlayers()) do
        if string.find(string.lower(plr.Name), name) or string.find(string.lower(plr.DisplayName), name) then
            return plr
        end
    end
    return LocalPlayer
end

local function GetPlayerList()
    local playerList = {{
        name = "You", 
        display = LocalPlayer.DisplayName .. " (You)", 
        username = "You"
    }}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, {
                name = player.Name,
                display = player.DisplayName .. " (@" .. player.Name .. ")",
                username = player.Name
            })
        end
    end
    return playerList
end

local function setupPlayer(targetPlayer)
    local character = targetPlayer.Character
    if not character then
        character = targetPlayer.CharacterAdded:Wait()
    end
    local rootPart = character:WaitForChild("HumanoidRootPart")
    if Folder then
        Folder:Destroy()
        Folder = nil
    end
    Folder = Instance.new("Folder", Workspace)
    Folder.Name = "BlackHoleAttachments"
    local Part = Instance.new("Part", Folder)
    Part.Name = "BlackHoleCenter"
    Attachment1 = Instance.new("Attachment", Part)
    Part.Anchored = true
    Part.CanCollide = false
    Part.Transparency = 1
    return rootPart, Attachment1
end

humanoidRootPart, Attachment1 = setupPlayer(LocalPlayer)

local function processPart(part)
    if part:IsA("Part") and not part.Anchored and 
       not part.Parent:FindFirstChild("Humanoid") and 
       not part.Parent:FindFirstChild("Head") and 
       part.Name ~= "Handle" then
        
        if not pcall(function() return part.Parent end) then
            return nil
        end
        
        for _, child in pairs(part:GetChildren()) do
            if child:IsA("BodyAngularVelocity") or child:IsA("BodyForce") or 
               child:IsA("BodyGyro") or child:IsA("BodyPosition") or 
               child:IsA("BodyThrust") or child:IsA("BodyVelocity") or 
               child:IsA("RocketPropulsion") or child:IsA("Attachment") or 
               child:IsA("AlignPosition") or child:IsA("AlignOrientation") or 
               child:IsA("LinearVelocity") or child:IsA("BodyMover") then
                child:Destroy()
            end
        end
        
        part.CanCollide = false
        part.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
        
        local attachment = Instance.new("Attachment", part)
        local alignPos = Instance.new("AlignPosition", part)
        alignPos.Attachment0 = attachment
        alignPos.Mode = Enum.PositionAlignmentMode.OneAttachment
        alignPos.Responsiveness = 200
        
        return {
            part = part,
            align = alignPos,
            index = 0
        }
    end
    return nil
end

local function calculateRingPosition(index, totalParts, center)
    local angle = (index / totalParts) * (2 * math.pi) + tick() * speed
    local offsetX, offsetY, offsetZ = 0, 0, 0
    
    if currentMode == 1 then
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(angle) * radius
    elseif currentMode == 2 then
        offsetX = math.cos(angle) * radius
        offsetZ = math.sin(angle) * radius
    elseif currentMode == 3 then
        local angle2 = angle + math.pi/2
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(angle2) * radius
        offsetZ = math.sin(angle) * radius
    elseif currentMode == 4 then
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(angle) * radius * 0.5
        offsetZ = math.sin(angle) * radius * 0.866
    elseif currentMode == 5 then
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(angle) * radius * 0.5
        offsetZ = -math.sin(angle) * radius * 0.866
    elseif currentMode == 6 then
        local tiltAngle = math.sin(tick() * speed * 0.5) * math.pi/3
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(angle) * radius * math.cos(tiltAngle)
        offsetZ = math.sin(angle) * radius * math.sin(tiltAngle)
    elseif currentMode == 7 then
        local heightOffset = ((index / totalParts) * 2 - 1) * radius
        offsetX = math.cos(angle) * radius
        offsetY = heightOffset
        offsetZ = math.sin(angle) * radius
    elseif currentMode == 8 then
        local scale = 1.5
        offsetX = math.cos(angle) * radius
        offsetY = math.sin(2 * angle) * radius * 0.5
        offsetZ = math.sin(angle) * radius * scale
    elseif currentMode == 9 then
        local heightOffset = math.sin(tick() * speed) * radius
        offsetX = math.cos(angle) * radius
        offsetY = math.cos(angle * 2) * radius + heightOffset
        offsetZ = math.sin(angle) * radius
    elseif currentMode == 10 then
        local petalCount = 5
        local r = math.cos(petalCount * angle) * radius
        offsetX = math.cos(angle) * r
        offsetY = math.sin(angle) * r
        offsetZ = math.sin(petalCount * angle) * radius * 0.5
    elseif currentMode == 11 then
        local spiralTightness = 0.2
        local r = (1 + angle * spiralTightness) * radius
        offsetX = math.cos(angle) * r
        offsetY = math.sin(tick() * speed) * radius * 0.2
        offsetZ = math.sin(angle) * r
    elseif currentMode == 12 then
        local scale = 1.5
        offsetX = math.cos(angle) * radius * scale
        offsetY = math.sin(2 * angle) * radius * 0.5
        offsetZ = math.sin(angle) * radius
    elseif currentMode == 13 then
        offsetX = angle * radius * 0.1
        offsetY = math.sin(angle * 2) * radius
        offsetZ = math.cos(angle * 2) * radius
    elseif currentMode == 14 then
        local subOrbitRadius = radius * 0.3
        local mainAngle = tick() * speed
        local subAngle = angle * 3
        offsetX = math.cos(mainAngle) * radius + math.cos(subAngle) * subOrbitRadius
        offsetY = math.sin(mainAngle) * radius + math.sin(subAngle) * subOrbitRadius
        offsetZ = math.cos(subAngle) * subOrbitRadius
    elseif currentMode == 15 then
        local t = angle
        offsetX = math.sin(t) * (math.exp(math.cos(t)) - 2 * math.cos(4*t) - math.pow(math.sin(t/12), 5)) * radius * 0.5
        offsetY = math.cos(t) * (math.exp(math.cos(t)) - 2 * math.cos(4*t) - math.pow(math.sin(t/12), 5)) * radius * 0.5
        offsetZ = math.sin(t * 3) * radius * 0.3
    elseif currentMode == 16 then
        local heightScale = 2
        local r = radius * (1 - (index / totalParts))
        offsetX = math.cos(angle) * r
        offsetY = (index / totalParts) * radius * heightScale
        offsetZ = math.sin(angle) * r
    elseif currentMode == 17 then
        local t = angle
        offsetX = 16 * math.sin(t) ^ 3 * (radius * 0.1)
        offsetY = (13 * math.cos(t) - 5 * math.cos(2*t) - 2 * math.cos(3*t) - math.cos(4*t)) * (radius * 0.1)
        offsetZ = math.sin(t * 2) * radius * 0.3
    elseif currentMode == 18 then
        local spiral = angle * 0.1
        local height = math.sin(tick() * speed) * radius
        offsetX = (radius + spiral) * math.cos(angle)
        offsetY = height + (index / totalParts) * radius
        offsetZ = (radius + spiral) * math.sin(angle)
    elseif currentMode == 19 then
        local swingAngle = math.sin(tick() * speed) * math.pi/2
        offsetX = math.sin(swingAngle) * radius
        offsetY = -math.cos(swingAngle) * radius
        offsetZ = math.sin(angle) * radius * 0.3
    elseif currentMode == 20 then
        local t = angle
        local scale = radius * 0.8
        offsetX = scale * math.cos(t) / (1 + math.sin(t)^2)
        offsetY = scale * math.sin(t) * math.cos(t) / (1 + math.sin(t)^2)
        offsetZ = math.sin(t * 2) * radius * 0.5
    elseif currentMode == 21 then
        local points = 5
        local innerRadius = radius * 0.4
        local t = angle * points
        local r = innerRadius + (radius - innerRadius) * math.abs(math.sin(t))
        offsetX = r * math.cos(angle)
        offsetY = r * math.sin(angle)
        offsetZ = math.sin(angle * points) * radius * 0.3
    elseif currentMode == 22 then
        local t = angle
        offsetX = (2 + math.cos(3*t)) * math.cos(2*t) * radius * 0.2
        offsetY = (2 + math.cos(3*t)) * math.sin(2*t) * radius * 0.2
        offsetZ = math.sin(3*t) * radius * 0.2
    elseif currentMode == 23 then
        local t = angle
        local r1 = radius * (0.5 + 0.5 * math.cos(t * 5))
        local r2 = radius * (0.5 + 0.5 * math.sin(t * 5))
        offsetX = math.cos(t) * r1
        offsetY = math.sin(t) * r1
        offsetZ = math.cos(t) * r2
    elseif currentMode == 24 then
        local t = angle
        local s = (index / totalParts) * 2 - 1
        offsetX = (radius + s * math.cos(t/2)) * math.cos(t)
        offsetY = (radius + s * math.cos(t/2)) * math.sin(t)
        offsetZ = s * math.sin(t/2)
    elseif currentMode == 25 then
        local a = radius
        local b = radius * 0.2
        local t = angle * 4
        offsetX = (a - b) * math.cos(t) + b * math.cos((a-b)/b * t)
        offsetY = (a - b) * math.sin(t) - b * math.sin((a-b)/b * t)
        offsetZ = math.sin(t * 2) * radius * 0.3
    elseif currentMode == 26 then
        local phi = angle
        local theta = (index / totalParts) * math.pi
        offsetX = radius * math.sin(theta) * math.cos(phi)
        offsetY = radius * math.sin(theta) * math.sin(phi)
        offsetZ = radius * math.cos(theta)
    elseif currentMode == 27 then
        local baseAngle = (index / totalParts) * (2 * math.pi)
        local wobble = math.sin(tick() * speed + baseAngle * 3) * (radius * 0.2)
        local r = radius + wobble
        offsetX = math.cos(angle) * r
        offsetY = math.sin(baseAngle * 2) * (radius * 0.1)
        offsetZ = math.sin(angle) * r
    elseif currentMode == 28 then
        local n = 3
        local d = 2
        local k = n/d
        local r = radius * math.cos(k * angle)
        offsetX = r * math.cos(angle)
        offsetY = r * math.sin(angle)
        offsetZ = math.sin(angle * k) * radius * 0.3
    elseif currentMode == 29 then
        local a = 3
        local b = 2
        offsetX = radius * math.sin(a * angle)
        offsetY = radius * math.cos(b * angle)
        offsetZ = radius * math.sin((a+b) * angle) * 0.3
    elseif currentMode == 30 then
        local sides = 6
        local angleSnap = math.floor(angle * sides / (2 * math.pi)) * (2 * math.pi / sides)
        local transition = (angle * sides / (2 * math.pi)) % 1
        local nextAngleSnap = angleSnap + (2 * math.pi / sides)
        local currentX = math.cos(angleSnap) * radius
        local currentZ = math.sin(angleSnap) * radius
        local nextX = math.cos(nextAngleSnap) * radius
        local nextZ = math.sin(nextAngleSnap) * radius
        offsetX = currentX + (nextX - currentX) * transition
        offsetY = math.sin(angle * 2) * radius * 0.2
        offsetZ = currentZ + (nextZ - currentZ) * transition
    end
    
    return center + Vector3.new(offsetX, offsetY, offsetZ)
end

local function updateRingPositions()
    if not isActive then return end
    local currentTime = tick()
    if currentTime - lastUpdate < UPDATE_INTERVAL then return end
    lastUpdate = currentTime
    local position = (humanoidRootPart and humanoidRootPart.Position) or lastValidPosition
    if position then
        lastValidPosition = position
        local totalParts = #ringParts
        for i = #ringParts, 1, -1 do
            local data = ringParts[i]
            local validPart = pcall(function() return data.part.Parent ~= nil end)
            if validPart then
                local targetPos = calculateRingPosition(i, totalParts, position)
                data.align.Position = targetPos
            else
                Network.BaseParts[data.part] = nil
                table.remove(ringParts, i)
            end
        end
    end
end

local function orbite()
    isActive = not isActive
    if isActive then
        ringParts = {}
        for _, v in ipairs(Workspace:GetDescendants()) do
            local partData = processPart(v)
            if partData then
                table.insert(ringParts, partData)
                Network.BaseParts[partData.part] = true
            end
        end
        local connection
        connection = Workspace.DescendantAdded:Connect(function(v)
            if not isActive then
                connection:Disconnect()
                return
            end
            local partData = processPart(v)
            if partData then
                table.insert(ringParts, partData)
                Network.BaseParts[partData.part] = true
            end
        end)
        RunService.Heartbeat:Connect(updateRingPositions)
    else
        for i = #ringParts, 1, -1 do
            local data = ringParts[i]
            if data.part and data.part.Parent then
                Network.BaseParts[data.part] = nil
                if data.align then 
                    pcall(function() data.align:Destroy() end)
                end
            end
        end
        ringParts = {}
    end
end

local function ForcePart(v)
    if v:IsA("Part") and not v.Anchored and not v.Parent:FindFirstChild("Humanoid") and not v.Parent:FindFirstChild("Head") and v.Name ~= "Handle" then
        for _, x in next, v:GetChildren() do
            if x:IsA("BodyAngularVelocity") or x:IsA("BodyForce") or x:IsA("BodyGyro") or x:IsA("BodyPosition") or x:IsA("BodyThrust") or x:IsA("BodyVelocity") or x:IsA("RocketPropulsion") then
                x:Destroy()
            end
        end
        if v:FindFirstChild("Attachment") then v:FindFirstChild("Attachment"):Destroy() end
        if v:FindFirstChild("AlignPosition") then v:FindFirstChild("AlignPosition"):Destroy() end
        if v:FindFirstChild("Torque") then v:FindFirstChild("Torque"):Destroy() end
        v.CanCollide = false
        local Torque = Instance.new("Torque", v)
        Torque.Torque = Vector3.new(1000000, 1000000, 1000000)
        local AlignPosition = Instance.new("AlignPosition", v)
        local Attachment2 = Instance.new("Attachment", v)
        Torque.Attachment0 = Attachment2
        AlignPosition.MaxForce = math.huge
        AlignPosition.MaxVelocity = math.huge
        AlignPosition.Responsiveness = 500
        AlignPosition.Attachment0 = Attachment2
        AlignPosition.Attachment1 = Attachment1
        controlledParts[v] = {
            Torque = Torque,
            AlignPosition = AlignPosition,
            Attachment = Attachment2
        }
    end
end

local function releaseAllParts()
    for part, constraints in pairs(controlledParts) do
        if part and part.Parent then
            for _, constraint in pairs(constraints) do
                if constraint and constraint.Parent then
                    constraint:Destroy()
                end
            end
        end
    end
    controlledParts = {}
end

local function togglebh()
    blackHoleActive = not blackHoleActive
    if blackHoleActive then
        humanoidRootPart, Attachment1 = setupPlayer(currentTargetPlayer)
        for _, v in next, Workspace:GetDescendants() do
            ForcePart(v)
        end
        descendantConnection = Workspace.DescendantAdded:Connect(function(v)
            if blackHoleActive then
                ForcePart(v)
            end
        end)
        renderLoop = RunService.RenderStepped:Connect(function()
            if not blackHoleActive then
                if renderLoop then
                    renderLoop:Disconnect()
                    renderLoop = nil
                end
                return
            end
            if humanoidRootPart and humanoidRootPart.Parent then
                angle = angle + math.rad(angleSpeed)
                local offsetX = math.cos(angle) * bhradius
                local offsetZ = math.sin(angle) * bhradius
                Attachment1.WorldCFrame = humanoidRootPart.CFrame * CFrame.new(offsetX, 0, offsetZ)
            else
                humanoidRootPart, Attachment1 = setupPlayer(currentTargetPlayer)
            end
        end)
    else
        if descendantConnection then
            descendantConnection:Disconnect()
            descendantConnection = nil
        end
        if renderLoop then
            renderLoop:Disconnect()
            renderLoop = nil
        end
        releaseAllParts()
        if Attachment1 then
            Attachment1.WorldCFrame = CFrame.new(0, -10000, 0)
        end
        if Folder then
            Folder:Destroy()
            Folder = nil
        end
    end
end

-- GUI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PartOrbitBlackHoleGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

-- Main Frame (Ukuran disesuaikan tanpa space kosong)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -135, 0.5, -100)
MainFrame.Size = UDim2.new(0, 270, 0, 200)
MainFrame.Parent = ScreenGui

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(70, 130, 255)
UIStroke.Thickness = 2
UIStroke.Parent = MainFrame

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Floating Button (Hidden by default)
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingBtn"
FloatingBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Position = UDim2.new(0, 15, 0.5, -22.5)
FloatingBtn.Size = UDim2.new(0, 41, 0, 41)
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.Text = "☠️"
FloatingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingBtn.TextSize = 20
FloatingBtn.Visible = false
FloatingBtn.Parent = ScreenGui
FloatingBtn.ZIndex = 5

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0, 12)
FloatCorner.Parent = FloatingBtn

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TitleBar.BorderSizePixel = 0
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 8, 0, 0)
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "SIEXTHER PART-CONTROLLER"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Position = UDim2.new(1, -53, 0, 4)
MinimizeBtn.Size = UDim2.new(0, 22, 0, 22)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Parent = TitleBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 4)
MinCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
CloseBtn.BorderSizePixel = 0
CloseBtn.Position = UDim2.new(1, -27, 0, 4)
CloseBtn.Size = UDim2.new(0, 22, 0, 22)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Parent = TitleBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 4)
CloseCorner.Parent = CloseBtn

-- Tab Buttons Container
local TabContainer = Instance.new("Frame")
TabContainer.Name = "TabContainer"
TabContainer.BackgroundTransparency = 1
TabContainer.Position = UDim2.new(0, 0, 0, 30)
TabContainer.Size = UDim2.new(1, 0, 0, 32)
TabContainer.Parent = MainFrame

local Tab1Btn = Instance.new("TextButton")
Tab1Btn.Name = "Tab1Btn"
Tab1Btn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
Tab1Btn.BorderSizePixel = 0
Tab1Btn.Position = UDim2.new(0, 8, 0, 4)
Tab1Btn.Size = UDim2.new(0.48, -10, 0, 24)
Tab1Btn.Font = Enum.Font.GothamBold
Tab1Btn.Text = "SIEXTHER"
Tab1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
Tab1Btn.TextSize = 12
Tab1Btn.Parent = TabContainer

local Tab1Corner = Instance.new("UICorner")
Tab1Corner.CornerRadius = UDim.new(0, 5)
Tab1Corner.Parent = Tab1Btn

local Tab2Btn = Instance.new("TextButton")
Tab2Btn.Name = "Tab2Btn"
Tab2Btn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
Tab2Btn.BorderSizePixel = 0
Tab2Btn.Position = UDim2.new(0.52, 2, 0, 4)
Tab2Btn.Size = UDim2.new(0.48, -10, 0, 24)
Tab2Btn.Font = Enum.Font.GothamBold
Tab2Btn.Text = "MORBVEIL"
Tab2Btn.TextColor3 = Color3.fromRGB(180, 191, 210)
Tab2Btn.TextSize = 12
Tab2Btn.Parent = TabContainer

local Tab2Corner = Instance.new("UICorner")
Tab2Corner.CornerRadius = UDim.new(0, 5)
Tab2Corner.Parent = Tab2Btn

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.BackgroundTransparency = 1
ContentFrame.Position = UDim2.new(0, 8, 0, 66)
ContentFrame.Size = UDim2.new(1, -16, 1, -72)
ContentFrame.Parent = MainFrame

-- PartOrbit Tab Content
local PartOrbitTab = Instance.new("Frame")
PartOrbitTab.Name = "PartOrbitTab"
PartOrbitTab.BackgroundTransparency = 1
PartOrbitTab.Size = UDim2.new(1, 0, 1, 0)
PartOrbitTab.Visible = true
PartOrbitTab.Parent = ContentFrame

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Position = UDim2.new(0, 0, 0, 0)
ToggleBtn.Size = UDim2.new(1, 0, 0, 28)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "AKTIFKAN"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 11
ToggleBtn.Parent = PartOrbitTab

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 5)
ToggleCorner.Parent = ToggleBtn

-- Radius Controls
local RadiusLabel = Instance.new("TextLabel")
RadiusLabel.Name = "RadiusLabel"
RadiusLabel.BackgroundTransparency = 1
RadiusLabel.Position = UDim2.new(0, 0, 0, 34)
RadiusLabel.Size = UDim2.new(1, 0, 0, 14)
RadiusLabel.Font = Enum.Font.GothamSemibold
RadiusLabel.Text = "Radius: 50"
RadiusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
RadiusLabel.TextSize = 10
RadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
RadiusLabel.Parent = PartOrbitTab

local RadiusSlider = Instance.new("Frame")
RadiusSlider.Name = "RadiusSlider"
RadiusSlider.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
RadiusSlider.BorderSizePixel = 0
RadiusSlider.Position = UDim2.new(0, 0, 0, 50)
RadiusSlider.Size = UDim2.new(0.68, 0, 0, 18)
RadiusSlider.Parent = PartOrbitTab

local RadSliderCorner = Instance.new("UICorner")
RadSliderCorner.CornerRadius = UDim.new(0, 4)
RadSliderCorner.Parent = RadiusSlider

local RadiusFill = Instance.new("Frame")
RadiusFill.Name = "Fill"
RadiusFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
RadiusFill.BorderSizePixel = 0
RadiusFill.Size = UDim2.new(0.5, 0, 1, 0)
RadiusFill.Parent = RadiusSlider

local RadFillCorner = Instance.new("UICorner")
RadFillCorner.CornerRadius = UDim.new(0, 4)
RadFillCorner.Parent = RadiusFill

local RadiusInput = Instance.new("TextBox")
RadiusInput.Name = "RadiusInput"
RadiusInput.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
RadiusInput.BorderSizePixel = 0
RadiusInput.Position = UDim2.new(0.72, 0, 0, 50)
RadiusInput.Size = UDim2.new(0.28, 0, 0, 18)
RadiusInput.Font = Enum.Font.GothamSemibold
RadiusInput.PlaceholderText = "50"
RadiusInput.Text = "50"
RadiusInput.TextColor3 = Color3.fromRGB(255, 255, 255)
RadiusInput.TextSize = 10
RadiusInput.Parent = PartOrbitTab

local RadInputCorner = Instance.new("UICorner")
RadInputCorner.CornerRadius = UDim.new(0, 4)
RadInputCorner.Parent = RadiusInput

-- Speed Controls
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Name = "SpeedLabel"
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Position = UDim2.new(0, 0, 0, 74)
SpeedLabel.Size = UDim2.new(1, 0, 0, 14)
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.Text = "Speed: 2"
SpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedLabel.TextSize = 10
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = PartOrbitTab

local SpeedSlider = Instance.new("Frame")
SpeedSlider.Name = "SpeedSlider"
SpeedSlider.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SpeedSlider.BorderSizePixel = 0
SpeedSlider.Position = UDim2.new(0, 0, 0, 90)
SpeedSlider.Size = UDim2.new(0.68, 0, 0, 18)
SpeedSlider.Parent = PartOrbitTab

local SpdSliderCorner = Instance.new("UICorner")
SpdSliderCorner.CornerRadius = UDim.new(0, 4)
SpdSliderCorner.Parent = SpeedSlider

local SpeedFill = Instance.new("Frame")
SpeedFill.Name = "Fill"
SpeedFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
SpeedFill.BorderSizePixel = 0
SpeedFill.Size = UDim2.new(0.2, 0, 1, 0)
SpeedFill.Parent = SpeedSlider

local SpdFillCorner = Instance.new("UICorner")
SpdFillCorner.CornerRadius = UDim.new(0, 4)
SpdFillCorner.Parent = SpeedFill

local SpeedInput = Instance.new("TextBox")
SpeedInput.Name = "SpeedInput"
SpeedInput.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SpeedInput.BorderSizePixel = 0
SpeedInput.Position = UDim2.new(0.72, 0, 0, 90)
SpeedInput.Size = UDim2.new(0.28, 0, 0, 18)
SpeedInput.Font = Enum.Font.GothamSemibold
SpeedInput.PlaceholderText = "2"
SpeedInput.Text = "2"
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.TextSize = 10
SpeedInput.Parent = PartOrbitTab

local SpdInputCorner = Instance.new("UICorner")
SpdInputCorner.CornerRadius = UDim.new(0, 4)
SpdInputCorner.Parent = SpeedInput

-- Black Hole Tab Content
local BlackHoleTab = Instance.new("Frame")
BlackHoleTab.Name = "BlackHoleTab"
BlackHoleTab.BackgroundTransparency = 1
BlackHoleTab.Size = UDim2.new(1, 0, 1, 0)
BlackHoleTab.Visible = false
BlackHoleTab.Parent = ContentFrame

-- BH Toggle Button
local BHToggleBtn = Instance.new("TextButton")
BHToggleBtn.Name = "BHToggleBtn"
BHToggleBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
BHToggleBtn.BorderSizePixel = 0
BHToggleBtn.Position = UDim2.new(0, 0, 0, 0)
BHToggleBtn.Size = UDim2.new(1, 0, 0, 28)
BHToggleBtn.Font = Enum.Font.GothamBold
BHToggleBtn.Text = "AKTIFKAN"
BHToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
BHToggleBtn.TextSize = 11
BHToggleBtn.Parent = BlackHoleTab

local BHToggleCorner = Instance.new("UICorner")
BHToggleCorner.CornerRadius = UDim.new(0, 5)
BHToggleCorner.Parent = BHToggleBtn

-- BH Radius Controls
local BHRadiusLabel = Instance.new("TextLabel")
BHRadiusLabel.Name = "BHRadiusLabel"
BHRadiusLabel.BackgroundTransparency = 1
BHRadiusLabel.Position = UDim2.new(0, 0, 0, 34)
BHRadiusLabel.Size = UDim2.new(1, 0, 0, 14)
BHRadiusLabel.Font = Enum.Font.GothamSemibold
BHRadiusLabel.Text = "Radius: 8"
BHRadiusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
BHRadiusLabel.TextSize = 10
BHRadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
BHRadiusLabel.Parent = BlackHoleTab

local BHRadiusSlider = Instance.new("Frame")
BHRadiusSlider.Name = "BHRadiusSlider"
BHRadiusSlider.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
BHRadiusSlider.BorderSizePixel = 0
BHRadiusSlider.Position = UDim2.new(0, 0, 0, 50)
BHRadiusSlider.Size = UDim2.new(0.68, 0, 0, 18)
BHRadiusSlider.Parent = BlackHoleTab

local BHRadSliderCorner = Instance.new("UICorner")
BHRadSliderCorner.CornerRadius = UDim.new(0, 4)
BHRadSliderCorner.Parent = BHRadiusSlider

local BHRadiusFill = Instance.new("Frame")
BHRadiusFill.Name = "Fill"
BHRadiusFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
BHRadiusFill.BorderSizePixel = 0
BHRadiusFill.Size = UDim2.new(0.08, 0, 1, 0)
BHRadiusFill.Parent = BHRadiusSlider

local BHRadFillCorner = Instance.new("UICorner")
BHRadFillCorner.CornerRadius = UDim.new(0, 4)
BHRadFillCorner.Parent = BHRadiusFill

local BHRadiusInput = Instance.new("TextBox")
BHRadiusInput.Name = "BHRadiusInput"
BHRadiusInput.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
BHRadiusInput.BorderSizePixel = 0
BHRadiusInput.Position = UDim2.new(0.72, 0, 0, 50)
BHRadiusInput.Size = UDim2.new(0.28, 0, 0, 18)
BHRadiusInput.Font = Enum.Font.GothamSemibold
BHRadiusInput.PlaceholderText = "8"
BHRadiusInput.Text = "8"
BHRadiusInput.TextColor3 = Color3.fromRGB(255, 255, 255)
BHRadiusInput.TextSize = 10
BHRadiusInput.Parent = BlackHoleTab

local BHRadInputCorner = Instance.new("UICorner")
BHRadInputCorner.CornerRadius = UDim.new(0, 4)
BHRadInputCorner.Parent = BHRadiusInput

-- Rotation Speed Controls
local RotSpeedLabel = Instance.new("TextLabel")
RotSpeedLabel.Name = "RotSpeedLabel"
RotSpeedLabel.BackgroundTransparency = 1
RotSpeedLabel.Position = UDim2.new(0, 0, 0, 74)
RotSpeedLabel.Size = UDim2.new(1, 0, 0, 14)
RotSpeedLabel.Font = Enum.Font.GothamSemibold
RotSpeedLabel.Text = "Rotation Speed: 10"
RotSpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
RotSpeedLabel.TextSize = 10
RotSpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
RotSpeedLabel.Parent = BlackHoleTab

local RotSpeedSlider = Instance.new("Frame")
RotSpeedSlider.Name = "RotSpeedSlider"
RotSpeedSlider.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
RotSpeedSlider.BorderSizePixel = 0
RotSpeedSlider.Position = UDim2.new(0, 0, 0, 90)
RotSpeedSlider.Size = UDim2.new(0.68, 0, 0, 18)
RotSpeedSlider.Parent = BlackHoleTab

local RotSliderCorner = Instance.new("UICorner")
RotSliderCorner.CornerRadius = UDim.new(0, 4)
RotSliderCorner.Parent = RotSpeedSlider

local RotSpeedFill = Instance.new("Frame")
RotSpeedFill.Name = "Fill"
RotSpeedFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
RotSpeedFill.BorderSizePixel = 0
RotSpeedFill.Size = UDim2.new(0.1, 0, 1, 0)
RotSpeedFill.Parent = RotSpeedSlider

local RotFillCorner = Instance.new("UICorner")
RotFillCorner.CornerRadius = UDim.new(0, 4)
RotFillCorner.Parent = RotSpeedFill

local RotSpeedInput = Instance.new("TextBox")
RotSpeedInput.Name = "RotSpeedInput"
RotSpeedInput.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
RotSpeedInput.BorderSizePixel = 0
RotSpeedInput.Position = UDim2.new(0.72, 0, 0, 90)
RotSpeedInput.Size = UDim2.new(0.28, 0, 0, 18)
RotSpeedInput.Font = Enum.Font.GothamSemibold
RotSpeedInput.PlaceholderText = "10"
RotSpeedInput.Text = "10"
RotSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
RotSpeedInput.TextSize = 10
RotSpeedInput.Parent = BlackHoleTab

local RotInputCorner = Instance.new("UICorner")
RotInputCorner.CornerRadius = UDim.new(0, 4)
RotInputCorner.Parent = RotSpeedInput

-- Functionality
local minimized = false
local dragging = false
local dragInput, dragStart, startPos

-- Dragging Main Frame
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Dragging Floating Button
local floatDragging = false
local floatDragInput, floatDragStart, floatStartPos

FloatingBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        floatDragStart = input.Position
        floatStartPos = FloatingBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                floatDragging = false
            end
        end)
    end
end)

FloatingBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        floatDragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == floatDragInput and floatDragging then
        local delta = input.Position - floatDragStart
        FloatingBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + delta.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + delta.Y)
    end
end)

-- Minimize with Floating Button
MinimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame.Visible = false
        FloatingBtn.Visible = true
    else
        FloatingBtn.Visible = false
        MainFrame.Visible = true
    end
end)

-- Floating Button Click to Restore
FloatingBtn.MouseButton1Click:Connect(function()
    minimized = false
    FloatingBtn.Visible = false
    MainFrame.Visible = true
end)

-- Close
CloseBtn.MouseButton1Click:Connect(function()
    if isActive then orbite() end
    if blackHoleActive then togglebh() end
    ScreenGui:Destroy()
end)

-- Tab Switching
Tab1Btn.MouseButton1Click:Connect(function()
    Tab1Btn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    Tab1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Tab2Btn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    Tab2Btn.TextColor3 = Color3.fromRGB(180, 191, 210)
    PartOrbitTab.Visible = true
    BlackHoleTab.Visible = false
end)

Tab2Btn.MouseButton1Click:Connect(function()
    Tab2Btn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    Tab2Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Tab1Btn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    Tab1Btn.TextColor3 = Color3.fromRGB(180, 191, 210)
    BlackHoleTab.Visible = true
    PartOrbitTab.Visible = false
end)

-- PartOrbit Toggle
ToggleBtn.MouseButton1Click:Connect(function()
    orbite()
    ToggleBtn.Text = isActive and "SIEXTHER : AKTIF" or "SIEXTHER : OFF"
    ToggleBtn.BackgroundColor3 = isActive and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(70, 130, 255)
end)

-- Radius Slider
local radiusDragging = false
RadiusSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        radiusDragging = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        radiusDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if radiusDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = input.Position.X
        local sliderPos = RadiusSlider.AbsolutePosition.X
        local sliderSize = RadiusSlider.AbsoluteSize.X
        local percent = math.clamp((mousePos - sliderPos) / sliderSize, 0, 1)
        radius = math.floor(percent * 100)
        RadiusFill.Size = UDim2.new(percent, 0, 1, 0)
        RadiusLabel.Text = "Radius: " .. radius
        RadiusInput.Text = tostring(radius)
    end
end)

RadiusInput.FocusLost:Connect(function()
    local val = tonumber(RadiusInput.Text)
    if val and val >= 0 and val <= 100 then
        radius = val
        RadiusFill.Size = UDim2.new(val / 100, 0, 1, 0)
        RadiusLabel.Text = "Radius: " .. radius
    else
        RadiusInput.Text = tostring(radius)
    end
end)

-- Speed Slider
local speedDragging = false
SpeedSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        speedDragging = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        speedDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if speedDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = input.Position.X
        local sliderPos = SpeedSlider.AbsolutePosition.X
        local sliderSize = SpeedSlider.AbsoluteSize.X
        local percent = math.clamp((mousePos - sliderPos) / sliderSize, 0, 1)
        speed = math.floor(percent * 10)
        SpeedFill.Size = UDim2.new(percent, 0, 1, 0)
        SpeedLabel.Text = "Speed: " .. speed
        SpeedInput.Text = tostring(speed)
    end
end)

SpeedInput.FocusLost:Connect(function()
    local val = tonumber(SpeedInput.Text)
    if val and val >= 0 and val <= 10 then
        speed = val
        SpeedFill.Size = UDim2.new(val / 10, 0, 1, 0)
        SpeedLabel.Text = "Speed: " .. speed
    else
        SpeedInput.Text = tostring(speed)
    end
end)

-- Black Hole Toggle
BHToggleBtn.MouseButton1Click:Connect(function()
    togglebh()
    BHToggleBtn.Text = blackHoleActive and "MORBVEIL : AKTIF" or "MORBVEIL : OFF"
    BHToggleBtn.BackgroundColor3 = blackHoleActive and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(70, 130, 255)
end)

-- BH Radius Slider
local bhRadiusDragging = false
BHRadiusSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        bhRadiusDragging = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        bhRadiusDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if bhRadiusDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = input.Position.X
        local sliderPos = BHRadiusSlider.AbsolutePosition.X
        local sliderSize = BHRadiusSlider.AbsoluteSize.X
        local percent = math.clamp((mousePos - sliderPos) / sliderSize, 0, 1)
        bhradius = math.floor(percent * 100)
        BHRadiusFill.Size = UDim2.new(percent, 0, 1, 0)
        BHRadiusLabel.Text = "Radius: " .. bhradius
        BHRadiusInput.Text = tostring(bhradius)
    end
end)

BHRadiusInput.FocusLost:Connect(function()
    local val = tonumber(BHRadiusInput.Text)
    if val and val >= 0 and val <= 100 then
        bhradius = val
        BHRadiusFill.Size = UDim2.new(val / 100, 0, 1, 0)
        BHRadiusLabel.Text = "Radius: " .. bhradius
    else
        BHRadiusInput.Text = tostring(bhradius)
    end
end)

-- Rotation Speed Slider
local rotSpeedDragging = false
RotSpeedSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        rotSpeedDragging = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        rotSpeedDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if rotSpeedDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = input.Position.X
        local sliderPos = RotSpeedSlider.AbsolutePosition.X
        local sliderSize = RotSpeedSlider.AbsoluteSize.X
        local percent = math.clamp((mousePos - sliderPos) / sliderSize, 0, 1)
        angleSpeed = math.floor(percent * 100)
        RotSpeedFill.Size = UDim2.new(percent, 0, 1, 0)
        RotSpeedLabel.Text = "Rotation Speed: " .. angleSpeed
        RotSpeedInput.Text = tostring(angleSpeed)
    end
end)

RotSpeedInput.FocusLost:Connect(function()
    local val = tonumber(RotSpeedInput.Text)
    if val and val >= 0 and val <= 100 then
        angleSpeed = val
        RotSpeedFill.Size = UDim2.new(val / 100, 0, 1, 0)
        RotSpeedLabel.Text = "Rotation Speed: " .. angleSpeed
    else
        RotSpeedInput.Text = tostring(angleSpeed)
    end
end)

-- Character respawn handler
LocalPlayer.CharacterAdded:Connect(function(character)
    wait(1)
    humanoidRootPart = character:WaitForChild("HumanoidRootPart")
    if currentTargetPlayer == LocalPlayer then
        humanoidRootPart, Attachment1 = setupPlayer(LocalPlayer)
        if blackHoleActive then
            togglebh()
            wait(0.1)
            togglebh()
        end
    end
end)

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/t.lua
-- ============================================================================
task.spawn(function()
	local ok, err = pcall(function()
		local Players = game:GetService("Players")
		local Lighting = game:GetService("Lighting")
		local TweenService = game:GetService("TweenService")
		local LocalPlayer = Players.LocalPlayer
		if not LocalPlayer then
			return
		end

		local GUI_CONFIG = {
			{ Name = "PartOrbitBlackHoleGUI", Mode = "full" },
		}
		local RUNTIME_NEUTRAL = false

		local PRIMARY = Color3.fromRGB(70, 130, 255)
		local BG = Color3.fromRGB(43, 62, 91)
		local CARD = Color3.fromRGB(219, 232, 255)
		local CONTAINER = Color3.fromRGB(50, 65, 90)
		local STROKE_BLUE = Color3.fromRGB(55, 108, 211)
		local MUTED = Color3.fromRGB(176, 189, 211)
		local PANEL_TRANS = 0.48
		local CARD_TRANS = 0.88

		-- Global duplicate guard: several themed files (or re-executing the
		-- same file) must never stack watchers/decorations on one GUI.
		local env = (type(getgenv) == "function" and getgenv()) or _G
		local registry = env.__SIEXTHER_VIPUNIV_GLASS
		if type(registry) ~= "table" then
			registry = { themed = setmetatable({}, { __mode = "k" }), watching = {} }
			env.__SIEXTHER_VIPUNIV_GLASS = registry
		end

		local function colorEq(a, b)
			return math.abs(a.R - b.R) < 0.004
				and math.abs(a.G - b.G) < 0.004
				and math.abs(a.B - b.B) < 0.004
		end

		local function addGlassEdge(stroke)
			if stroke:FindFirstChild("GlassEdge") then
				return
			end
			local shine = Instance.new("UIGradient")
			shine.Name = "GlassEdge"
			shine.Rotation = 125
			shine.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
				ColorSequenceKeypoint.new(0.35, PRIMARY),
				ColorSequenceKeypoint.new(0.75, Color3.fromRGB(55, 108, 211)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 194, 255)),
			})
			shine.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.38, 0.36),
				NumberSequenceKeypoint.new(0.72, 0.78),
				NumberSequenceKeypoint.new(1, 0.12),
			})
			shine.Parent = stroke
		end

		local function addGlassFill(object)
			if object:FindFirstChild("GlassFill") then
				return
			end
			if object:FindFirstChildOfClass("UIGradient") then
				return
			end
			local fill = Instance.new("UIGradient")
			fill.Name = "GlassFill"
			fill.Rotation = 105
			fill.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.48, Color3.fromRGB(183, 207, 243)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 244, 255)),
			})
			fill.Parent = object
		end

		local function removeGlassFill(object)
			local fill = object:FindFirstChild("GlassFill")
			if fill then
				fill:Destroy()
			end
		end

		-- VIPUNIV Glass.surface: transparency + corner + primary stroke + edge.
		local function glassSurface(object, transparency, radius, edge)
			object.BackgroundTransparency = transparency
			object.BorderSizePixel = 0
			local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
			corner.CornerRadius = UDim.new(0, radius)
			local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", object)
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = PRIMARY
			stroke.Thickness = radius >= 20 and 1.6 or 1
			stroke.Transparency = edge or 0.78
			addGlassEdge(stroke)
			return stroke
		end

		local function animateStroke(gui, stroke)
			task.spawn(function()
				local edge = stroke:FindFirstChild("GlassEdge")
				if not edge then
					return
				end
				edge.Offset = Vector2.new(-1, 0)
				while gui.Parent and edge.Parent do
					local forth = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(1, 0) }
					)
					forth:Play()
					forth.Completed:Wait()
					if not (gui.Parent and edge.Parent) then
						break
					end
					local back = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(-1, 0) }
					)
					back:Play()
					back.Completed:Wait()
				end
			end)
		end

		local containers = {}
		local function addContainer(inst)
			if inst and not table.find(containers, inst) then
				table.insert(containers, inst)
			end
		end
		pcall(function()
			if gethui then
				addContainer(gethui())
			end
		end)
		pcall(function()
			addContainer(game:GetService("CoreGui"))
		end)
		pcall(function()
			addContainer(LocalPlayer:WaitForChild("PlayerGui", 5))
		end)

		local function guiMatches(gui, cfg)
			if not gui:IsA("ScreenGui") or gui.Name ~= cfg.Name then
				return false
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return false
			end
			if cfg.Require then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d.Name == cfg.Require then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			if cfg.RequireText then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d:IsA("TextButton") and d.Text == cfg.RequireText then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			return true
		end

		local function depthOf(gui, inst)
			local depth = 0
			local cur = inst
			while cur and cur ~= gui do
				depth += 1
				cur = cur.Parent
			end
			return depth
		end

		local function findPanel(gui)
			local camera = workspace.CurrentCamera
			local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
			local best, bestArea = nil, 0
			for _, d in ipairs(gui:GetDescendants()) do
				if (d:IsA("Frame") or d:IsA("CanvasGroup")) and depthOf(gui, d) <= 4 then
					if d.BackgroundTransparency < 0.9 then
						local w = math.max(d.AbsoluteSize.X, d.Size.X.Offset)
						local h = math.max(d.AbsoluteSize.Y, d.Size.Y.Offset)
						local fullScreen = w >= viewport.X * 0.98 and h >= viewport.Y * 0.98
						if w >= 140 and h >= 70 and not fullScreen and w * h > bestArea then
							bestArea = w * h
							best = d
						end
					end
				end
			end
			return best
		end

		local function themeGui(gui, cfg, attempt)
			if registry.themed[gui] or gui:GetAttribute("SIEXTHERGlassVIPUNIV") then
				return
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return
			end
			-- Wait briefly for children/layout (and for GUIs that start
			-- disabled until their modern UI is ready).
			if (attempt or 0) < 24 and (#gui:GetChildren() == 0 or (cfg.Mode == "full" and not gui.Enabled)) then
				task.delay(0.25, themeGui, gui, cfg, (attempt or 0) + 1)
				return
			end
			registry.themed[gui] = true
			gui:SetAttribute("SIEXTHERGlassVIPUNIV", true)

			local connections = {}
			local function connect(signal, fn)
				local c = signal:Connect(fn)
				table.insert(connections, c)
				return c
			end

			-- No blur: destroy a leftover "Ilhan" blur from a previous
			-- execute so re-running in the same session removes it.
			local leftoverBlur = Lighting:FindFirstChild("Ilhan")
			if leftoverBlur and leftoverBlur:IsA("BlurEffect") then
				leftoverBlur:Destroy()
			end

			local panel = nil
			local shadow = nil
			local overlay = nil
			if cfg.Mode == "full" then
				panel = findPanel(gui)
			end

			if panel then
				panel.BackgroundColor3 = BG
				local panelStroke = glassSurface(panel, PANEL_TRANS, 22, 0.18)
				if not panel:FindFirstChild("GlassTint") then
					local tint = Instance.new("UIGradient")
					tint.Name = "GlassTint"
					tint.Rotation = 100
					tint.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
						ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
					})
					tint.Parent = panel
				end
				animateStroke(gui, panelStroke)

				-- Rim + sheen in a clipping overlay; the panel's own
				-- ClipsDescendants is left exactly as the script set it.
				overlay = Instance.new("Frame")
				overlay.Name = "SIEXTHERGlassOverlay"
				overlay.Active = false
				overlay.BackgroundTransparency = 1
				overlay.BorderSizePixel = 0
				overlay.Size = UDim2.fromScale(1, 1)
				overlay.ZIndex = panel.ZIndex
				overlay.ClipsDescendants = true
				Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 22)
				overlay.Parent = panel

				local innerRim = Instance.new("Frame")
				innerRim.Name = "LiquidInnerRim"
				innerRim.Active = false
				innerRim.Size = UDim2.new(1, -6, 1, -6)
				innerRim.Position = UDim2.new(0, 3, 0, 3)
				innerRim.BackgroundTransparency = 1
				innerRim.ZIndex = panel.ZIndex
				innerRim.Parent = overlay
				Instance.new("UICorner", innerRim).CornerRadius = UDim.new(0, 19)
				local rimStroke = Instance.new("UIStroke", innerRim)
				rimStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				rimStroke.Color = Color3.fromRGB(146, 193, 255)
				rimStroke.Transparency = 0.77
				rimStroke.Thickness = 1
				local rimShine = Instance.new("UIGradient", rimStroke)
				rimShine.Rotation = 105
				rimShine.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.08),
					NumberSequenceKeypoint.new(0.48, 0.85),
					NumberSequenceKeypoint.new(1, 0.26),
				})

				local sheen = Instance.new("Frame")
				sheen.Name = "LiquidSheen"
				sheen.Active = false
				sheen.Position = UDim2.new(0, -90, 0, 0)
				sheen.Size = UDim2.new(0, 92, 1, 0)
				sheen.Rotation = -12
				sheen.BackgroundColor3 = Color3.fromRGB(178, 219, 255)
				sheen.BackgroundTransparency = 0.95
				sheen.BorderSizePixel = 0
				sheen.ZIndex = panel.ZIndex
				sheen.Parent = overlay
				local sheenFade = Instance.new("UIGradient", sheen)
				sheenFade.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.45, 0.18),
					NumberSequenceKeypoint.new(0.55, 0.18),
					NumberSequenceKeypoint.new(1, 1),
				})
				task.spawn(function()
					while gui.Parent and sheen.Parent do
						if panel.Visible and gui.Enabled then
							sheen.Position = UDim2.new(0, -90, 0, 0)
							local sweep = TweenService:Create(
								sheen,
								TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								{ Position = UDim2.new(1, 60, 0, 0) }
							)
							sweep:Play()
							sweep.Completed:Wait()
						end
						task.wait(7)
					end
				end)

				-- Exterior soft shadow (sibling of the panel, 5 layers).
				if panel.Parent then
					shadow = Instance.new("Frame")
					shadow.Name = "GlassShadow"
					shadow.Active = false
					shadow.AnchorPoint = panel.AnchorPoint
					shadow.BackgroundTransparency = 1
					shadow.BorderSizePixel = 0
					shadow.ZIndex = panel.ZIndex - 1
					shadow.Visible = false
					shadow.Parent = panel.Parent
					for i = 1, 5 do
						local layer = Instance.new("Frame")
						layer.Name = "ShadowLayer"
						layer.Active = false
						layer.AnchorPoint = Vector2.new(0.5, 0.5)
						layer.Position = UDim2.new(0.5, 0, 0.5, 5)
						layer.Size = UDim2.new(1, i * 5, 1, i * 5)
						layer.BackgroundColor3 = Color3.fromRGB(4, 8, 18)
						layer.BackgroundTransparency = 0.96
						layer.BorderSizePixel = 0
						layer.Parent = shadow
						Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 22 + i * 2)
					end
					local function syncShadow()
						if not shadow.Parent then
							return
						end
						shadow.AnchorPoint = panel.AnchorPoint
						shadow.Position = panel.Position
						shadow.Size = panel.Size
						shadow.Visible = panel.Visible and gui.Enabled
					end
					connect(panel:GetPropertyChangedSignal("Position"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Size"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Visible"), syncShadow)
					connect(gui:GetPropertyChangedSignal("Enabled"), syncShadow)
					syncShadow()
				end
			end

			-- Floating/minimized buttons: glass + animated stroke, like the
			-- Cobalt floating button. Size/position are never touched.
			local floated = setmetatable({}, { __mode = "k" })
			local function maybeFloat(object)
				if floated[object] or cfg.Mode == "overlay" then
					return
				end
				if not object:IsA("GuiButton") then
					return
				end
				if panel and object:IsDescendantOf(panel) then
					local n = object.Name:lower()
					if not (n:find("float") or n:find("open") or n:find("show")) then
						return
					end
				end
				if depthOf(gui, object) > 3 then
					return
				end
				local w = math.max(object.AbsoluteSize.X, object.Size.X.Offset)
				local h = math.max(object.AbsoluteSize.Y, object.Size.Y.Offset)
				local n = object.Name:lower()
				local named = n:find("float") or n:find("open") or n:find("show") or n:find("mini")
				if not named and object.Parent ~= gui then
					return
				end
				if w > 110 or h > 110 then
					return
				end
				if object.BackgroundTransparency >= 0.95 and not named then
					return
				end
				floated[object] = true
				object.BackgroundColor3 = BG
				local stroke = glassSurface(object, PANEL_TRANS, 11, 0.18)
				addGlassFill(object)
				animateStroke(gui, stroke)
			end

			-- Card/container watcher. Only touches BackgroundTransparency
			-- when the script left it at 0 (or at our value); disabled/fade/
			-- overlay state values are never fought.
			local ourTrans = setmetatable({}, { __mode = "k" })
			local applying = setmetatable({}, { __mode = "k" })

			local function glassTransFor(object)
				local c = object.BackgroundColor3
				local size = object.AbsoluteSize
				local large = size.X >= 200 and size.Y >= 80
				if colorEq(c, CARD) then
					return CARD_TRANS
				elseif colorEq(c, CONTAINER) then
					return large and 0.55 or 0.7
				elseif colorEq(c, BG) then
					return large and 0.55 or 0.7
				elseif colorEq(c, PRIMARY) then
					if size.X >= 24 and size.Y >= 16 then
						return 0.28
					end
					return nil
				elseif colorEq(c, MUTED) then
					if size.X >= 24 and size.Y >= 12 and size.Y <= 40 then
						return 0.7
					end
					return nil
				end
				return nil
			end


			-- Seamless bars: a full-width header/footer bar (or sidebar)
			-- that is a direct child of the panel must not render as a
			-- solid strip over the glass panel (black TitleBar bug).
			-- Make its background fully transparent so the panel glass
			-- shows through; title/buttons on it stay untouched. Cover
			-- frames inside such a bar go transparent too.
			local bars = setmetatable({}, { __mode = "k" })
			local function isBar(object)
				if not panel or not object:IsA("Frame") then
					return false
				end
				local size = object.AbsoluteSize
				local psize = panel.AbsoluteSize
				if psize.X <= 0 or psize.Y <= 0 or size.X <= 0 then
					return false
				end
				if bars[object.Parent] and size.X >= psize.X * 0.9 then
					return true
				end
				if object.Parent ~= panel then
					return false
				end
				local pos = object.AbsolutePosition
				local ppos = panel.AbsolutePosition
				if size.X >= psize.X * 0.9 and size.Y <= 64 and size.Y >= 8 then
					local top = math.abs(pos.Y - ppos.Y) <= 3
					local bottom = math.abs((pos.Y + size.Y) - (ppos.Y + psize.Y)) <= 3
					if top or bottom then
						return true
					end
				end
				if size.Y >= psize.Y * 0.9 and size.X <= 72 and size.X >= 24 then
					return true
				end
				return false
			end

			local applyObject
			applyObject = function(object)
				if applying[object] or not object.Parent or cfg.Mode == "overlay" then
					return
				end
				if object == panel or object == shadow or floated[object] then
					return
				end
				if shadow and object:IsDescendantOf(shadow) then
					return
				end
				if overlay and object:IsDescendantOf(overlay) then
					return
				end
				if isBar(object) then
					bars[object] = true
					local cur = object.BackgroundTransparency
					if cur == 0 or cur == ourTrans[object] then
						object.BackgroundTransparency = 1
						ourTrans[object] = 1
						removeGlassFill(object)
					end
					return
				end
				applying[object] = true
				-- dex-style serialized GUIs use Color3.new floats; remap
				-- neutral dark surfaces at runtime (visual only).
				if RUNTIME_NEUTRAL and object.BackgroundTransparency == 0 then
					local c = object.BackgroundColor3
					local mx = math.max(c.R, c.G, c.B)
					local mn = math.min(c.R, c.G, c.B)
					if mx - mn < 0.14 and mx < 0.32 and not colorEq(c, BG) and not colorEq(c, CONTAINER) then
						object.BackgroundColor3 = mx <= 0.18 and BG or CONTAINER
					end
				end
				local target = glassTransFor(object)
				local current = object.BackgroundTransparency
				if target then
					if current == 0 or current == ourTrans[object] then
						if current ~= target then
							object.BackgroundTransparency = target
						end
						ourTrans[object] = target
						addGlassFill(object)
						local size = object.AbsoluteSize
						if size.X >= 48 and size.Y >= 22 then
							local corner = object:FindFirstChildOfClass("UICorner")
							if corner and corner.CornerRadius.Scale == 0 and corner.CornerRadius.Offset < 11 then
								corner.CornerRadius = UDim.new(0, 11)
							end
							local stroke = object:FindFirstChildOfClass("UIStroke")
							if stroke and (colorEq(stroke.Color, CARD) or colorEq(stroke.Color, STROKE_BLUE)) then
								stroke.Color = PRIMARY
								stroke.Transparency = 0.62
								addGlassEdge(stroke)
							end
						end
					end
				else
					if ourTrans[object] ~= nil and current == ourTrans[object] then
						object.BackgroundTransparency = 0
					end
					ourTrans[object] = nil
					removeGlassFill(object)
				end
				applying[object] = nil
			end

			local function applyStroke(stroke)
				if cfg.Mode == "overlay" then
					return
				end
				local parent = stroke.Parent
				if not parent or parent == panel or floated[parent] then
					return
				end
				if shadow and stroke:IsDescendantOf(shadow) then
					return
				end
				if overlay and stroke:IsDescendantOf(overlay) then
					return
				end
				local c = stroke.Color
				local mx = math.max(c.R, c.G, c.B)
				local mn = math.min(c.R, c.G, c.B)
				local neutral = mx - mn < 0.14
				if colorEq(c, CARD) or colorEq(c, STROKE_BLUE) or (neutral and mx < 0.6) or colorEq(c, Color3.new(1, 1, 1)) then
					stroke.Color = PRIMARY
					if stroke.Transparency == 0 then
						stroke.Transparency = 0.62
					end
					addGlassEdge(stroke)
				elseif not colorEq(c, PRIMARY) then
					local edge = stroke:FindFirstChild("GlassEdge")
					if edge then
						edge:Destroy()
					end
				end
			end

			local watched = setmetatable({}, { __mode = "k" })
			local function watch(inst)
				if watched[inst] then
					return
				end
				if inst:IsA("GuiObject") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("BackgroundColor3"), function()
						applyObject(inst)
					end)
					connect(inst:GetPropertyChangedSignal("BackgroundTransparency"), function()
						if inst.BackgroundTransparency == 0 then
							applyObject(inst)
						end
					end)
					connect(inst:GetPropertyChangedSignal("AbsoluteSize"), function()
						applyObject(inst)
						maybeFloat(inst)
					end)
					connect(inst.ChildAdded, function(child)
						if child:IsA("UIGradient") and child.Name ~= "GlassFill" then
							removeGlassFill(inst)
						end
					end)
					maybeFloat(inst)
					applyObject(inst)
					task.defer(function()
						maybeFloat(inst)
						applyObject(inst)
					end)
				elseif inst:IsA("UIStroke") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("Color"), function()
						applyStroke(inst)
					end)
					applyStroke(inst)
				end
			end

			for _, inst in ipairs(gui:GetDescendants()) do
				watch(inst)
			end
			connect(gui.DescendantAdded, watch)

			connect(gui.Destroying, function()
				registry.themed[gui] = nil
				for _, c in ipairs(connections) do
					pcall(function()
						c:Disconnect()
					end)
				end
				if shadow then
					shadow:Destroy()
				end
			end)

		end

		-- Theme IMMEDIATELY (no startup delay): card literals are light
		-- (219,232,255) and only become glass once transparency is applied,
		-- so any wait shows white buttons on first execute. The container
		-- watcher below catches GUIs created later / replacements in the
		-- same frame they are parented.
		for _, cfg in ipairs(GUI_CONFIG) do
			for _, container in ipairs(containers) do
				for _, child in ipairs(container:GetChildren()) do
					if guiMatches(child, cfg) then
						pcall(themeGui, child, cfg)
					end
				end
			end
			if not registry.watching[cfg.Name] then
				registry.watching[cfg.Name] = true
				for _, container in ipairs(containers) do
					container.DescendantAdded:Connect(function(inst)
						if guiMatches(inst, cfg) then
							pcall(themeGui, inst, cfg)
						end
					end)
				end
			end
		end
	end)
	-- Silent on failure by user request: no print/warn theme messages.
	local _ = ok
end)
