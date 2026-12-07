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
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DayCycleChanger"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main Frame (Dark Modern)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 280, 0, 320)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

-- Title
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SIEXTHER SKY"
Title.TextColor3 = Color3.fromRGB(70, 130, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -64, 0.5, -14)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.Parent = Header

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 7)
MinimizeCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 7)
CloseCorner.Parent = CloseBtn

-- Minimized Button
local MinimizedBtn = Instance.new("TextButton")
MinimizedBtn.Name = "MinimizedBtn"
MinimizedBtn.Size = UDim2.new(0, 41, 0, 41)
MinimizedBtn.Position = UDim2.new(1, -70, 0.5, -22)
MinimizedBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MinimizedBtn.Text = "🌤️"
MinimizedBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizedBtn.TextSize = 20
MinimizedBtn.Font = Enum.Font.GothamBold
MinimizedBtn.BorderSizePixel = 0
MinimizedBtn.Visible = false
MinimizedBtn.Active = true
MinimizedBtn.Draggable = true
MinimizedBtn.AutoButtonColor = false
MinimizedBtn.Parent = ScreenGui


local MinimizedCorner = Instance.new("UICorner")
MinimizedCorner.CornerRadius = UDim.new(0, 12)
MinimizedCorner.Parent = MinimizedBtn


-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -24, 1, -52)
ContentFrame.Position = UDim2.new(0, 12, 0, 46)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Info Label
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Name = "InfoLabel"
InfoLabel.Size = UDim2.new(1, 0, 0, 18)
InfoLabel.Position = UDim2.new(0, 0, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "SAAT INI: Default"
InfoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
InfoLabel.TextSize = 12
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.Parent = ContentFrame

-- Scroll Frame for Options (Grid Layout)
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Size = UDim2.new(1, 0, 1, -25)
ScrollFrame.Position = UDim2.new(0, 0, 0, 22)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = ContentFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 8)
ScrollCorner.Parent = ScrollFrame

-- Grid Layout (2 kolom, compact)
local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.5, -6, 0, 55)
GridLayout.CellPadding = UDim2.new(0, 4, 0, 4)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = ScrollFrame

local ScrollPadding = Instance.new("UIPadding")
ScrollPadding.PaddingTop = UDim.new(0, 8)
ScrollPadding.PaddingBottom = UDim.new(0, 8)
ScrollPadding.PaddingLeft = UDim.new(0, 8)
ScrollPadding.PaddingRight = UDim.new(0, 8)
ScrollPadding.Parent = ScrollFrame

