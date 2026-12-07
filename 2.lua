-- [SIEXTHER] VIP UNIV Liquid Glass theme v4 (compact fix).
-- Theme values/functions are copied from VIPUNIV.lua (settings palette,
-- settings.Glass.surface / .card, GlassTint, LiquidInnerRim, LiquidSheen,
-- GlassShadow, Blur "Ilhan"), but applied compact-safely:
--  * Rim/Sheen frames are only added to panels WITHOUT a UI layout object
--    (in VIPUNIV the panel has none; adding Frames to a layout panel would
--    scramble its layout), and only to ONE main panel per ScreenGui.
--  * Tiny/thin elements (bars, dots, dividers, slider fills) are skipped;
--    small elements are only recolored, no corner/stroke/gradient added.
--  * Corner radius scales with element size instead of forcing 11/22.
--  * ScrollingFrame backgrounds are left as authored.
-- Singleton: only the first loaded copy runs; everything is pcall-guarded.
if getgenv and getgenv().SIEXTHER_VIP_GLASS_V4 then return end
if getgenv then getgenv().SIEXTHER_VIP_GLASS_V4 = true end
task.spawn(function()
    local TweenService = game:GetService("TweenService")
    local Lighting = game:GetService("Lighting")

    -- ===== copied from VIPUNIV.lua: palette + Glass =====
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
        blurSize = 18,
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
    -- settings.Glass.card from VIPUNIV, with the corner radius passed in so
    -- small elements stay compact (VIPUNIV calls it with 11 for its cards).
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

    local panels = {}     -- [panel] = ScreenGui, for the blur loop
    local mainPanels = {} -- [ScreenGui] = panel that gets the full treatment

    -- Panel block copied from VIPUNIV (GlassTint / LiquidInnerRim /
    -- LiquidSheen / GlassShadow). `full` adds rim+sheen+shadow; light
    -- panels only get surface + tint.
    local function stylePanel(panel, gui, full)
        local size = absSize(panel)
        local radius = compactRadius(size, 22)
        if panel:GetAttribute("VIPGlassPanel") then
            panel.BackgroundColor3 = settings.bgColor
            settings.Glass.surface(panel, settings.Glass.panelTransparency, radius, 0.18)
            return
        end
        panel:SetAttribute("VIPGlassPanel", true)
        panel.BackgroundColor3 = settings.bgColor
        panel.BorderSizePixel = 0
        settings.Glass.surface(panel, settings.Glass.panelTransparency, radius, 0.18)
        panels[panel] = gui

        local tint = Instance.new("UIGradient")
        tint.Name = "GlassTint"
        tint.Rotation = 100
        tint.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
        })
        tint.Parent = panel
        if not full then return end

        panel.ClipsDescendants = true
        local innerRim = Instance.new("Frame")
        innerRim.Name = "LiquidInnerRim"
        innerRim.Active = false
        innerRim.Size = UDim2.new(1, -6, 1, -6)
        innerRim.Position = UDim2.new(0, 3, 0, 3)
        innerRim.BackgroundTransparency = 1
        innerRim.ZIndex = panel.ZIndex
        innerRim.Parent = panel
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
        sheen.Parent = panel
        local sheenFade = Instance.new("UIGradient", sheen)
        sheenFade.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.45, 0.18),
            NumberSequenceKeypoint.new(0.55, 0.18),
            NumberSequenceKeypoint.new(1, 1),
        })
        task.spawn(function()
            while panel.Parent do
                if panel.Visible and gui.Enabled then
                    sheen.Position = UDim2.new(0, -90, 0, 0)
                    local sweep = TweenService:Create(sheen,
                        TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                        {Position = UDim2.new(1, 60, 0, 0)})
                    sweep:Play()
                    sweep.Completed:Wait()
                end
                task.wait(7)
            end
        end)
        -- Exterior soft shadow is a sibling so it cannot cover or intercept controls.
        local shadow = Instance.new("Frame")
        shadow.Name = "GlassShadow"
        shadow.AnchorPoint = panel.AnchorPoint
        shadow.BackgroundTransparency = 1
        shadow.ZIndex = math.max(1, panel.ZIndex - 1)
        shadow.Visible = false
        shadow.Parent = gui
        for i = 1, 5 do
            local layer = Instance.new("Frame")
            layer.Name = "ShadowLayer"
            layer.AnchorPoint = Vector2.new(0.5, 0.5)
            layer.Position = UDim2.new(0.5, 0, 0.5, 5)
            layer.Size = UDim2.new(1, i * 5, 1, i * 5)
            layer.BackgroundColor3 = Color3.fromRGB(4, 8, 18)
            layer.BackgroundTransparency = 0.96
            layer.BorderSizePixel = 0
            layer.ZIndex = shadow.ZIndex
            layer.Parent = shadow
            Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 22 + i * 2)
        end
        local function syncShadow()
            shadow.Position = panel.Position
            shadow.Size = panel.Size
            shadow.Visible = panel.Visible and gui.Enabled
        end
        panel:GetPropertyChangedSignal("Position"):Connect(syncShadow)
        panel:GetPropertyChangedSignal("Size"):Connect(syncShadow)
        panel:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
        gui:GetPropertyChangedSignal("Enabled"):Connect(syncShadow)
        syncShadow()
    end

    local function styleCard(obj)
        if obj.BackgroundTransparency >= 0.99 then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        local size = absSize(obj)
        local minDim = math.min(size.X, size.Y)
        if size.X > 0 and minDim < 12 then return end -- bars, dots, dividers, fills
        if isBlue(c) then
            -- Active/primary element: keep its blue, give it the glass edge.
            settings.Glass.surface(obj, math.max(obj.BackgroundTransparency, 0.15), compactRadius(size, 11), 0.62)
            obj.BackgroundColor3 = c
            obj:SetAttribute("VIPGlassed", true)
            return
        end
        if size.Y > 0 and size.Y < 22 then
            -- Small element: recolor only, no added corner/stroke/gradient.
            obj.BackgroundColor3 = settings.buttonColor
            obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, settings.Glass.cardTransparency)
            obj:SetAttribute("VIPGlassed", true)
            return
        end
        glassCard(obj, compactRadius(size, 11))
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local tc = obj.TextColor3
            if spread(tc) <= 45 and tc ~= settings.textColor then
                obj.TextColor3 = settings.textColor
            end
        end
        obj:SetAttribute("VIPGlassed", true)
    end

    local styleObject
    styleObject = function(obj, gui)
        if not (obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel")
            or obj:IsA("TextBox")) then return end
        if obj.Name == "LiquidInnerRim" or obj.Name == "LiquidSheen"
            or obj.Name == "GlassShadow" or obj.Name == "ShadowLayer" then return end
        local parent = obj.Parent
        local isPanel = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local size = absSize(obj)
            if size.X >= 110 and size.Y >= 55 then
                isPanel = true
            elseif not obj:GetAttribute("VIPGlassRetry") then
                obj:SetAttribute("VIPGlassRetry", true)
                task.delay(1, function()
                    if obj.Parent then pcall(styleObject, obj, gui) end
                end)
            end
        end
        if isPanel then
            if not mainPanels[gui] then
                local hasLayout = obj:FindFirstChildOfClass("UIListLayout")
                    or obj:FindFirstChildOfClass("UIGridLayout")
                    or obj:FindFirstChildOfClass("UIPageLayout")
                mainPanels[gui] = obj
                pcall(stylePanel, obj, gui, not hasLayout)
            else
                pcall(stylePanel, obj, gui, false)
            end
        else
            pcall(styleCard, obj)
        end
        if not obj:GetAttribute("VIPGlassWatchObj") then
            obj:SetAttribute("VIPGlassWatchObj", true)
            obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                local c = obj.BackgroundColor3
                if isSemantic(c) or isBlue(c) then return end
                if c == settings.buttonColor or c == settings.bgColor then return end
                if obj:GetAttribute("VIPGlassPanel") then
                    pcall(stylePanel, obj, gui, mainPanels[gui] == obj)
                elseif obj:GetAttribute("VIPGlassed") then
                    pcall(styleCard, obj)
                end
            end)
        end
    end

    local function rescan(gui)
        -- Pick the largest direct-child frame as the main panel first, so
        -- the full treatment lands on the real window, not a random frame.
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
                local hasLayout = best:FindFirstChildOfClass("UIListLayout")
                    or best:FindFirstChildOfClass("UIGridLayout")
                    or best:FindFirstChildOfClass("UIPageLayout")
                mainPanels[gui] = best
                pcall(stylePanel, best, gui, not hasLayout)
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc, gui)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassWatch") then return end
        gui:SetAttribute("VIPGlassWatch", true)
        rescan(gui)
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc, gui)
        end)
    end

    local function isTarget(gui)
        return gui:IsA("ScreenGui") and gui.Name ~= "SiextherIlhan"
            and string.find(string.upper(gui.Name), "SIEXTHER", 1, true) ~= nil
    end

    local function sweep(root)
        if not root then return end
        for _, child in ipairs(root:GetChildren()) do
            if isTarget(child) then
                pcall(watchGui, child)
                if child:GetAttribute("VIPGlassWatch") then pcall(rescan, child) end
            end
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

    -- Blur "Ilhan" like VIPUNIV (blurSize 18 while a glass panel is open).
    -- If the main VIPUNIV GUI's own blur is already on, don't stack.
    local blurEffect = Instance.new("BlurEffect")
    blurEffect.Name = "IlhanGlassSub"
    blurEffect.Size = 0
    blurEffect.Parent = Lighting
    task.spawn(function()
        while true do
            task.wait(0.5)
            local want = 0
            local mainBlur = Lighting:FindFirstChild("Ilhan")
            if not (mainBlur and mainBlur.Size and mainBlur.Size > 0) then
                for panel, gui in pairs(panels) do
                    if not panel.Parent or not gui.Parent then
                        panels[panel] = nil
                    elseif panel.Visible and gui.Enabled then
                        want = settings.Glass.blurSize
                        break
                    end
                end
            end
            if blurEffect.Size ~= want then
                blurEffect.Size = want
            end
        end
    end)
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