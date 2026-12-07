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
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoTranslateGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main Frame (Lebih Kecil & Modern)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 240, 0, 150)
MainFrame.Position = UDim2.new(0.5, -120, 0.5, -75)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Blue Sky Stroke (Outer Frame Only)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 32)
Header.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 10)
HeaderFix.Position = UDim2.new(0, 0, 1, -10)
HeaderFix.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

-- Title
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SIEXTHER TRANSLATE"
Title.TextColor3 = Color3.fromRGB(70, 130, 255)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 24, 0, 24)
MinimizeBtn.Position = UDim2.new(1, -54, 0.5, -12)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 14
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.Parent = Header

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 6)
MinimizeCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
CloseBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Hover Effects for Buttons
MinimizeBtn.MouseEnter:Connect(function()
    MinimizeBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

MinimizeBtn.MouseLeave:Connect(function()
    MinimizeBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

CloseBtn.MouseEnter:Connect(function()
    CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
end)

CloseBtn.MouseLeave:Connect(function()
    CloseBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

-- Minimized Button
local MinimizedBtn = Instance.new("TextButton")
MinimizedBtn.Name = "MinimizedBtn"
MinimizedBtn.Size = UDim2.new(0, 38, 0, 38)
MinimizedBtn.Position = UDim2.new(1, -60, 0.5, -19)
MinimizedBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MinimizedBtn.Text = "🌐"
MinimizedBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizedBtn.TextSize = 18
MinimizedBtn.Font = Enum.Font.GothamBold
MinimizedBtn.BorderSizePixel = 0
MinimizedBtn.Visible = false
MinimizedBtn.Active = true
MinimizedBtn.Draggable = true
MinimizedBtn.AutoButtonColor = true
MinimizedBtn.Parent = ScreenGui

local MinimizedCorner = Instance.new("UICorner")
MinimizedCorner.CornerRadius = UDim.new(0, 10)
MinimizedCorner.Parent = MinimizedBtn

local MinimizedStroke = Instance.new("UIStroke")
MinimizedStroke.Color = Color3.fromRGB(70, 130, 255)
MinimizedStroke.Thickness = 2
MinimizedStroke.Parent = MinimizedBtn

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -16, 1, -40)
ContentFrame.Position = UDim2.new(0, 8, 0, 36)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Settings
local Settings = {
    TargetLanguage = "en",
    LanguageName = "English",
    LanguageFlag = "🇬🇧"
}

-- Info Label
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Name = "InfoLabel"
InfoLabel.Size = UDim2.new(1, 0, 0, 18)
InfoLabel.Position = UDim2.new(0, 0, 0, 2)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "🇮🇩 Indonesian → 🇬🇧 English"
InfoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
InfoLabel.TextSize = 11
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.Parent = ContentFrame

-- Input Box
local InputBox = Instance.new("TextBox")
InputBox.Name = "InputBox"
InputBox.Size = UDim2.new(1, 0, 0, 42)
InputBox.Position = UDim2.new(0, 0, 0, 22)
InputBox.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
InputBox.Text = ""
InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
InputBox.TextSize = 12
InputBox.Font = Enum.Font.Gotham
InputBox.PlaceholderText = "Ketik pesan disini..."
InputBox.PlaceholderColor3 = Color3.fromRGB(110, 135, 175)
InputBox.TextWrapped = true
InputBox.TextXAlignment = Enum.TextXAlignment.Left
InputBox.TextYAlignment = Enum.TextYAlignment.Top
InputBox.ClearTextOnFocus = false
InputBox.MultiLine = true
InputBox.BorderSizePixel = 0
InputBox.Parent = ContentFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 8)
InputCorner.Parent = InputBox

-- Translate & Send Button (Kiri - Lebih Besar)
local TranslateBtn = Instance.new("TextButton")
TranslateBtn.Name = "TranslateBtn"
TranslateBtn.Size = UDim2.new(0.62, -2, 0, 34)
TranslateBtn.Position = UDim2.new(0, 0, 0, 70)
TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
TranslateBtn.Text = "TRANSLATE"
TranslateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TranslateBtn.TextSize = 12
TranslateBtn.Font = Enum.Font.GothamBold
TranslateBtn.BorderSizePixel = 0
TranslateBtn.AutoButtonColor = false
TranslateBtn.Parent = ContentFrame

local TranslateCorner = Instance.new("UICorner")
TranslateCorner.CornerRadius = UDim.new(0, 8)
TranslateCorner.Parent = TranslateBtn

-- Language Button (Kanan - Lebih Kecil)
local LanguageBtn = Instance.new("TextButton")
LanguageBtn.Name = "LanguageBtn"
LanguageBtn.Size = UDim2.new(0.38, -2, 0, 34)
LanguageBtn.Position = UDim2.new(0.62, 4, 0, 70)
LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
LanguageBtn.Text = "🇬🇧 EN"
LanguageBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
LanguageBtn.TextSize = 12
LanguageBtn.Font = Enum.Font.GothamSemibold
LanguageBtn.BorderSizePixel = 0
LanguageBtn.AutoButtonColor = false
LanguageBtn.Parent = ContentFrame

local LanguageCorner = Instance.new("UICorner")
LanguageCorner.CornerRadius = UDim.new(0, 8)
LanguageCorner.Parent = LanguageBtn

-- Button Hover Effects
TranslateBtn.MouseEnter:Connect(function()
    TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
end)

TranslateBtn.MouseLeave:Connect(function()
    TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
end)

LanguageBtn.MouseEnter:Connect(function()
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

LanguageBtn.MouseLeave:Connect(function()
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

-- Language Selection Frame (Hidden by default)
local LanguageFrame = Instance.new("Frame")
LanguageFrame.Name = "LanguageFrame"
LanguageFrame.Size = UDim2.new(0, 220, 0, 240)
LanguageFrame.Position = UDim2.new(0.5, -110, 0.5, -120)
LanguageFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
LanguageFrame.BorderSizePixel = 0
LanguageFrame.Visible = false
LanguageFrame.Parent = ScreenGui

local LanguageFrameCorner = Instance.new("UICorner")
LanguageFrameCorner.CornerRadius = UDim.new(0, 12)
LanguageFrameCorner.Parent = LanguageFrame

local LanguageFrameStroke = Instance.new("UIStroke")
LanguageFrameStroke.Color = Color3.fromRGB(70, 130, 255)
LanguageFrameStroke.Thickness = 2
LanguageFrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
LanguageFrameStroke.Parent = LanguageFrame

-- Language Frame Header
local LangHeader = Instance.new("Frame")
LangHeader.Name = "LangHeader"
LangHeader.Size = UDim2.new(1, 0, 0, 32)
LangHeader.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
LangHeader.BorderSizePixel = 0
LangHeader.Parent = LanguageFrame

local LangHeaderCorner = Instance.new("UICorner")
LangHeaderCorner.CornerRadius = UDim.new(0, 12)
LangHeaderCorner.Parent = LangHeader

local LangHeaderFix = Instance.new("Frame")
LangHeaderFix.Size = UDim2.new(1, 0, 0, 10)
LangHeaderFix.Position = UDim2.new(0, 0, 1, -10)
LangHeaderFix.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
LangHeaderFix.BorderSizePixel = 0
LangHeaderFix.Parent = LangHeader

local LangTitle = Instance.new("TextLabel")
LangTitle.Name = "LangTitle"
LangTitle.Size = UDim2.new(1, -36, 1, 0)
LangTitle.Position = UDim2.new(0, 10, 0, 0)
LangTitle.BackgroundTransparency = 1
LangTitle.Text = "PILIH BAHASA"
LangTitle.TextColor3 = Color3.fromRGB(70, 130, 255)
LangTitle.TextSize = 13
LangTitle.Font = Enum.Font.GothamBold
LangTitle.TextXAlignment = Enum.TextXAlignment.Left
LangTitle.Parent = LangHeader

local LangCloseBtn = Instance.new("TextButton")
LangCloseBtn.Name = "LangCloseBtn"
LangCloseBtn.Size = UDim2.new(0, 24, 0, 24)
LangCloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
LangCloseBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
LangCloseBtn.Text = "X"
LangCloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
LangCloseBtn.TextSize = 12
LangCloseBtn.Font = Enum.Font.GothamBold
LangCloseBtn.BorderSizePixel = 0
LangCloseBtn.AutoButtonColor = false
LangCloseBtn.Parent = LangHeader

local LangCloseCorner = Instance.new("UICorner")
LangCloseCorner.CornerRadius = UDim.new(0, 6)
LangCloseCorner.Parent = LangCloseBtn

LangCloseBtn.MouseEnter:Connect(function()
    LangCloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
end)

LangCloseBtn.MouseLeave:Connect(function()
    LangCloseBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

-- Scroll Frame for Languages
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Size = UDim2.new(1, -16, 1, -42)
ScrollFrame.Position = UDim2.new(0, 8, 0, 36)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.Parent = LanguageFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 8)
ScrollCorner.Parent = ScrollFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 4)
UIListLayout.Parent = ScrollFrame

-- Language List
local languages = {
    {code = "en", name = "English", flag = "🇬🇧", short = "EN"},
    {code = "es", name = "Spanish", flag = "🇪🇸", short = "ES"},
    {code = "fr", name = "French", flag = "🇫🇷", short = "FR"},
    {code = "de", name = "German", flag = "🇩🇪", short = "DE"},
    {code = "it", name = "Italian", flag = "🇮🇹", short = "IT"},
    {code = "pt", name = "Portuguese", flag = "🇵🇹", short = "PT"},
    {code = "ru", name = "Russian", flag = "🇷🇺", short = "RU"},
    {code = "ja", name = "Japanese", flag = "🇯🇵", short = "JP"},
    {code = "ko", name = "Korean", flag = "🇰🇷", short = "KR"},
    {code = "zh-CN", name = "Chinese", flag = "🇨🇳", short = "CN"},
    {code = "ms-MY", name = "Malaysia", flag = "🇲🇾", short = "MY"},
    {code = "ar", name = "Arabic", flag = "🇸🇦", short = "AR"},
    {code = "hi", name = "Hindi", flag = "🇮🇳", short = "HI"},
    {code = "th", name = "Thai", flag = "🇹🇭", short = "TH"},
    {code = "vi", name = "Vietnamese", flag = "🇻🇳", short = "VN"},
    {code = "nl", name = "Dutch", flag = "🇳🇱", short = "NL"},
    {code = "pl", name = "Polish", flag = "🇵🇱", short = "PL"},
    {code = "tr", name = "Turkish", flag = "🇹🇷", short = "TR"},
    {code = "jw", name = "Jawa", flag = "🇦🇶", short = "JV"},
    {code = "su", name = "Sunda", flag = "🏳️‍⚧️", short = "SU"},
}

-- Create Language Buttons
for i, lang in ipairs(languages) do
    local LangOptionBtn = Instance.new("TextButton")
    LangOptionBtn.Name = "Lang_" .. lang.code
    LangOptionBtn.Size = UDim2.new(1, -8, 0, 32)
    LangOptionBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
    LangOptionBtn.Text = lang.flag .. " " .. lang.name
    LangOptionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    LangOptionBtn.TextSize = 12
    LangOptionBtn.Font = Enum.Font.Gotham
    LangOptionBtn.BorderSizePixel = 0
    LangOptionBtn.AutoButtonColor = false
    LangOptionBtn.Parent = ScrollFrame
    
    local LangOptionCorner = Instance.new("UICorner")
    LangOptionCorner.CornerRadius = UDim.new(0, 6)
    LangOptionCorner.Parent = LangOptionBtn
    
    -- Click event
    LangOptionBtn.MouseButton1Click:Connect(function()
        Settings.TargetLanguage = lang.code
        Settings.LanguageName = lang.name
        Settings.LanguageFlag = lang.flag
        Settings.LanguageShort = lang.short
        
        LanguageBtn.Text = lang.flag .. " " .. lang.short
        InfoLabel.Text = "🇮🇩 Indonesian → " .. lang.flag .. " " .. lang.name
        
        -- Visual feedback
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        task.wait(0.15)
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
        
        -- Close language frame
        LanguageFrame.Visible = false
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
    end)
    
    -- Hover effect
    LangOptionBtn.MouseEnter:Connect(function()
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
    end)
    
    LangOptionBtn.MouseLeave:Connect(function()
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
    end)
end

-- Update ScrollFrame canvas size
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 8)

-- Language Button Click
LanguageBtn.MouseButton1Click:Connect(function()
    LanguageFrame.Visible = not LanguageFrame.Visible
    
    if LanguageFrame.Visible then
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    else
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
    end
end)

-- Language Close Button
LangCloseBtn.MouseButton1Click:Connect(function()
    LanguageFrame.Visible = false
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(64, 88, 128)
end)

-- Google Translate API Function
local function translateWithAPI(text, sourceLang, targetLang)
    local success, result = pcall(function()
        local encodedText = HttpService:UrlEncode(text)
        
        local url = string.format(
            "https://translate.googleapis.com/translate_a/single?client=gtx&sl=%s&tl=%s&dt=t&q=%s",
            sourceLang,
            targetLang,
            encodedText
        )
        
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        if data and data[1] then
            local translatedText = ""
            for _, segment in ipairs(data[1]) do
                if segment[1] then
                    translatedText = translatedText .. segment[1]
                end
            end
            return translatedText
        end
        
        return nil
    end)
    
    if success and result then
        return result
    else
        warn("Translation failed:", result)
        return nil
    end
end

-- Alternative: MyMemory Translation API (backup)
local function translateWithMyMemory(text, sourceLang, targetLang)
    local success, result = pcall(function()
        local encodedText = HttpService:UrlEncode(text)
        
        local url = string.format(
            "https://api.mymemory.translated.net/get?q=%s&langpair=%s|%s",
            encodedText,
            sourceLang,
            targetLang
        )
        
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        if data and data.responseData and data.responseData.translatedText then
            return data.responseData.translatedText
        end
        
        return nil
    end)
    
    if success and result then
        return result
    else
        warn("MyMemory translation failed:", result)
        return nil
    end
end

-- Main translation function with fallbacks
local function translateText(text)
    local translated = translateWithAPI(text, "id", Settings.TargetLanguage)
    
    if translated then
        return translated
    end
    
    translated = translateWithMyMemory(text, "id", Settings.TargetLanguage)
    
    if translated then
        return translated
    end
    
    return text
end

-- Send Chat Function
local function sendChat(message)
    if message and message ~= "" then
        pcall(function()
            local TextChatService = game:GetService("TextChatService")
            local chatChannel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
            
            if chatChannel then
                chatChannel:SendAsync(message)
            else
                game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, "All")
            end
        end)
    end
