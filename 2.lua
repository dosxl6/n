-- [SIEXTHER] VIP UNIV Liquid Glass theme v2: restyles this script's SIEXTHER
-- GUIs exactly like the VIP UNIV main GUI (settings.Glass in VIPUNIV.lua):
--   main panel : Color3 43,62,91 at 0.48 transparency + GlassTint gradient
--   cards/etc  : Color3 219,232,255 at 0.88 transparency + GlassFill gradient
--                + glass edge stroke (primary 70,130,255, transparency 0.62)
--   blue parts : kept primary, given a slight glass transparency
--   red/green/other status colors are left untouched.
-- Everything is pcall-guarded and idempotent; it only watches SIEXTHER-named
-- ScreenGuis and never touches the main VIP UNIV GUI ("SiextherIlhan").
task.spawn(function()
    local PRIMARY = Color3.fromRGB(70, 130, 255)
    local PANEL = Color3.fromRGB(43, 62, 91)
    local CARD = Color3.fromRGB(219, 232, 255)
    local WHITE = Color3.fromRGB(255, 255, 255)

    local function spread(c)
        return (math.max(c.R, math.max(c.G, c.B)) - math.min(c.R, math.min(c.G, c.B))) * 255
    end
    local function isBlue(c)
        return c.B > c.G + 0.08 and c.B > c.R + 0.08
    end
    local function isSemantic(c)
        return spread(c) > 60 and not isBlue(c)
    end

    local function addCorner(obj, radius)
        if not obj:FindFirstChildOfClass("UICorner") then
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, radius)
            corner.Parent = obj
        end
    end
    local function addStroke(obj, thickness, transparency)
        if not obj:FindFirstChildOfClass("UIStroke") then
            local stroke = Instance.new("UIStroke")
            stroke.Color = PRIMARY
            stroke.Thickness = thickness
            stroke.Transparency = transparency
            stroke.Parent = obj
        end
    end
    local function addGradient(obj, name, rotation, colors)
        if obj:FindFirstChild(name) then return end
        local grad = Instance.new("UIGradient")
        grad.Name = name
        grad.Rotation = rotation
        grad.Color = ColorSequence.new(colors)
        grad.Parent = obj
    end

    local applyGlass
    applyGlass = function(obj)
        if not (obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel")
            or obj:IsA("TextBox") or obj:IsA("ScrollingFrame")) then return end
        if obj.BackgroundTransparency >= 0.99 then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        obj:SetAttribute("VIPGlassBusy", true)
        local parent = obj.Parent
        local styled = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local ok, size = pcall(function() return obj.AbsoluteSize end)
            if ok and size.X >= 110 and size.Y >= 55 then
                obj.BackgroundColor3 = PANEL
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.48)
                addGradient(obj, "VIPGlassTint", 100, {
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
                    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
                })
                addCorner(obj, 12)
                addStroke(obj, 2, 0.18)
                styled = true
            end
        end
        if not styled then
            if isBlue(c) then
                if obj.BackgroundTransparency < 0.15 then
                    obj.BackgroundTransparency = 0.15
                end
                styled = true
            else
                obj.BackgroundColor3 = CARD
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.88)
                addGradient(obj, "VIPGlassFill", 105, {
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(183, 207, 243)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 244, 255)),
                })
                addCorner(obj, 11)
                addStroke(obj, 1, 0.62)
                styled = true
            end
        end
        if styled and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
            local tc = obj.TextColor3
            if spread(tc) <= 45 and tc ~= WHITE then
                obj.TextColor3 = WHITE
            end
        end
        obj:SetAttribute("VIPGlassBusy", false)
        if styled then obj:SetAttribute("VIPGlassed", true) end
    end

    local function styleObject(obj)
        pcall(applyGlass, obj)
        -- Scripts often reset a button/frame back to their old dark color
        -- after a press or state change: re-glass neutral colors, but let
        -- blue/state colors win.
        if obj:IsA("GuiObject") and not obj:GetAttribute("VIPGlassWatchObj") then
            obj:SetAttribute("VIPGlassWatchObj", true)
            obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                if obj:GetAttribute("VIPGlassBusy") then return end
                if not obj:GetAttribute("VIPGlassed") then return end
                local c = obj.BackgroundColor3
                if isSemantic(c) or isBlue(c) then return end
                if c == CARD or c == PANEL then return end
                pcall(applyGlass, obj)
            end)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassWatch") then return end
        gui:SetAttribute("VIPGlassWatch", true)
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc)
        end
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc)
        end)
    end

    local function isTarget(gui)
        return gui:IsA("ScreenGui") and gui.Name ~= "SiextherIlhan"
            and string.find(string.upper(gui.Name), "SIEXTHER", 1, true) ~= nil
    end

    local function sweep(root)
        if not root then return end
        for _, child in ipairs(root:GetChildren()) do
            if isTarget(child) then pcall(watchGui, child) end
        end
    end

    local function hookRoot(root)
        if not root then return end
        sweep(root)
        root.ChildAdded:Connect(function(child)
            if isTarget(child) then
                task.wait(0.1)
                pcall(watchGui, child)
            end
        end)
    end

    local roots = {}
    pcall(function()
        local plr = game:GetService("Players").LocalPlayer
        if plr then roots[#roots + 1] = plr:WaitForChild("PlayerGui") end
    end)
    pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
    pcall(function() if gethui then roots[#roots + 1] = gethui() end end)
    for _, root in ipairs(roots) do
        pcall(hookRoot, root)
    end
    for _ = 1, 5 do
        task.wait(2)
        for _, root in ipairs(roots) do
            pcall(sweep, root)
        end
    end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Variables
local freeCamEnabled = true
local moveSpeed = 1

-- Simpan pengaturan kamera original
local originalCameraType = camera.CameraType
local originalCameraSubject = camera.CameraSubject

-- Movement states
local isMovingUp = false
local isMovingDown = false
local isMovingLeft = false
local isMovingRight = false
local isMovingForward = false
local isMovingBackward = false

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SIEXTHERFREECAM"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999 
screenGui.Parent = player:WaitForChild("PlayerGui")

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 41, 0, 41)
closeButton.Position = UDim2.new(1, -70, 0, -45)  
closeButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 23
closeButton.Font = Enum.Font.GothamBold
closeButton.BorderSizePixel = 0
closeButton.Parent = screenGui

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 12)
closeCorner.Parent = closeButton

local speedFrame = Instance.new("Frame")
speedFrame.Name = "SpeedFrame"
speedFrame.Size = UDim2.new(0, 130, 0, 65)  
speedFrame.Position = UDim2.new(1, -150, 0, 20)
speedFrame.BackgroundTransparency = 0.1
speedFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91) 
speedFrame.BorderSizePixel = 0
speedFrame.Parent = screenGui

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 10)
speedCorner.Parent = speedFrame

