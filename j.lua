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
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- === NERFED CONFIG ===
local baseMaxSpeed = 5
local topMaxSpeed = 120
local accel = 0.5
local speedBuildRate = 3
local speedDecayRate = 15
local boostMultiplier = 1.3
local boostKey = Enum.KeyCode.LeftShift
local jumpPower = 50
local tauntDuration = 200
local tauntCooldownTime = 5
local maxJumps = 5

local runAnimId   = "rbxassetid://98377335607360"
local jumpAnimId  = "rbxassetid://123364707044126"
local tauntAnimId = "rbxassetid://75602578104627"
local idleAnimId  = "rbxassetid://90613618252787"
local fakeDeathAnimId = "rbxassetid://82378425345026"

local speed = 0
local currentMaxSpeed = baseMaxSpeed
local boostActive = false
local tauntCooldown = false
local jumpCount = 0

local humanoid, rootPart, character
local runTrack, jumpTrack, tauntTrack, idleTrack
local leftFootSmoke, rightFootSmoke, leftFootTrail, rightFootTrail

local fakeDeathTrack = nil
local isFakingDeath = false
local tallManEnabled = false

-- === GUI CREATION ===
local function createGUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SiextherTall"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	
	-- Main Frame (Smaller)
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 280, 0, 180)
	mainFrame.Position = UDim2.new(0.5, -140, 0.5, -90)
	mainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
	mainFrame.BorderSizePixel = 0
	mainFrame.Active = true
	mainFrame.Draggable = true
	mainFrame.Parent = screenGui
	
	local mainCorner = Instance.new("UICorner")
	mainCorner.CornerRadius = UDim.new(0, 16)
	mainCorner.Parent = mainFrame
	
	local mainStroke = Instance.new("UIStroke")
	mainStroke.Color = Color3.fromRGB(70, 130, 255)
	mainStroke.Thickness = 2
	mainStroke.Parent = mainFrame
	
	-- Header
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 45)
	header.BackgroundTransparency = 1
	header.BorderSizePixel = 0
	header.Parent = mainFrame
	
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -50, 1, 0)
	titleLabel.Position = UDim2.new(0, 15, 0, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "SIEXTHER TALL MAN"
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 16
	titleLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = header
	
	-- Close Button (X) - Red button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseBtn"
	closeBtn.Size = UDim2.new(0, 28, 0, 28)
	closeBtn.Position = UDim2.new(1, -38, 0, 8)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
	closeBtn.Text = "X"
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 16
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.BorderSizePixel = 0
	closeBtn.Parent = header
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = closeBtn
	
	-- Minimize Button (Top right corner, rounded) - Next to X button
	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeBtn"
	minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
	minimizeBtn.Position = UDim2.new(1, -70, 0, 8)
	minimizeBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
	minimizeBtn.Text = "–"
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 20
	minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minimizeBtn.BorderSizePixel = 0
	minimizeBtn.Parent = header
	
	local minCorner = Instance.new("UICorner")
	minCorner.CornerRadius = UDim.new(1, 0)
	minCorner.Parent = minimizeBtn
	
	-- Content Frame
	local contentFrame = Instance.new("Frame")
	contentFrame.Name = "Content"
	contentFrame.Size = UDim2.new(1, -24, 1, -55)
	contentFrame.Position = UDim2.new(0, 12, 0, 50)
	contentFrame.BackgroundTransparency = 1
	contentFrame.Parent = mainFrame
	
	-- Info Text (Smaller, centered)
	local infoText = Instance.new("TextLabel")
	infoText.Name = "InfoText"
	infoText.Size = UDim2.new(1, 0, 0, 40)
	infoText.Position = UDim2.new(0, 0, 0, 5)
	infoText.BackgroundTransparency = 1
	infoText.Text = "NOS DI PC PAKE SHIFT"
	infoText.Font = Enum.Font.Gotham
	infoText.TextSize = 10
	infoText.TextColor3 = Color3.fromRGB(255, 255, 255)
	infoText.TextXAlignment = Enum.TextXAlignment.Center
	infoText.TextYAlignment = Enum.TextYAlignment.Top
	infoText.TextWrapped = true
	infoText.Parent = contentFrame
	
	-- Apply Boost Button (Large, centered, blue)
	local applyBtn = Instance.new("TextButton")
	applyBtn.Name = "ApplyBtn"
	applyBtn.Size = UDim2.new(1, -20, 0, 48)
	applyBtn.Position = UDim2.new(0, 10, 0, 55)
	applyBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
	applyBtn.Text = "AKTIFKAN"
	applyBtn.Font = Enum.Font.GothamBold
	applyBtn.TextSize = 16
	applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	applyBtn.BorderSizePixel = 0
	applyBtn.Parent = contentFrame
	
	local applyCorner = Instance.new("UICorner")
	applyCorner.CornerRadius = UDim.new(0, 12)
	applyCorner.Parent = applyBtn
	
	-- Made By Text
	local madeByText = Instance.new("TextLabel")
	madeByText.Name = "MadeByText"
	madeByText.Size = UDim2.new(1, 0, 0, 20)
	madeByText.Position = UDim2.new(0, 0, 1, -25)
	madeByText.BackgroundTransparency = 1
	madeByText.Text = "Made By Hann.Siexther"
	madeByText.Font = Enum.Font.Gotham
	madeByText.TextSize = 10
	madeByText.TextColor3 = Color3.fromRGB(100, 100, 120)
	madeByText.TextXAlignment = Enum.TextXAlignment.Center
	madeByText.Parent = contentFrame
	
	-- Floating Button (Hidden by default)
	local floatingBtn = Instance.new("TextButton")
	floatingBtn.Name = "FloatingBtn"
	floatingBtn.Size = UDim2.new(0, 41, 0, 41)
	floatingBtn.Position = UDim2.new(0, 20, 0.5, -25)
	floatingBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
	floatingBtn.Text = "🦒"
	floatingBtn.Font = Enum.Font.GothamBold
	floatingBtn.TextSize = 20
	floatingBtn.BorderSizePixel = 0
	floatingBtn.Visible = false
	floatingBtn.Active = true
	floatingBtn.Draggable = true
	floatingBtn.Parent = screenGui	
	
	local floatCorner = Instance.new("UICorner")
	floatCorner.CornerRadius = UDim.new(0, 12)
	floatCorner.Parent = floatingBtn
	
	
	-- BOOST BUTTON (Tengah kanan)
	local boostBtn = Instance.new("TextButton")
	boostBtn.Name = "BoostBtn"
	boostBtn.Size = UDim2.new(0, 43, 0, 43)
	boostBtn.Position = UDim2.new(0.76, 0, 0.6, 0)
	boostBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
	boostBtn.Text = "NOS"
	boostBtn.Font = Enum.Font.GothamBold
	boostBtn.TextSize = 18
	boostBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	boostBtn.BorderSizePixel = 0
	boostBtn.Active = true
	boostBtn.Visible = false  
	boostBtn.BackgroundTransparency = 0.3
	boostBtn.Parent = screenGui
	
	local boostCorner = Instance.new("UICorner")
	boostCorner.CornerRadius = UDim.new(0, 12)
	boostCorner.Parent = boostBtn
	
	-- Button Functions
	applyBtn.MouseButton1Click:Connect(function()
		tallManEnabled = not tallManEnabled
		if tallManEnabled then
			applyBtn.Text = "MATIKAN"
			applyBtn.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
			boostBtn.Visible = true
		else
			applyBtn.Text = "AKTIFKAN"
			applyBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
			boostBtn.Visible = false
			-- Stop all animations when disabled
			if runTrack and runTrack.IsPlaying then runTrack:Stop() end
			if jumpTrack and jumpTrack.IsPlaying then jumpTrack:Stop() end
			if idleTrack and idleTrack.IsPlaying then idleTrack:Stop() end
			speed = 0
			if humanoid then humanoid.WalkSpeed = 16 end
		end
	end)
	
	-- Boost button touch handlers
	boostBtn.MouseButton1Down:Connect(function()
		if tallManEnabled then
			boostActive = true
			boostBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		end
	end)
	
	boostBtn.MouseButton1Up:Connect(function()
		boostActive = false
		boostBtn.BackgroundTransparency = 0.3
		boostBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
	end)
	
	minimizeBtn.MouseButton1Click:Connect(function()
		mainFrame.Visible = false
		floatingBtn.Visible = true
	end)
	
	closeBtn.MouseButton1Click:Connect(function()
		screenGui:Destroy()
		tallManEnabled = false
		-- Cleanup and stop all animations
		if runTrack then runTrack:Stop() end
		if jumpTrack then jumpTrack:Stop() end
		if tauntTrack then tauntTrack:Stop() end
		if idleTrack then idleTrack:Stop() end
		if fakeDeathTrack then fakeDeathTrack:Stop() end
		-- Reset humanoid speed
		if humanoid then humanoid.WalkSpeed = 16 end
	end)
	
	floatingBtn.MouseButton1Click:Connect(function()
		mainFrame.Visible = true
		floatingBtn.Visible = false
	end)
	
	screenGui.Parent = playerGui
end

-- === ORIGINAL FUNCTIONS ===
local function createTrailAttachment(part, name, position)
	local a = Instance.new("Attachment")
	a.Name = name
	a.Position = position
	a.Parent = part
	return a
end

local function loadAnimations()
	local runAnim = Instance.new("Animation")
	runAnim.AnimationId = runAnimId
	runTrack = humanoid:LoadAnimation(runAnim)

	local jumpAnim = Instance.new("Animation")
	jumpAnim.AnimationId = jumpAnimId
	jumpTrack = humanoid:LoadAnimation(jumpAnim)
	jumpTrack.Looped = true

	local tauntAnim = Instance.new("Animation")
	tauntAnim.AnimationId = tauntAnimId
	tauntTrack = humanoid:LoadAnimation(tauntAnim)

	local idleAnim = Instance.new("Animation")
	idleAnim.AnimationId = idleAnimId
	idleTrack = humanoid:LoadAnimation(idleAnim)
end

local function doTaunt()
	if not tallManEnabled then return end
	if tauntCooldown then return end
	tauntCooldown = true
	if runTrack.IsPlaying then runTrack:Stop() end
	if idleTrack.IsPlaying then idleTrack:Stop() end
	if jumpTrack.IsPlaying then jumpTrack:Stop() end
	tauntTrack:Play()

	task.delay(tauntDuration, function()
		tauntTrack:Stop()
		if speed <= 0 then idleTrack:Play() else runTrack:Play() end
	end)

	task.delay(tauntCooldownTime, function()
		tauntCooldown = false
	end)
end

local function getSlopeNormal()
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}
	params.FilterType = Enum.RaycastFilterType.Blacklist
	local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -5, 0), params)
	return result and result.Normal or Vector3.new(0, 1, 0)
