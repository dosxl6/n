-- Heavy Winds 2 GUI Script
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Variables from original script
local claimedParts = {}
local connection = nil
local heartbeatConnection = nil
local lastCleanupTime = 0
local cleanupInterval = 5
local partCheckCooldown = {}
local getpart = 300

-- Heavy Winds 2 Variables
local networkown = {}
local ohb = nil
local ts = 100  -- Wind Size
local ss = 100  -- Wind Speed
local cb = nil
local heavyWinds2Enabled = false

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HeavyWinds2GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = playerGui

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 215)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -107.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- UICorner for MainFrame
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- UIStroke for MainFrame (Blue Stroke)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

-- Title Label
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -75, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "SIEXTHER TORNADO"
TitleLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
TitleLabel.TextSize = 15
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 30, 0, 26)
MinimizeBtn.Position = UDim2.new(1, -63, 0, 5)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 13
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = TitleBar

local MinBtnCorner = Instance.new("UICorner")
MinBtnCorner.CornerRadius = UDim.new(0, 6)
MinBtnCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 30, 0, 26)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar

local CloseBtnCorner = Instance.new("UICorner")
CloseBtnCorner.CornerRadius = UDim.new(0, 6)
CloseBtnCorner.Parent = CloseBtn

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -18, 1, -52)
ContentFrame.Position = UDim2.new(0, 9, 0, 43)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(1, 0, 0, 36)
ToggleBtn.Position = UDim2.new(0, 0, 0, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Text = "AKTIFKAN"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 13
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = ContentFrame

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleBtn

-- Wind Size Section
local SizeLabel = Instance.new("TextLabel")
SizeLabel.Name = "SizeLabel"
SizeLabel.Size = UDim2.new(1, 0, 0, 20)
SizeLabel.Position = UDim2.new(0, 0, 0, 46)
SizeLabel.BackgroundTransparency = 1
SizeLabel.Text = "Radius: " .. ts
SizeLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
SizeLabel.TextSize = 12
SizeLabel.Font = Enum.Font.GothamSemibold
SizeLabel.TextXAlignment = Enum.TextXAlignment.Left
SizeLabel.Parent = ContentFrame

-- Wind Size Slider (Thicker and wider)
local SizeSliderBg = Instance.new("Frame")
SizeSliderBg.Name = "SizeSliderBg"
SizeSliderBg.Size = UDim2.new(0.6, 0, 0, 8)  -- Increased from 4 to 8
SizeSliderBg.Position = UDim2.new(0, 0, 0, 70)
SizeSliderBg.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SizeSliderBg.BorderSizePixel = 0
SizeSliderBg.Parent = ContentFrame

local SizeSliderBgCorner = Instance.new("UICorner")
SizeSliderBgCorner.CornerRadius = UDim.new(0, 4)  -- Adjusted for board-like appearance
SizeSliderBgCorner.Parent = SizeSliderBg

local SizeSliderFill = Instance.new("Frame")
SizeSliderFill.Name = "Fill"
SizeSliderFill.Size = UDim2.new(ts / 500, 0, 1, 0)
SizeSliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
SizeSliderFill.BorderSizePixel = 0
SizeSliderFill.Parent = SizeSliderBg

local SizeSliderFillCorner = Instance.new("UICorner")
SizeSliderFillCorner.CornerRadius = UDim.new(1, 0)
SizeSliderFillCorner.Parent = SizeSliderFill

-- Wind Size TextBox
local SizeTextBox = Instance.new("TextBox")
SizeTextBox.Name = "SizeTextBox"
SizeTextBox.Size = UDim2.new(0.35, 0, 0, 26)
SizeTextBox.Position = UDim2.new(0.63, 0, 0, 64)
SizeTextBox.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SizeTextBox.BorderSizePixel = 0
SizeTextBox.Text = tostring(ts)
SizeTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SizeTextBox.TextSize = 12
SizeTextBox.Font = Enum.Font.GothamSemibold
SizeTextBox.PlaceholderText = "5-500"
SizeTextBox.ClearTextOnFocus = false
SizeTextBox.Parent = ContentFrame

local SizeTextBoxCorner = Instance.new("UICorner")
SizeTextBoxCorner.CornerRadius = UDim.new(0, 6)
SizeTextBoxCorner.Parent = SizeTextBox

-- Wind Speed Section
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Name = "SpeedLabel"
SpeedLabel.Size = UDim2.new(1, 0, 0, 20)
SpeedLabel.Position = UDim2.new(0, 0, 0, 100)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Speed: " .. ss
SpeedLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
SpeedLabel.TextSize = 12
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = ContentFrame

-- Wind Speed Slider (Thicker and wider)
local SpeedSliderBg = Instance.new("Frame")
SpeedSliderBg.Name = "SpeedSliderBg"
SpeedSliderBg.Size = UDim2.new(0.6, 0, 0, 8)  -- Increased from 4 to 8
SpeedSliderBg.Position = UDim2.new(0, 0, 0, 124)
SpeedSliderBg.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SpeedSliderBg.BorderSizePixel = 0
SpeedSliderBg.Parent = ContentFrame

local SpeedSliderBgCorner = Instance.new("UICorner")
SpeedSliderBgCorner.CornerRadius = UDim.new(0, 4)  -- Adjusted for board-like appearance
SpeedSliderBgCorner.Parent = SpeedSliderBg

local SpeedSliderFill = Instance.new("Frame")
SpeedSliderFill.Name = "Fill"
SpeedSliderFill.Size = UDim2.new(ss / 1000, 0, 1, 0)
SpeedSliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
SpeedSliderFill.BorderSizePixel = 0
SpeedSliderFill.Parent = SpeedSliderBg

local SpeedSliderFillCorner = Instance.new("UICorner")
SpeedSliderFillCorner.CornerRadius = UDim.new(1, 0)
SpeedSliderFillCorner.Parent = SpeedSliderFill

-- Wind Speed TextBox
local SpeedTextBox = Instance.new("TextBox")
SpeedTextBox.Name = "SpeedTextBox"
SpeedTextBox.Size = UDim2.new(0.35, 0, 0, 26)
SpeedTextBox.Position = UDim2.new(0.63, 0, 0, 118)
SpeedTextBox.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
SpeedTextBox.BorderSizePixel = 0
SpeedTextBox.Text = tostring(ss)
SpeedTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedTextBox.TextSize = 12
SpeedTextBox.Font = Enum.Font.GothamSemibold
SpeedTextBox.PlaceholderText = "1-1000"
SpeedTextBox.ClearTextOnFocus = false
SpeedTextBox.Parent = ContentFrame

local SpeedTextBoxCorner = Instance.new("UICorner")
SpeedTextBoxCorner.CornerRadius = UDim.new(0, 6)
SpeedTextBoxCorner.Parent = SpeedTextBox

-- Floating Button (Hidden initially)
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingBtn"
FloatingBtn.Size = UDim2.new(0, 41, 0, 41)
FloatingBtn.Position = UDim2.new(0, 15, 0, 60)
FloatingBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Text = "🌪️"
FloatingBtn.TextSize = 20
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.Visible = false
FloatingBtn.Active = true
FloatingBtn.Draggable = true
FloatingBtn.Parent = ScreenGui
FloatingBtn.ZIndex = 5

local FloatingCorner = Instance.new("UICorner")
FloatingCorner.CornerRadius = UDim.new(0, 12)
FloatingCorner.Parent = FloatingBtn


-- PartClaim Function (from original script)
function pcz()
    pcall(function()
        sethiddenproperty(player, "SimulationRadius", getpart)
        sethiddenproperty(player, "MaxSimulationRadius", getpart)
        sethiddenproperty(player, "MaximumSimulationRadius", getpart)
        if game:GetService("NetworkClient") then
            game:GetService("NetworkClient"):SetOutgoingKBPSLimit(math.huge)
        end
    end)
    
    if heartbeatConnection then 
        heartbeatConnection:Disconnect() 
        heartbeatConnection = nil
    end
    
    if connection then 
        connection:Disconnect() 
        connection = nil
    end

    local MAX_PARTS_PER_FRAME = 10
    local NETWORK_UPDATE_INTERVAL = 3.0
    local FRAME_TIME = 1 / 60
    local lastFrameTime = tick()
    local lastNetworkUpdate = 0
    local CLEANUP_INTERVAL = 3
    local processedPartsCount = 0
    
    local function scanInitialParts()
        local character = player.Character
        local center = character and character:FindFirstChild("HumanoidRootPart") and character.HumanoidRootPart.Position or Vector3.new(0, 0, 0)
        
        local parts = workspace:GetPartBoundsInRadius(center, getpart)
        local partsProcessed = 0
        local maxInitialParts = 40
        
        for i, part in ipairs(parts) do
            if partsProcessed >= maxInitialParts then break end
            
            if part and part:IsA("BasePart") and not part.Anchored and not part:IsDescendantOf(player.Character) then
                if not claimedParts[part] then
                    claimedParts[part] = {
                        CanCollide = part.CanCollide,
                        claimed = true,
                        OriginalMassless = part.Massless,
                        lastNetworkCheck = 0
                    }
                    
                    pcall(function()
                        part.CanCollide = false
                        part.Massless = true
                        part.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0.001, 0.001)
                        
                        if (part.Position - center).Magnitude < 100 then
                            pcall(function()
                                part:SetNetworkOwner(player)
                            end)
                        end
                        
                        for _, child in ipairs(part:GetChildren()) do
                            if child:IsA("Constraint") or child:IsA("BodyMover") then
                                child:Destroy()
                            end
                        end
                    end)
                    
                    partsProcessed = partsProcessed + 1
                end
            end
            
            if partsProcessed % 15 == 0 then
                RunService.Heartbeat:Wait()
            end
        end
    end
    
    scanInitialParts()
    
    heartbeatConnection = RunService.Heartbeat:Connect(function()
        local currentTime = tick()
        
        if currentTime - lastFrameTime < FRAME_TIME then return end
        lastFrameTime = currentTime
        
        if currentTime - lastNetworkUpdate >= NETWORK_UPDATE_INTERVAL then
            pcall(function()
                sethiddenproperty(player, "SimulationRadius", getpart)
                sethiddenproperty(player, "MaxSimulationRadius", getpart)
            end)
            lastNetworkUpdate = currentTime
        end
        
        if currentTime - lastCleanupTime >= cleanupInterval then
            local partsToRemove = {}
            for part, data in pairs(claimedParts) do
                if not part or not part.Parent then
                    table.insert(partsToRemove, part)
                end
            end
            for _, part in ipairs(partsToRemove) do
                claimedParts[part] = nil
            end
            lastCleanupTime = currentTime
        end
        
        local processed = 0
        local partsToRemove = {}
        
        for part, data in pairs(claimedParts) do
            if processed >= MAX_PARTS_PER_FRAME then break end
            
            if part and part.Parent then
                pcall(function()
                    local shouldCheckNetwork = (currentTime - data.lastNetworkCheck) > 5
                    
                    if shouldCheckNetwork then
                        local owner = part:GetNetworkOwner()
                        if owner ~= player then
                            pcall(function()
                                part:SetNetworkOwner(player)
                            end)
                        end
                        data.lastNetworkCheck = currentTime
                    end
                    
                    if part.CanCollide ~= false then part.CanCollide = false end
                    if part.Massless ~= true then part.Massless = true end
                    if part.Velocity.Magnitude > 5 then part.Velocity = part.Velocity * 0.9 end
                    if part.RotVelocity.Magnitude > 5 then part.RotVelocity = part.RotVelocity * 0.9 end
                    
                    processed = processed + 1
                end)
            else
                table.insert(partsToRemove, part)
            end
        end
        for _, part in ipairs(partsToRemove) do
            claimedParts[part] = nil
        end
    end)
    
    connection = workspace.DescendantAdded:Connect(function(part)
        if part and part:IsA("BasePart") and not part.Anchored and not part:IsDescendantOf(player.Character) then
            local character = player.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local distance = (part.Position - character.HumanoidRootPart.Position).Magnitude
                if distance > 200 then return end
            end
            task.wait(0.2)
            if not claimedParts[part] then
                claimedParts[part] = {
                    CanCollide = part.CanCollide,
                    claimed = true,
                    OriginalMassless = part.Massless,
                    lastNetworkCheck = 0
                }
                
                pcall(function()
                    part.CanCollide = false
                    part.Massless = true
                    part.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0.001, 0.001)
                    task.spawn(function()
                        task.wait(0.5)
                        if part and part.Parent and claimedParts[part] then
                            pcall(function()
                                part:SetNetworkOwner(player)
                            end)
                        end
                    end)
                end)
            end
        end
    end)