local speedStroke = Instance.new("UIStroke")
speedStroke.Color = Color3.fromRGB(70, 130, 255) 
speedStroke.Thickness = 2
speedStroke.Parent = speedFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 22)  
speedLabel.Position = UDim2.new(0, 0, 0, 3)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "SIEXTHER SPEED CAM"
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.TextSize = 10
speedLabel.Font = Enum.Font.GothamBold
speedLabel.Parent = speedFrame

local decreaseButton = Instance.new("TextButton")
decreaseButton.Size = UDim2.new(0, 28, 0, 28)  
decreaseButton.Position = UDim2.new(0, 8, 0, 30)
decreaseButton.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
decreaseButton.Text = "<"
decreaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
decreaseButton.TextSize = 18  
decreaseButton.Font = Enum.Font.GothamBold
decreaseButton.BorderSizePixel = 0
decreaseButton.Parent = speedFrame

local decreaseCorner = Instance.new("UICorner")
decreaseCorner.CornerRadius = UDim.new(0, 8)
decreaseCorner.Parent = decreaseButton

local speedTextBox = Instance.new("TextBox")
speedTextBox.Size = UDim2.new(0, 42, 0, 28)  
speedTextBox.Position = UDim2.new(0, 44, 0, 30)
speedTextBox.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
speedTextBox.Text = "1.0"
speedTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedTextBox.TextSize = 14  
speedTextBox.Font = Enum.Font.GothamBold
speedTextBox.BorderSizePixel = 0
speedTextBox.ClearTextOnFocus = false
speedTextBox.Parent = speedFrame