end

local function setupVFX()
	local leftFoot = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
	if not (leftFoot and rightFoot) then return end

	local function makeSmoke(parent)
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.Texture = "rbxassetid://7712212245"
		e.Lifetime = NumberRange.new(0.5, 1)
		e.Speed = NumberRange.new(0.5, 1)
		e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 0)})
		e.Transparency = NumberSequence.new(0.1, 1)
		e.RotSpeed = NumberRange.new(-50, 50)
		e.SpreadAngle = Vector2.new(45, 45)
		e.Rate = 20
		e.Parent = parent
		return e
	end

	leftFootSmoke = makeSmoke(leftFoot)
	rightFootSmoke = makeSmoke(rightFoot)

	local leftStart  = createTrailAttachment(leftFoot, "TrailStart", Vector3.new(0, 0.3, 0))
	local leftEnd    = createTrailAttachment(leftFoot, "TrailEnd",   Vector3.new(0, -0.3, -0.5))
	local rightStart = createTrailAttachment(rightFoot, "TrailStart",Vector3.new(0, 0.3, 0))
	local rightEnd   = createTrailAttachment(rightFoot, "TrailEnd",  Vector3.new(0, -0.3, -0.5))

	leftFootTrail = Instance.new("Trail")
	leftFootTrail.Attachment0 = leftStart
	leftFootTrail.Attachment1 = leftEnd
	leftFootTrail.Enabled = false
	leftFootTrail.Texture = "rbxassetid://13211689684"
	leftFootTrail.TextureLength = 5
	leftFootTrail.Lifetime = 0.2
	leftFootTrail.LightEmission = 1
	leftFootTrail.Transparency = NumberSequence.new(0.3, 1)
	leftFootTrail.Parent = leftFoot

	rightFootTrail = Instance.new("Trail")
	rightFootTrail.Attachment0 = rightStart
	rightFootTrail.Attachment1 = rightEnd
	rightFootTrail.Enabled = false
	rightFootTrail.Texture = "rbxassetid://13211689684"
	rightFootTrail.TextureLength = 5
	rightFootTrail.Lifetime = 0.2
	rightFootTrail.LightEmission = 1
	rightFootTrail.Transparency = NumberSequence.new(0.3, 1)
	rightFootTrail.Parent = rightFoot