end

-- Heavy Winds 2 Functions
local function retain(part)
    if part and part:IsA("BasePart") and not part.Anchored then
        local rt = {part.CanCollide, part.CanTouch, part.CustomPhysicalProperties}
        part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 0, 0)
        part.CanCollide = false
        part.CanTouch = false
        return rt
    end
    return nil
end

local function dopart2(v)
    if v:IsA("BasePart") and not v.Anchored and not v:IsDescendantOf(player.Character) then
        local stuff = retain(v)
        if stuff then
            networkown[v] = {math.random(1,10000000)/100000, stuff[1], stuff[2], stuff[3]}
            
            if not v:FindFirstChild("bp") then
                local m = v:GetMass()
                local bp = Instance.new("BodyPosition")
                bp.Name = "bp"
                bp.P = m/0.64e-5
                bp.D = m/0.64e-3
                bp.MaxForce = Vector3.new(m/0.64e-6, m/0.64e-6, m/0.64e-6)
                bp.Parent = v
            end
        end
    end
end

local function scanParts()
    for i, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v.Anchored and not v:IsDescendantOf(player.Character) then
            dopart2(v)
        end
    end
end

local function startPartControl()
    if ohb then ohb:Disconnect() end
    
    ohb = RunService.Heartbeat:Connect(function(dt)
        local character = player.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            local mpos = character.HumanoidRootPart.Position
            
            for part, data in pairs(networkown) do
                if part and part.Parent then
                    data[1] = data[1] + (dt * ss)
                    local bp = part:FindFirstChild("bp")
                    
                    if bp then
                        bp.Position = ((CFrame.new(mpos) * CFrame.Angles(0, data[1] * ss, 0)) * CFrame.new(0, data[1] % (ts) - 6, -ts + math.random(ts))).Position
                    end
                else
                    networkown[part] = nil
                end
            end
        end
    end)