-- Day Cycle Presets
local presets = {
    {
        name = "☀️ Pagi",
        shortName = "Pagi",
        emoji = "☀️",
        timeOfDay = 7,
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(255, 200, 150),
            ColorShift_Bottom = Color3.fromRGB(255, 230, 200),
            OutdoorAmbient = Color3.fromRGB(180, 180, 180),
            Ambient = Color3.fromRGB(150, 150, 150),
            FogColor = Color3.fromRGB(200, 220, 255),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 7
        }
    },
    {
        name = "🌞 Siang",
        shortName = "Siang",
        emoji = "🌞",
        timeOfDay = 12,
        settings = {
            Brightness = 3,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        }
    },
    {
        name = "🌅 Sore",
        shortName = "Sore",
        emoji = "🌅",
        timeOfDay = 18,
        settings = {
            Brightness = 1.5,
            ColorShift_Top = Color3.fromRGB(255, 100, 50),
            ColorShift_Bottom = Color3.fromRGB(255, 150, 100),
            OutdoorAmbient = Color3.fromRGB(150, 100, 80),
            Ambient = Color3.fromRGB(120, 80, 60),
            FogColor = Color3.fromRGB(255, 150, 100),
            FogEnd = 80000,
            FogStart = 0,
            ClockTime = 18
        }
    },
    {
        name = "🌙 Malam",
        shortName = "Malam",
        emoji = "🌙",
        timeOfDay = 0,
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(0, 0, 50),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 30),
            OutdoorAmbient = Color3.fromRGB(50, 50, 80),
            Ambient = Color3.fromRGB(30, 30, 50),
            FogColor = Color3.fromRGB(20, 20, 40),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 0
        }
    },
    {
        name = "🌧️ Hujan",
        shortName = "Hujan",
        emoji = "🌧️",
        timeOfDay = 14,
        settings = {
            Brightness = 1,
            ColorShift_Top = Color3.fromRGB(100, 100, 120),
            ColorShift_Bottom = Color3.fromRGB(80, 80, 100),
            OutdoorAmbient = Color3.fromRGB(100, 100, 110),
            Ambient = Color3.fromRGB(80, 80, 90),
            FogColor = Color3.fromRGB(150, 150, 160),
            FogEnd = 40000,
            FogStart = 0,
            ClockTime = 14
        },
        effects = {"rain"}
    },
    {
        name = "❄️ Salju",
        shortName = "Salju",
        emoji = "❄️",
        timeOfDay = 10,
        settings = {
            Brightness = 2.5,
            ColorShift_Top = Color3.fromRGB(200, 220, 255),
            ColorShift_Bottom = Color3.fromRGB(220, 230, 255),
            OutdoorAmbient = Color3.fromRGB(180, 200, 220),
            Ambient = Color3.fromRGB(160, 180, 200),
            FogColor = Color3.fromRGB(230, 240, 255),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 10
        },
        effects = {"snow"}
    },
    {
        name = "🌫️ Kabut",
        shortName = "Kabut",
        emoji = "🌫️",
        timeOfDay = 6,
        settings = {
            Brightness = 0.8,
            ColorShift_Top = Color3.fromRGB(180, 180, 190),
            ColorShift_Bottom = Color3.fromRGB(160, 160, 170),
            OutdoorAmbient = Color3.fromRGB(120, 120, 130),
            Ambient = Color3.fromRGB(100, 100, 110),
            FogColor = Color3.fromRGB(200, 200, 210),
            FogEnd = 200,
            FogStart = 0,
            ClockTime = 6
        },
        effects = {"fog"}
    },
    {
        name = "⛈️ Badai",
        shortName = "Badai",
        emoji = "⛈️",
        timeOfDay = 15,
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(50, 50, 70),
            ColorShift_Bottom = Color3.fromRGB(30, 30, 50),
            OutdoorAmbient = Color3.fromRGB(60, 60, 80),
            Ambient = Color3.fromRGB(40, 40, 60),
            FogColor = Color3.fromRGB(80, 80, 100),
            FogEnd = 25000,
            FogStart = 0,
            ClockTime = 15
        },
        effects = {"rain", "wind"}
    },
    {
        name = "🌆 Sunset",
        shortName = "Sunset",
        emoji = "🌆",
        timeOfDay = 19,
        settings = {
            Brightness = 1,
            ColorShift_Top = Color3.fromRGB(255, 80, 0),
            ColorShift_Bottom = Color3.fromRGB(255, 120, 50),
            OutdoorAmbient = Color3.fromRGB(130, 70, 50),
            Ambient = Color3.fromRGB(100, 60, 40),
            FogColor = Color3.fromRGB(255, 100, 50),
            FogEnd = 70000,
            FogStart = 0,
            ClockTime = 19
        }
    },
    {
        name = "🔄 Random",
        shortName = "Random",
        emoji = "🔄",
        timeOfDay = 12,
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        },
        effects = {"random_cycle"}
    }
}

-- Variables
local currentPreset = nil
local activeEffects = {}
local auroraConnection = nil
local randomCycleRunning = false
local randomCycleConnection = nil
local activeButton = nil

-- Random cycle presets
local cyclePresets = {
    {
        name = "Pagi",
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(255, 200, 150),
            ColorShift_Bottom = Color3.fromRGB(255, 230, 200),
            OutdoorAmbient = Color3.fromRGB(180, 180, 180),
            Ambient = Color3.fromRGB(150, 150, 150),
            FogColor = Color3.fromRGB(200, 220, 255),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 7
        }
    },
    {
        name = "Siang",
        settings = {
            Brightness = 3,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        }
    },
    {
        name = "Sore",
        settings = {
            Brightness = 1.5,
            ColorShift_Top = Color3.fromRGB(255, 100, 50),
            ColorShift_Bottom = Color3.fromRGB(255, 150, 100),
            OutdoorAmbient = Color3.fromRGB(150, 100, 80),
            Ambient = Color3.fromRGB(120, 80, 60),
            FogColor = Color3.fromRGB(255, 150, 100),
            FogEnd = 80000,
            FogStart = 0,
            ClockTime = 18
        }
    },
    {
        name = "Malam",
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(0, 0, 50),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 30),
            OutdoorAmbient = Color3.fromRGB(50, 50, 80),
            Ambient = Color3.fromRGB(30, 30, 50),
            FogColor = Color3.fromRGB(20, 20, 40),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 0
        }
    }
}