end

local function doAirJump()
	if not tallManEnabled then return end
	local vel = rootPart.Velocity
	rootPart.Velocity = Vector3.new(vel.X, jumpPower, vel.Z)
	jumpTrack:Stop()
	jumpTrack:Play()
end

local function toggleFakeDeath(actionName, inputState, inputObject)
	if not tallManEnabled then return end
	if inputState == Enum.UserInputState.Begin then
		if not isFakingDeath then
			fakeDeathTrack:Play()
			isFakingDeath = true
		else
			fakeDeathTrack:Stop()
			isFakingDeath = false
		end
	end
end

local function setupCharacter(char)
	character = char
	humanoid  = char:WaitForChild("Humanoid")
	rootPart  = char:WaitForChild("HumanoidRootPart")

	speed = 0
	currentMaxSpeed = baseMaxSpeed
	boostActive = false
	tauntCooldown = false
	jumpCount = 0

	loadAnimations()
	if tallManEnabled then
		idleTrack:Play()
	end
	setupVFX()

	local fakeDeathAnim = Instance.new("Animation")
	fakeDeathAnim.AnimationId = fakeDeathAnimId
	fakeDeathTrack = humanoid:LoadAnimation(fakeDeathAnim)
	isFakingDeath = false

	humanoid.Jumping:Connect(function(active)
		if not tallManEnabled then return end
		if active and not tauntCooldown then
			jumpCount += 1
			if runTrack.IsPlaying then runTrack:Stop() end
			if idleTrack.IsPlaying then idleTrack:Stop() end
			if not jumpTrack.IsPlaying then jumpTrack:Play() end
		end
	end)

	humanoid.StateChanged:Connect(function(_, newState)
		if not tallManEnabled then return end
		local onGround = (
			newState == Enum.HumanoidStateType.Landed or
			newState == Enum.HumanoidStateType.Running or
			newState == Enum.HumanoidStateType.RunningNoPhysics
		)
		if onGround then
			jumpCount = 0
			if jumpTrack.IsPlaying then jumpTrack:Stop() end
			if speed > 0 then runTrack:Play() else idleTrack:Play() end
		end
	end)