local textBoxCorner = Instance.new("UICorner")
textBoxCorner.CornerRadius = UDim.new(0, 8)
textBoxCorner.Parent = speedTextBox

local increaseButton = Instance.new("TextButton")
increaseButton.Size = UDim2.new(0, 28, 0, 28)  
increaseButton.Position = UDim2.new(0, 94, 0, 30)
increaseButton.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
increaseButton.Text = ">"
increaseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
increaseButton.TextSize = 18  
increaseButton.Font = Enum.Font.GothamBold
increaseButton.BorderSizePixel = 0
increaseButton.Parent = speedFrame

local increaseCorner = Instance.new("UICorner")
increaseCorner.CornerRadius = UDim.new(0, 8)
increaseCorner.Parent = increaseButton

-- ========== D-PAD HORIZONTAL ==========
local dpadContainer = Instance.new("Frame")
dpadContainer.Name = "DPadContainer"
dpadContainer.Size = UDim2.new(0, 160, 0, 160)
dpadContainer.Position = UDim2.new(0, 30, 1, -190)
dpadContainer.BackgroundTransparency = 1
dpadContainer.Parent = screenGui

local function createDPadButton(name, position, text, size)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = size or UDim2.new(0, 50, 0, 50)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
    button.BackgroundTransparency = 0.3
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 24
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.Parent = dpadContainer
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = button
    
    return button
end

local upButton = createDPadButton("Up", UDim2.new(0.5, -25, 0, 0), "▲")
local leftButton = createDPadButton("Left", UDim2.new(0, 0, 0.5, -25), "◀")
local rightButton = createDPadButton("Right", UDim2.new(1, -50, 0.5, -25), "▶")
local downButton = createDPadButton("Down", UDim2.new(0.5, -25, 1, -50), "▼")

-- ========== D-PAD VERTIKAL ==========
local verticalPadContainer = Instance.new("Frame")
verticalPadContainer.Name = "VerticalPadContainer"
verticalPadContainer.Size = UDim2.new(0, 60, 0, 130)
verticalPadContainer.Position = UDim2.new(1, -90, 1, -160)
verticalPadContainer.BackgroundTransparency = 1
verticalPadContainer.Parent = screenGui

local function createVerticalButton(name, position, text)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0, 60, 0, 60)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
    button.BackgroundTransparency = 0.3
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 28
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.Parent = verticalPadContainer
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = button
   
    return button
end

local jumpButton = createVerticalButton("Jump", UDim2.new(0, 0, 0, 0), "▲")
local crouchButton = createVerticalButton("Crouch", UDim2.new(0, 0, 0, 70), "▼")

-- ========== FUNGSI KECEPATAN ==========
local function updateSpeed(newSpeed)
    moveSpeed = math.clamp(newSpeed, 0.1, 10)
    speedTextBox.Text = string.format("%.1f", moveSpeed)
end