-- Function to clear effects
local function clearEffects()
    for _, effect in ipairs(activeEffects) do
        if effect and effect.Parent then
            effect:Destroy()
        end
    end
    activeEffects = {}
    
    if auroraConnection then
        auroraConnection:Disconnect()
        auroraConnection = nil
    end
    
    if randomCycleConnection then
        randomCycleConnection:Disconnect()
        randomCycleConnection = nil
        randomCycleRunning = false
    end
end

-- Function to create rain effect
local function createRainEffect()
    local rain = Instance.new("ParticleEmitter")
    rain.Name = "RainEffect"
    rain.Texture = "rbxasset://textures/particles/smoke_main.dds"
    rain.Color = ColorSequence.new(Color3.fromRGB(100, 200, 255))
    rain.Size = NumberSequence.new(0.3)
    rain.Transparency = NumberSequence.new(0.5)
    rain.Lifetime = NumberRange.new(1, 2)
    rain.Rate = 300
    rain.Speed = NumberRange.new(50, 80)
    rain.SpreadAngle = Vector2.new(10, 10)
    rain.VelocityInheritance = -0.5
    rain.Acceleration = Vector3.new(0, -100, 0)
    rain.Parent = workspace.CurrentCamera
    
    table.insert(activeEffects, rain)
    return rain
end

-- Function to create snow effect
local function createSnowEffect()
    local snow = Instance.new("ParticleEmitter")
    snow.Name = "SnowEffect"
    snow.Texture = "rbxasset://textures/particles/smoke_main.dds"
    snow.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
    snow.Size = NumberSequence.new(0.2, 0.4)
    snow.Transparency = NumberSequence.new(0)
    snow.Lifetime = NumberRange.new(5, 8)
    snow.Rate = 100
    snow.Speed = NumberRange.new(5, 10)
    snow.SpreadAngle = Vector2.new(20, 20)
    snow.Rotation = NumberRange.new(0, 360)
    snow.RotSpeed = NumberRange.new(-50, 50)
    snow.VelocityInheritance = -0.3
    snow.Acceleration = Vector3.new(0, -5, 0)
    snow.Parent = workspace.CurrentCamera
    
    table.insert(activeEffects, snow)
    return snow
end

-- Function to create fog effect
local function createFogEffect()
    for i = 1, 3 do
        local fog = Instance.new("ParticleEmitter")
        fog.Name = "FogEffect_" .. i
        fog.Texture = "rbxasset://textures/particles/smoke_main.dds"
        fog.Color = ColorSequence.new(Color3.fromRGB(200, 200, 210))
        fog.Size = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 20),
            NumberSequenceKeypoint.new(0.5, 30),
            NumberSequenceKeypoint.new(1, 40)
        }
        fog.Transparency = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 0.8),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 1)
        }
        fog.Lifetime = NumberRange.new(8, 12)
        fog.Rate = 15
        fog.Speed = NumberRange.new(2, 5)
        fog.SpreadAngle = Vector2.new(180, 180)
        fog.Rotation = NumberRange.new(0, 360)
        fog.RotSpeed = NumberRange.new(-10, 10)
        fog.VelocityInheritance = -0.2
        fog.Acceleration = Vector3.new(0, 0.5, 0)
        fog.Parent = workspace.CurrentCamera
        
        table.insert(activeEffects, fog)
    end
end

-- Function to start random cycle
local function startRandomCycle()
    randomCycleRunning = true
    
    local function applyCyclePreset(cyclePreset)
        local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        
        for property, value in pairs(cyclePreset.settings) do
            if Lighting:FindFirstChild(property) or property == "ClockTime" or property == "Brightness" or property == "Ambient" or property == "OutdoorAmbient" or property == "FogEnd" or property == "FogStart" or property == "FogColor" or property == "ColorShift_Top" or property == "ColorShift_Bottom" then
                local tween = TweenService:Create(Lighting, tweenInfo, {[property] = value})
                tween:Play()
            end
        end
        
        InfoLabel.Text = "Random Cycle: " .. cyclePreset.name
    end
    
    spawn(function()
        local currentIndex = 1
        
        while randomCycleRunning do
            applyCyclePreset(cyclePresets[currentIndex])
            wait(300)
            
            currentIndex = currentIndex + 1
            if currentIndex > #cyclePresets then
                currentIndex = 1
            end
        end
    end)