end

-- Translate & Send Button Click
TranslateBtn.MouseButton1Click:Connect(function()
    local indonesianText = InputBox.Text
    
    if indonesianText and indonesianText ~= "" then
        TranslateBtn.Text = "Tunggu..."
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        
        local englishText = translateText(indonesianText)
        
        if englishText and englishText ~= indonesianText then
            TranslateBtn.Text = "Mengirim..."
            sendChat(englishText)
            
            task.wait(0.5)
            
            TranslateBtn.Text = "Terkirim!"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(40, 200, 100)
            task.wait(1)
            TranslateBtn.Text = "TRANSLATE"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
            
            InputBox.Text = ""
        else
            TranslateBtn.Text = "GAGAL!"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
            task.wait(1.5)
            TranslateBtn.Text = "TRANSLATE"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        end
    else
        TranslateBtn.Text = "TEKS KOSONG"
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        task.wait(1)
        TranslateBtn.Text = "TRANSLATE"
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    end
end)

-- Enter key to send
InputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        TranslateBtn.MouseButton1Click:Fire()
    end
end)

-- Minimize/Maximize Functions
local function minimizeGUI()
    MainFrame.Visible = false
    MinimizedBtn.Visible = true
end

local function maximizeGUI()
    MinimizedBtn.Visible = false
    MainFrame.Visible = true
end

-- Minimize Button Click
MinimizeBtn.MouseButton1Click:Connect(function()
    minimizeGUI()
end)

-- Minimized Button Click
MinimizedBtn.MouseButton1Click:Connect(function()
    maximizeGUI()
end)

-- Close Button Click
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)