end

UserInputService.JumpRequest:Connect(function()
	if not tallManEnabled then return end
	if not humanoid then return end
	local state = humanoid:GetState()
	local onGround = (
		state == Enum.HumanoidStateType.Running or
		state == Enum.HumanoidStateType.RunningNoPhysics or
		state == Enum.HumanoidStateType.Landed
	)
	if not onGround and jumpCount < maxJumps then
		jumpCount += 1
		doAirJump()
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if not tallManEnabled then return end
	if not humanoid or not rootPart then return end

	local moveDir = humanoid.MoveDirection
	local state = humanoid:GetState()
	local onGround = (
		state == Enum.HumanoidStateType.Running or
		state == Enum.HumanoidStateType.RunningNoPhysics or
		state == Enum.HumanoidStateType.Landed
	)

	if moveDir.Magnitude > 0 then
		if boostActive then
			if leftFootSmoke then leftFootSmoke.Enabled = true end
			if rightFootSmoke then rightFootSmoke.Enabled = true end
			if leftFootTrail then leftFootTrail.Enabled = true end
			if rightFootTrail then rightFootTrail.Enabled = true end
		else
			if leftFootSmoke then leftFootSmoke.Enabled = false end
			if rightFootSmoke then rightFootSmoke.Enabled = false end
			if leftFootTrail then leftFootTrail.Enabled = false end
			if rightFootTrail then rightFootTrail.Enabled = false end
		end

		if boostActive then
			currentMaxSpeed = math.min(currentMaxSpeed + speedBuildRate * dt, topMaxSpeed)
			currentMaxSpeed = math.max(currentMaxSpeed, baseMaxSpeed)
		else
			currentMaxSpeed = math.min(currentMaxSpeed + speedBuildRate * dt, baseMaxSpeed)
		end

		local targetMax = boostActive and topMaxSpeed or baseMaxSpeed

		local slopeNormal = getSlopeNormal()
		local slopeMoveDir = (moveDir - slopeNormal * moveDir:Dot(slopeNormal)).Unit
		speed = math.min(speed + accel * dt * 60, targetMax)

		if onGround and not runTrack.IsPlaying and not tauntCooldown then
			idleTrack:Stop()
			runTrack:Play()
		end

		humanoid.WalkSpeed = speed
		rootPart.Velocity = slopeMoveDir * speed + Vector3.new(0, rootPart.Velocity.Y, 0)

	else
		speed = 0
		currentMaxSpeed = math.max(currentMaxSpeed - speedDecayRate * dt, baseMaxSpeed)

		if runTrack.IsPlaying then runTrack:Stop() end
		if leftFootSmoke then leftFootSmoke.Enabled = false end
		if rightFootSmoke then rightFootSmoke.Enabled = false end
		if leftFootTrail then leftFootTrail.Enabled = false end
		if rightFootTrail then rightFootTrail.Enabled = false end

		if onGround and not idleTrack.IsPlaying and not tauntCooldown then
			idleTrack:Play()
		end

		humanoid.WalkSpeed = 0
		rootPart.Velocity = Vector3.new(0, rootPart.Velocity.Y, 0)
	end
end)

-- Keyboard controls
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.T then
		doTaunt()
	elseif input.KeyCode == Enum.KeyCode.F then
		toggleFakeDeath("FakeDeathToggle", Enum.UserInputState.Begin, input)
	elseif input.KeyCode == boostKey then
		boostActive = true
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if input.KeyCode == boostKey then
		boostActive = false
	end
end)

-- Initialize
createGUI()
player.CharacterAdded:Connect(setupCharacter)
if player.Character then setupCharacter(player.Character) end