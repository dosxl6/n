-- [SIEXTHER] VIP UNIV Liquid Glass theme v8 (glass animation, NO blue-screen effect, layout-safe).
-- Same values as VIPUNIV.lua (palette, settings.Glass.surface/.card, GlassTint,
-- GlassFill, panel 0.48 / card 0.88, corner 22/11, sheen timing 1.7s Sine
-- every 7s, hover 0.84/0.88) BUT the sheen sweep is done by tweening the
-- GlassTint UIGradient Offset instead of a moving Frame:
--  * This finisher creates NO GuiObject at all (no Frame/Image/Text).
--    It only adds UIGradient / UICorner / UIStroke, which are NOT layout
--    items, so UIListLayout/UIGridLayout panels can never be scrambled.
--  * No screen effect, no lighting change, no descendant clipping, no Size /
--    Position / ZIndex changes, and no BackgroundColor3 property watcher
--    (nothing fights the original scripts, so toggles/states keep working).
--  * TextLabels/TextBoxes/ImageLabels are never restyled.
-- Singleton: only the first loaded copy runs; everything is pcall-guarded.
if getgenv and getgenv().SIEXTHER_VIP_GLASS_V8 then return end
if getgenv then getgenv().SIEXTHER_VIP_GLASS_V8 = true end
task.spawn(function()
    local TweenService = game:GetService("TweenService")

    -- ===== copied from VIPUNIV.lua: palette + Glass (screen-effect size omitted on purpose) =====
    local settings = {
        primaryColor = Color3.fromRGB(70, 130, 255),
        accentColor = Color3.fromRGB(100, 200, 255),
        bgColor = Color3.fromRGB(43, 62, 91),
        buttonColor = Color3.fromRGB(219, 232, 255),
        textColor = Color3.fromRGB(255, 255, 255)
    }
    settings.Glass = {
        panelTransparency = 0.48,
        cardTransparency = 0.88,
    }
    function settings.Glass.surface(object, transparency, radius, edge)
        object.BackgroundTransparency = transparency
        object.BorderSizePixel = 0
        local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
        corner.CornerRadius = UDim.new(0, radius)
        local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", object)
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = settings.primaryColor
        stroke.Thickness = radius >= 20 and 1.6 or 1
        stroke.Transparency = edge or 0.78
        if not stroke:FindFirstChild("GlassEdge") then
            local shine = Instance.new("UIGradient")
            shine.Name = "GlassEdge"
            shine.Rotation = 125
            shine.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
                ColorSequenceKeypoint.new(0.35, settings.primaryColor),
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
    end
    local function glassCard(object, radius)
        if not object:IsA("GuiObject") or object.BackgroundTransparency == 1 then return end
        object.BackgroundColor3 = settings.buttonColor
        settings.Glass.surface(object, settings.Glass.cardTransparency, radius, 0.62)
        if not object:FindFirstChild("GlassFill") then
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
        if object:IsA("TextButton") then
            object.AutoButtonColor = false
            object.MouseEnter:Connect(function()
                TweenService:Create(object, TweenInfo.new(0.16), {BackgroundTransparency = 0.84}):Play()
            end)
            object.MouseLeave:Connect(function()
                TweenService:Create(object, TweenInfo.new(0.2), {BackgroundTransparency = settings.Glass.cardTransparency}):Play()
            end)
        end
    end
    -- ===== end of copied theme code =====

    local function spread(c)
        return (math.max(c.R, math.max(c.G, c.B)) - math.min(c.R, math.min(c.G, c.B))) * 255
    end
    local function isBlue(c)
        return c.B > c.G + 0.08 and c.B > c.R + 0.08
    end
    local function isSemantic(c)
        return spread(c) > 60 and not isBlue(c)
    end
    local function absSize(obj)
        local ok, size = pcall(function() return obj.AbsoluteSize end)
        if ok and size then return size end
        return Vector2.new(0, 0)
    end
    local function compactRadius(size, maxRadius)
        local m = math.min(size.X, size.Y)
        if m <= 0 then return maxRadius end
        return math.max(4, math.min(maxRadius, math.floor(m / 3)))
    end
    -- Functional parts that must never be glassed: slider fills/knobs, toggle
    -- dots, status indicators, progress fills, check marks.
    local function isFunctionalPart(obj)
        local n = string.lower(obj.Name)
        return string.find(n, "fill", 1, true) or string.find(n, "knob", 1, true)
            or string.find(n, "thumb", 1, true) or string.find(n, "handle", 1, true)
            or string.find(n, "dot", 1, true) or string.find(n, "indicator", 1, true)
            or string.find(n, "checkmark", 1, true) or string.find(n, "progress", 1, true)
            or string.find(n, "sheen", 1, true) or string.find(n, "shadow", 1, true)
    end

    local mainPanels = {} -- [ScreenGui] = panel

    local function stylePanel(panel, gui)
        panel.BackgroundColor3 = settings.bgColor
        panel.BorderSizePixel = 0
        settings.Glass.surface(panel, settings.Glass.panelTransparency, 22, 0.18)
        if panel:GetAttribute("VIPGlassV8Panel") then return end
        panel:SetAttribute("VIPGlassV8Panel", true)
        -- GlassTint copied verbatim from VIPUNIV.
        local tint = panel:FindFirstChild("GlassTint")
        if not tint then
            tint = Instance.new("UIGradient")
            tint.Name = "GlassTint"
            tint.Rotation = 100
            tint.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
                ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
            })
            tint.Parent = panel
        end
        -- LiquidSheen, layout-safe version: the SAME 1.7s Sine sweep every
        -- 7s as VIPUNIV, but it tweens the tint gradient's Offset, so no
        -- moving Frame ever enters the panel or its layout.
        task.spawn(function()
            while panel.Parent do
                if panel.Visible and gui.Enabled then
                    tint.Offset = Vector2.new(-1, 0)
                    local sweep = TweenService:Create(tint,
                        TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                        {Offset = Vector2.new(1, 0)})
                    sweep:Play()
                    sweep.Completed:Wait()
                end
                task.wait(7)
            end
        end)
    end

    local function styleCard(obj)
        if obj:GetAttribute("VIPGlassV8") then return end
        if obj.BackgroundTransparency >= 0.99 then return end
        if isFunctionalPart(obj) then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        local size = absSize(obj)
        if size.X > 0 and (size.X < 40 or size.Y < 18) then return end
        obj:SetAttribute("VIPGlassV8", true)
        if isBlue(c) then
            -- Active/primary element: keep its blue exactly, glass edge only.
            local tr = obj.BackgroundTransparency
            settings.Glass.surface(obj, tr, compactRadius(size, 11), 0.62)
            obj.BackgroundColor3 = c
            obj.BackgroundTransparency = math.max(tr, 0.15)
            return
        end
        glassCard(obj, compactRadius(size, 11))
    end

    local styleObject
    styleObject = function(obj, gui)
        -- Only background-bearing containers/buttons. Labels, text boxes,
        -- images and scrolling frames are left exactly as authored.
        if not (obj:IsA("Frame") or obj:IsA("TextButton")) then return end
        local parent = obj.Parent
        local isPanel = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local size = absSize(obj)
            if size.X >= 110 and size.Y >= 55 then
                isPanel = true
            elseif not obj:GetAttribute("VIPGlassV8Retry") then
                obj:SetAttribute("VIPGlassV8Retry", true)
                task.delay(1, function()
                    if obj.Parent then pcall(styleObject, obj, gui) end
                end)
            end
        end
        if isPanel then
            if not mainPanels[gui] then mainPanels[gui] = obj end
            pcall(stylePanel, obj, gui)
        else
            pcall(styleCard, obj)
        end
    end

    local function rescan(gui)
        if not mainPanels[gui] then
            local best, bestArea = nil, 0
            for _, child in ipairs(gui:GetChildren()) do
                if child:IsA("Frame") then
                    local s = absSize(child)
                    if s.X >= 110 and s.Y >= 55 and s.X * s.Y > bestArea then
                        best, bestArea = child, s.X * s.Y
                    end
                end
            end
            if best then
                mainPanels[gui] = best
                pcall(stylePanel, best, gui)
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc, gui)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassV8Watch") then return end
        gui:SetAttribute("VIPGlassV8Watch", true)
        rescan(gui)
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc, gui)
        end)
    end

    local EXTRA_NAMES = {
        BypassGenUI = true, AntiLagFPSBooster = true, SuperRingPartsGUI = true,
        CrosshairHub_UI = true, HeavyWinds2GUI = true, PartOrbitBlackHoleGUI = true,
        AutoTranslateGUI = true, ESPPlayerGUI = true, ToFTargetSelector = true,
        RemoteFirer = true, BackgroundNotif = true, DraggableGui = true,
        Emoter = true, ExplorerSelections = true, FlyModernGUI = true,
        AutoWalkRecorder = true, ModernAudioScanner = true, DayCycleChanger = true,
        ServerBrowserGui = true, TeleportGUI = true,
    }
    local function isTarget(gui)
        if not gui:IsA("ScreenGui") or gui.Name == "SiextherIlhan" then return false end
        local up = string.upper(gui.Name)
        if string.find(up, "SIEXTHER", 1, true) or string.find(up, "SXTHR", 1, true)
            or string.find(up, "HANN", 1, true) or string.find(up, "ILHAN", 1, true) then
            return true
        end
        return EXTRA_NAMES[gui.Name] == true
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
    for _, root in ipairs(roots) do pcall(hookRoot, root) end
    for _ = 1, 5 do
        task.wait(2)
        for _, root in ipairs(roots) do pcall(sweep, root) end
    end
end)
-- [/SIEXTHER VIP UNIV v8]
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