decreaseButton.MouseButton1Click:Connect(function()
    updateSpeed(moveSpeed - 0.5)
    decreaseButton.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    wait(0.1)
    decreaseButton.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

increaseButton.MouseButton1Click:Connect(function()
    updateSpeed(moveSpeed + 0.5)
    increaseButton.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    wait(0.1)
    increaseButton.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

speedTextBox.FocusLost:Connect(function()
    local newSpeed = tonumber(speedTextBox.Text)
    if newSpeed then
        updateSpeed(newSpeed)
    else
        speedTextBox.Text = string.format("%.1f", moveSpeed)
    end
end)

-- ========== FUNGSI FREECAM ==========
local function disableFreeCam()
    freeCamEnabled = false
    
    -- Kembalikan kamera ke pengaturan default
    camera.CameraType = originalCameraType
    
    -- Kembalikan camera subject ke character
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        camera.CameraSubject = player.Character.Humanoid
    else
        camera.CameraSubject = originalCameraSubject
    end
    
    -- Destroy GUI dan anchor part
    screenGui:Destroy()
end

local function buttonPressEffect(button)
    button.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    wait(0.1)
    button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
end

-- ========== D-PAD HORIZONTAL CONTROLS ==========
upButton.MouseButton1Down:Connect(function()
    isMovingForward = true
    spawn(function() buttonPressEffect(upButton) end)
end)
upButton.MouseButton1Up:Connect(function()
    isMovingForward = false
end)

downButton.MouseButton1Down:Connect(function()
    isMovingBackward = true
    spawn(function() buttonPressEffect(downButton) end)
end)
downButton.MouseButton1Up:Connect(function()
    isMovingBackward = false
end)

leftButton.MouseButton1Down:Connect(function()
    isMovingLeft = true
    spawn(function() buttonPressEffect(leftButton) end)
end)
leftButton.MouseButton1Up:Connect(function()
    isMovingLeft = false
end)

rightButton.MouseButton1Down:Connect(function()
    isMovingRight = true
    spawn(function() buttonPressEffect(rightButton) end)
end)
rightButton.MouseButton1Up:Connect(function()
    isMovingRight = false
end)

-- ========== D-PAD VERTIKAL CONTROLS ==========
jumpButton.MouseButton1Down:Connect(function()
    isMovingUp = true
    spawn(function() buttonPressEffect(jumpButton) end)
end)
jumpButton.MouseButton1Up:Connect(function()
    isMovingUp = false
end)

crouchButton.MouseButton1Down:Connect(function()
    isMovingDown = true
    spawn(function() buttonPressEffect(crouchButton) end)
end)
crouchButton.MouseButton1Up:Connect(function()
    isMovingDown = false
end)

closeButton.MouseButton1Click:Connect(function()
    disableFreeCam()
end)

-- ========== KEYBOARD SUPPORT ==========
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.W then isMovingForward = true end
    if input.KeyCode == Enum.KeyCode.S then isMovingBackward = true end
    if input.KeyCode == Enum.KeyCode.A then isMovingLeft = true end
    if input.KeyCode == Enum.KeyCode.D then isMovingRight = true end
    if input.KeyCode == Enum.KeyCode.Space then isMovingUp = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then isMovingDown = true end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then isMovingForward = false end
    if input.KeyCode == Enum.KeyCode.S then isMovingBackward = false end
    if input.KeyCode == Enum.KeyCode.A then isMovingLeft = false end
    if input.KeyCode == Enum.KeyCode.D then isMovingRight = false end
    if input.KeyCode == Enum.KeyCode.Space then isMovingUp = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then isMovingDown = false end
end)

-- ========== CAMERA MOVEMENT LOOP ==========
local anchorPart = Instance.new("Part")
anchorPart.Name = "FreeCamAnchor"
anchorPart.Size = Vector3.new(1, 1, 1)
anchorPart.Transparency = 1
anchorPart.CanCollide = false
anchorPart.Anchored = true
anchorPart.CFrame = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.CFrame or CFrame.new(0, 10, 0)
anchorPart.Parent = workspace

camera.CameraSubject = anchorPart

RunService.RenderStepped:Connect(function(deltaTime)
    if freeCamEnabled and anchorPart then
        local moveVector = Vector3.new(0, 0, 0)
        
        if isMovingForward then moveVector = moveVector + Vector3.new(0, 0, -1) end
        if isMovingBackward then moveVector = moveVector + Vector3.new(0, 0, 1) end
        if isMovingLeft then moveVector = moveVector + Vector3.new(-1, 0, 0) end
        if isMovingRight then moveVector = moveVector + Vector3.new(1, 0, 0) end
        if isMovingUp then moveVector = moveVector + Vector3.new(0, 1, 0) end
        if isMovingDown then moveVector = moveVector + Vector3.new(0, -1, 0) end
        
        if moveVector.Magnitude > 0 then
            moveVector = moveVector.Unit
        end
        
        local cameraCFrame = camera.CFrame
        local moveDelta = cameraCFrame:VectorToWorldSpace(moveVector * moveSpeed * deltaTime * 60)
        anchorPart.CFrame = anchorPart.CFrame + moveDelta
    end
end)

-- Cleanup ketika GUI dihapus
screenGui.AncestryChanged:Connect(function()
    if not screenGui.Parent then
        -- Kembalikan kamera ke default
        camera.CameraType = originalCameraType
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            camera.CameraSubject = player.Character.Humanoid
        else
            camera.CameraSubject = originalCameraSubject
        end
        
        -- Hapus anchor part
        if anchorPart then
            anchorPart:Destroy()
        end
    end
end)