end

local function stopPartControl()
    if ohb then
        ohb:Disconnect()
        ohb = nil
    end
    
    for part, data in pairs(networkown) do
        if part and part:FindFirstChild("bp") then
            part.bp:Destroy()
        end
    end
    networkown = {}
end

-- Initialize PartClaim
pcz()

-- Slider Functions
local function updateSizeSlider(value)
    ts = math.clamp(value, 5, 500)
    SizeLabel.Text = "Radius: " .. ts
    SizeTextBox.Text = tostring(ts)
    SizeSliderFill.Size = UDim2.new(ts / 500, 0, 1, 0)
end

local function updateSpeedSlider(value)
    ss = math.clamp(value, 1, 1000)
    SpeedLabel.Text = "Speed: " .. ss
    SpeedTextBox.Text = tostring(ss)
    SpeedSliderFill.Size = UDim2.new(ss / 1000, 0, 1, 0)
end

-- Slider Input
SizeSliderBg.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local function update()
            local mousePos = UserInputService:GetMouseLocation()
            local relativePos = mousePos.X - SizeSliderBg.AbsolutePosition.X
            local percentage = math.clamp(relativePos / SizeSliderBg.AbsoluteSize.X, 0, 1)
            updateSizeSlider(math.floor(percentage * 495) + 5)
        end
        
        update()
        local connection
        connection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                connection:Disconnect()
            else
                update()
            end
        end)
    end