end

-- Function to apply preset
local function applyPreset(preset)
    clearEffects()
    
    local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    
    for property, value in pairs(preset.settings) do
        if Lighting:FindFirstChild(property) or property == "ClockTime" or property == "Brightness" or property == "Ambient" or property == "OutdoorAmbient" or property == "FogEnd" or property == "FogStart" or property == "FogColor" or property == "ColorShift_Top" or property == "ColorShift_Bottom" then
            local tween = TweenService:Create(Lighting, tweenInfo, {[property] = value})
            tween:Play()
        end
    end
    
    if preset.effects then
        task.wait(0.5)
        
        for _, effect in ipairs(preset.effects) do
            if effect == "rain" then
                createRainEffect()
            elseif effect == "snow" then
                createSnowEffect()
            elseif effect == "fog" then
                createFogEffect()
            elseif effect == "random_cycle" then
                startRandomCycle()
            end
        end
    end
    
    currentPreset = preset.name
    if not randomCycleRunning then
        InfoLabel.Text = "SAAT INI: " .. preset.shortName
    end
end

-- Function to create preset button (Dark Modern)
local function createPresetButton(preset, index)
    local PresetBtn = Instance.new("TextButton")
    PresetBtn.Name = "Preset_" .. index
    PresetBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
    PresetBtn.BorderSizePixel = 0
    PresetBtn.Text = ""
    PresetBtn.AutoButtonColor = false
    PresetBtn.LayoutOrder = index
    PresetBtn.Parent = ScrollFrame
    
    local PresetCorner = Instance.new("UICorner")
    PresetCorner.CornerRadius = UDim.new(0, 8)
    PresetCorner.Parent = PresetBtn
    
    -- Emoji
    local EmojiLabel = Instance.new("TextLabel")
    EmojiLabel.Size = UDim2.new(1, 0, 0, 24)
    EmojiLabel.Position = UDim2.new(0, 0, 0, 4)
    EmojiLabel.BackgroundTransparency = 1
    EmojiLabel.Text = preset.emoji
    EmojiLabel.TextSize = 20
    EmojiLabel.Font = Enum.Font.GothamBold
    EmojiLabel.Parent = PresetBtn
    
    -- Name
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -8, 0, 18)
    NameLabel.Position = UDim2.new(0, 4, 0, 30)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = preset.shortName
    NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    NameLabel.TextSize = 10
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Center
    NameLabel.Parent = PresetBtn
    
    -- Click event
    PresetBtn.MouseButton1Click:Connect(function()
        -- Reset previous active button
        if activeButton and activeButton ~= PresetBtn then
            activeButton.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
        end
        
        -- Set new active button
        activeButton = PresetBtn
        PresetBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        
        applyPreset(preset)
    end)
    
    -- Hover effect
    PresetBtn.MouseEnter:Connect(function()
        if activeButton ~= PresetBtn then
            PresetBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
        end
    end)
    
    PresetBtn.MouseLeave:Connect(function()
        if activeButton ~= PresetBtn then
            PresetBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
        end
    end)
    
    return PresetBtn
end

-- Create all preset buttons
for i, preset in ipairs(presets) do
    createPresetButton(preset, i)
end

-- Update canvas size
task.wait(0.1)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#presets / 2) * 59 + 16)

-- Minimize/Maximize
local function minimizeGUI()
    MainFrame.Visible = false
    MinimizedBtn.Visible = true
end

local function maximizeGUI()
    MinimizedBtn.Visible = false
    MainFrame.Visible = true
end

MinimizeBtn.MouseButton1Click:Connect(function()
    minimizeGUI()
end)

MinimizedBtn.MouseButton1Click:Connect(function()
    maximizeGUI()
end)

-- Close Button
CloseBtn.MouseButton1Click:Connect(function()
    clearEffects()
    ScreenGui:Destroy()
end)

-- Cleanup on player leaving
LocalPlayer.AncestryChanged:Connect(function()
    if not LocalPlayer:IsDescendantOf(game) then
        clearEffects()
    end
end)