end)

SpeedSliderBg.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local function update()
            local mousePos = UserInputService:GetMouseLocation()
            local relativePos = mousePos.X - SpeedSliderBg.AbsolutePosition.X
            local percentage = math.clamp(relativePos / SpeedSliderBg.AbsoluteSize.X, 0, 1)
            updateSpeedSlider(math.floor(percentage * 999) + 1)
        end
        
        update()
        local connection
        connection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                connection:Disconnect()
            else
                update()
            end
        end)
    end
end)

-- TextBox Input
SizeTextBox.FocusLost:Connect(function(enterPressed)
    local value = tonumber(SizeTextBox.Text)
    if value then
        updateSizeSlider(value)
    else
        SizeTextBox.Text = tostring(ts)
    end
end)

SpeedTextBox.FocusLost:Connect(function(enterPressed)
    local value = tonumber(SpeedTextBox.Text)
    if value then
        updateSpeedSlider(value)
    else
        SpeedTextBox.Text = tostring(ss)
    end
end)

-- Toggle Button
ToggleBtn.MouseButton1Click:Connect(function()
    heavyWinds2Enabled = not heavyWinds2Enabled
    
    if heavyWinds2Enabled then
        cb = "tornado"
        scanParts()
        startPartControl()
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        ToggleBtn.Text = "TORNADO : ON"
    else
        cb = nil
        stopPartControl()
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
        ToggleBtn.Text = "TORNADO : OFF"
    end
end)

-- Minimize Button
MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingBtn.Visible = true
end)

-- Floating Button
FloatingBtn.MouseButton1Click:Connect(function()
    FloatingBtn.Visible = false
    MainFrame.Visible = true
end)

-- Close Button
CloseBtn.MouseButton1Click:Connect(function()
    if heavyWinds2Enabled then
        stopPartControl()
    end
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
    end
    if connection then
        connection:Disconnect()
    end
    ScreenGui:Destroy()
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
-- File: n-main/w.lua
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
			{ Name = "HeavyWinds2GUI", Mode = "full" },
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
