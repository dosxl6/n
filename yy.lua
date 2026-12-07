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

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local Players          = game:GetService("Players")
local LP               = Players.LocalPlayer


local BG     = Color3.fromRGB(43, 62, 91)
local DARK   = Color3.fromRGB(43, 62, 91)
local ACCENT = Color3.fromRGB(70, 130, 255)
local BTN    = Color3.fromRGB(52, 74, 108)
local BTN_ON = Color3.fromRGB(70, 130, 255)
local TEXT   = Color3.fromRGB(255, 255, 255)
local MUTED  = Color3.fromRGB(110, 115, 165)

-- ── Lighting helpers ─────────────────────────
local origLight = {
    Ambient    = Lighting.Ambient,
    Brightness = Lighting.Brightness,
    ClockTime  = Lighting.ClockTime,
    FogColor   = Lighting.FogColor,
    FogEnd     = Lighting.FogEnd,
}

local function getEff(cls, name)
    local e = Lighting:FindFirstChild(name)
    if e then return e end
    e = Instance.new(cls)
    e.Name = name
    e.Parent = Lighting
    return e
end

local function remEff(list)
    for _, n in pairs(list) do
        local e = Lighting:FindFirstChild(n)
        if e then e:Destroy() end
    end
end

-- ── Shader definitions ───────────────────────
local SHADERS = {
    {
        name  = "RTX SHADER",
        color = Color3.fromRGB(100, 180, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B1")
            b.Intensity = 1.5; b.Size = 24; b.Threshold = 0.85
            local c = getEff("ColorCorrectionEffect","SX_C1")
            c.Brightness = 0.05; c.Contrast = 0.2; c.Saturation = 0.3
            c.TintColor = Color3.fromRGB(240,248,255)
            local s = getEff("SunRaysEffect","SX_S1")
            s.Intensity = 0.25; s.Spread = 0.5
            Lighting.Ambient = Color3.fromRGB(80,90,120)
            Lighting.Brightness = 3
        end,
        off = function() remEff({"SX_B1","SX_C1","SX_S1"}) end,
    },
    {
        name  = "SHADER FULL MAX FPS",
        color = Color3.fromRGB(80, 255, 150),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C2")
            c.Brightness = 0.08; c.Contrast = 0.15; c.Saturation = -0.1
            c.TintColor = Color3.fromRGB(255,255,255)
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(120,120,120)
        end,
        off = function() remEff({"SX_C2"}) end,
    },
    {
        name  = "REALISTIC SHADER",
        color = Color3.fromRGB(255, 200, 100),
        on = function()
            local b = getEff("BloomEffect","SX_B3")
            b.Intensity = 0.8; b.Size = 16; b.Threshold = 0.9
            local c = getEff("ColorCorrectionEffect","SX_C3")
            c.Brightness = 0.02; c.Contrast = 0.25; c.Saturation = 0.4
            c.TintColor = Color3.fromRGB(255,248,235)
            local s = getEff("SunRaysEffect","SX_S3")
            s.Intensity = 0.2; s.Spread = 0.4
            Lighting.Ambient = Color3.fromRGB(90,85,75)
            Lighting.Brightness = 2.5; Lighting.ClockTime = 14
        end,
        off = function() remEff({"SX_B3","SX_C3","SX_S3"}) end,
    },
    {
        name  = "ULTRA GRAPHICS SHADER",
        color = Color3.fromRGB(200, 100, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B4")
            b.Intensity = 2.5; b.Size = 28; b.Threshold = 0.75
            local c = getEff("ColorCorrectionEffect","SX_C4")
            c.Brightness = 0.1; c.Contrast = 0.35; c.Saturation = 0.5
            c.TintColor = Color3.fromRGB(235,245,255)
            local s = getEff("SunRaysEffect","SX_S4")
            s.Intensity = 0.35; s.Spread = 0.7
            local d = getEff("DepthOfFieldEffect","SX_D4")
            d.FocusDistance = 50; d.InFocusRadius = 30
            d.NearIntensity = 0.05; d.FarIntensity = 0.3
            Lighting.Ambient = Color3.fromRGB(60,65,90); Lighting.Brightness = 3.5
        end,
        off = function() remEff({"SX_B4","SX_C4","SX_S4","SX_D4"}) end,
    },
    {
        name  = "CINEMATIC SHADER",
        color = Color3.fromRGB(255, 140, 100),
        on = function()
            local b = getEff("BloomEffect","SX_B5")
            b.Intensity = 1.2; b.Size = 20; b.Threshold = 0.88
            local c = getEff("ColorCorrectionEffect","SX_C5")
            c.Brightness = -0.05; c.Contrast = 0.4; c.Saturation = 0.2
            c.TintColor = Color3.fromRGB(255,235,210)
            local d = getEff("DepthOfFieldEffect","SX_D5")
            d.FocusDistance = 40; d.InFocusRadius = 20
            d.NearIntensity = 0.2; d.FarIntensity = 0.6
            local s = getEff("SunRaysEffect","SX_S5")
            s.Intensity = 0.15; s.Spread = 0.3
            Lighting.Ambient = Color3.fromRGB(70,55,45); Lighting.Brightness = 2.8
        end,
        off = function() remEff({"SX_B5","SX_C5","SX_D5","SX_S5"}) end,
    },
    {
        name  = "NIGHT SHADERS",
        color = Color3.fromRGB(80, 100, 220),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C6")
            c.Brightness = -0.2; c.Contrast = 0.3; c.Saturation = -0.15
            c.TintColor = Color3.fromRGB(180,190,255)
            local b = getEff("BloomEffect","SX_B6")
            b.Intensity = 2.0; b.Size = 22; b.Threshold = 0.7
            Lighting.Ambient    = Color3.fromRGB(20,25,60)
            Lighting.Brightness = 0.5
            Lighting.ClockTime  = 0
            Lighting.FogColor   = Color3.fromRGB(10,15,40)
            Lighting.FogEnd     = 500
        end,
        off = function()
            remEff({"SX_C6","SX_B6"})
            Lighting.ClockTime = origLight.ClockTime
            Lighting.FogColor  = origLight.FogColor
            Lighting.FogEnd    = origLight.FogEnd
        end,
    },
    {
        name  = "8 BIT SHADERS",
        color = Color3.fromRGB(255, 100, 150),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C7")
            c.Brightness = 0.15; c.Contrast = 0.6; c.Saturation = 0.8
            c.TintColor = Color3.fromRGB(255,240,255)
            Lighting.Brightness = 2
            Lighting.Ambient    = Color3.fromRGB(80,80,80)
        end,
        off = function() remEff({"SX_C7"}) end,
    },
    {
        name  = "SUNRISE SHADERS",
        color = Color3.fromRGB(255, 175, 80),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C8")
            c.Brightness = 0.14; c.Contrast = 0.22; c.Saturation = 0.45
            c.TintColor = Color3.fromRGB(255, 235, 180)
            local b = getEff("BloomEffect","SX_B8")
            b.Intensity = 1.4; b.Size = 22; b.Threshold = 0.82
            local s = getEff("SunRaysEffect","SX_S8")
            s.Intensity = 0.45; s.Spread = 0.75
            Lighting.Ambient    = Color3.fromRGB(130, 90, 55)
            Lighting.Brightness = 3.2
            Lighting.ClockTime  = 6.5
        end,
        off = function()
            remEff({"SX_C8","SX_B8","SX_S8"})
            Lighting.ClockTime = origLight.ClockTime
        end,
    },
    {
        name  = "SUNSET SHADERS",
        color = Color3.fromRGB(255, 110, 70),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C10")
            c.Brightness = 0.06; c.Contrast = 0.3; c.Saturation = 0.55
            c.TintColor = Color3.fromRGB(255, 190, 150)
            local b = getEff("BloomEffect","SX_B10")
            b.Intensity = 1.6; b.Size = 26; b.Threshold = 0.78
            local s = getEff("SunRaysEffect","SX_S10")
            s.Intensity = 0.5; s.Spread = 0.85
            Lighting.Ambient    = Color3.fromRGB(140, 70, 60)
            Lighting.Brightness = 2.4
            Lighting.ClockTime  = 18.5
        end,
        off = function()
            remEff({"SX_C10","SX_B10","SX_S10"})
            Lighting.ClockTime = origLight.ClockTime
        end,
    },
    {
        name  = "SNOW SHADERS",
        color = Color3.fromRGB(200, 225, 255),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C11")
            c.Brightness = 0.18; c.Contrast = 0.1; c.Saturation = -0.35
            c.TintColor = Color3.fromRGB(225, 240, 255)
            local b = getEff("BloomEffect","SX_B11")
            b.Intensity = 1.0; b.Size = 20; b.Threshold = 0.85
            Lighting.Ambient    = Color3.fromRGB(160, 175, 195)
            Lighting.Brightness = 3.4
            Lighting.FogColor   = Color3.fromRGB(210, 225, 240)
            Lighting.FogEnd     = 700
        end,
        off = function()
            remEff({"SX_C11","SX_B11"})
            Lighting.FogColor = origLight.FogColor
            Lighting.FogEnd   = origLight.FogEnd
        end,
    },
    {
        name  = "THUNDER SHADERS",
        color = Color3.fromRGB(120, 130, 160),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C12")
            c.Brightness = -0.15; c.Contrast = 0.5; c.Saturation = -0.4
            c.TintColor = Color3.fromRGB(190, 200, 220)
            local b = getEff("BloomEffect","SX_B12")
            b.Intensity = 0.6; b.Size = 14; b.Threshold = 0.95
            Lighting.Ambient    = Color3.fromRGB(45, 48, 60)
            Lighting.Brightness = 1.1
            Lighting.FogColor   = Color3.fromRGB(60, 63, 75)
            Lighting.FogEnd     = 350
        end,
        off = function()
            remEff({"SX_C12","SX_B12"})
            Lighting.FogColor = origLight.FogColor
            Lighting.FogEnd   = origLight.FogEnd
        end,
    },
    {
        name  = "VERY ULTRA HIGH GRAPHICS",
        color = Color3.fromRGB(255, 60, 180),
        on = function()
            local b = getEff("BloomEffect","SX_B13")
            b.Intensity = 3.2; b.Size = 32; b.Threshold = 0.6
            local c = getEff("ColorCorrectionEffect","SX_C13")
            c.Brightness = 0.12; c.Contrast = 0.5; c.Saturation = 0.55
            c.TintColor = Color3.fromRGB(250,250,255)
            local s = getEff("SunRaysEffect","SX_S13")
            s.Intensity = 0.5; s.Spread = 0.9
            local d = getEff("DepthOfFieldEffect","SX_D13")
            d.FocusDistance = 55; d.InFocusRadius = 35
            d.NearIntensity = 0.1; d.FarIntensity = 0.35
            Lighting.Ambient    = Color3.fromRGB(90,95,130)
            Lighting.Brightness = 4.2
        end,
        off = function() remEff({"SX_B13","SX_C13","SX_S13","SX_D13"}) end,
    },
    {
        name  = "ROBLOX 4K GRAPHIC SHADER",
        color = Color3.fromRGB(60, 220, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B14")
            b.Intensity = 1.1; b.Size = 12; b.Threshold = 0.92
            local c = getEff("ColorCorrectionEffect","SX_C14")
            c.Brightness = 0.05; c.Contrast = 0.42; c.Saturation = 0.35
            c.TintColor = Color3.fromRGB(245,250,255)
            local s = getEff("SunRaysEffect","SX_S14")
            s.Intensity = 0.2; s.Spread = 0.35
            Lighting.Ambient    = Color3.fromRGB(100,105,120)
            Lighting.Brightness = 3
        end,
        off = function() remEff({"SX_B14","SX_C14","SX_S14"}) end,
    },
    {
        name  = "HDR GRAPHICS SHADERS",
        color = Color3.fromRGB(255, 220, 50),
        on = function()
            local b = getEff("BloomEffect","SX_B9")
            b.Intensity = 3.0; b.Size = 30; b.Threshold = 0.65
            local c = getEff("ColorCorrectionEffect","SX_C9")
            c.Brightness = 0.12; c.Contrast = 0.45; c.Saturation = 0.6
            c.TintColor = Color3.fromRGB(255,250,240)
            local s = getEff("SunRaysEffect","SX_S9")
            s.Intensity = 0.4; s.Spread = 0.8
            local d = getEff("DepthOfFieldEffect","SX_D9")
            d.FocusDistance = 60; d.InFocusRadius = 40
            d.NearIntensity = 0.08; d.FarIntensity = 0.25
            Lighting.Ambient    = Color3.fromRGB(85,90,115)
            Lighting.Brightness = 4.0
        end,
        off = function() remEff({"SX_B9","SX_C9","SX_S9","SX_D9"}) end,
    },
}

-- ── GUI parent (executor safe) ────────────────
local guiParent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

-- ── ScreenGui ─────────────────────────────────
local SG = Instance.new("ScreenGui")
SG.Name           = "SIEXTHERShaders"
SG.ResetOnSpawn   = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
SG.DisplayOrder   = 999
SG.Parent         = guiParent

-- ── Tiny helpers ──────────────────────────────
local function mk(cls, props, par)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function rnd(r, p)
    mk("UICorner", {CornerRadius = UDim.new(0, r)}, p)
end
local function strk(col, thk, tr, p)
    mk("UIStroke", {Color = col, Thickness = thk, Transparency = tr}, p)
end
local TI = function(t, s, d)
    return TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out)
end


local Main = mk("Frame", {
    Name             = "Main",
    Size             = UDim2.new(0, 188, 0, 316),
    Position         = UDim2.new(0.5, -94, 0.5, -158),
    BackgroundColor3 = BG,
    BorderSizePixel  = 0,
    ClipsDescendants = true,
    ZIndex           = 2,
}, SG)
rnd(10, Main)
strk(ACCENT, 1.5, 0.25, Main)

-- subtle inner gradient
mk("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 74, 108)),
        ColorSequenceKeypoint.new(1, BG),
    }),
    Rotation = 135,
}, Main)

-- ══════════════════════════════════════════════
--   TITLE BAR
-- ══════════════════════════════════════════════
local TBar = mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = DARK,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, Main)
rnd(10, TBar)

-- fill bottom corners of titlebar
mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 12),
    Position         = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = DARK,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, TBar)

-- bottom border line
mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 1),
    Position         = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = ACCENT,
    BorderSizePixel  = 0,
    ZIndex           = 4,
    BackgroundTransparency = 0.65,
}, TBar)

-- icon + title
mk("TextLabel", {
    Size                 = UDim2.new(1, -78, 1, 0),
    Position             = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1,
    Text                 = "SIEXTHER SHADER",
    TextColor3           = ACCENT,
    TextSize             = 11,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 5,
}, TBar)

mk("TextLabel", {
    Size                 = UDim2.new(0, 60, 0, 10),
    Position             = UDim2.new(0, 10, 0, 23),
    BackgroundTransparency = 1,
    Text                 = "Made By Hann.Siexther",
    TextColor3           = MUTED,
    TextSize             = 6,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 5,
}, TBar)

-- ── Minimize button ───────────────────────────
local MinBtn = mk("TextButton", {
    Size             = UDim2.new(0, 23, 0, 23),
    Position         = UDim2.new(1, -50, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(52, 74, 108),
    BorderSizePixel  = 0,
    Text             = "–",
    TextColor3       = Color3.fromRGB(100, 200, 255),
    TextSize         = 14,
    Font             = Enum.Font.GothamBold,
    ZIndex           = 6,
    AutoButtonColor  = false,
}, TBar)
rnd(6, MinBtn)

-- ── Close button ──────────────────────────────
local CloseBtn = mk("TextButton", {
    Size             = UDim2.new(0, 23, 0, 23),
    Position         = UDim2.new(1, -25, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(52, 74, 108),
    BorderSizePixel  = 0,
    Text             = "X",
    TextColor3       = Color3.fromRGB(255, 85, 85),
    TextSize         = 10,
    Font             = Enum.Font.GothamBold,
    ZIndex           = 6,
    AutoButtonColor  = false,
}, TBar)
rnd(6, CloseBtn)

-- button hover effects
for _, b in pairs({MinBtn, CloseBtn}) do
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TI(0.12), {BackgroundColor3 = Color3.fromRGB(64, 88, 128)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TI(0.12), {BackgroundColor3 = Color3.fromRGB(52, 74, 108)}):Play()
    end)
end

-- ── Section label ─────────────────────────────
mk("TextLabel", {
    Size                 = UDim2.new(1, -14, 0, 13),
    Position             = UDim2.new(0, 8, 0, 41),
    BackgroundTransparency = 1,
    Text                 = "——— PILIH SHADER ———",
    TextColor3           = MUTED,
    TextSize             = 7,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 3,
}, Main)

-- divider
mk("Frame", {
    Size             = UDim2.new(1, -16, 0, 1),
    Position         = UDim2.new(0, 8, 0, 54),
    BackgroundColor3 = ACCENT,
    BackgroundTransparency = 0.8,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, Main)

-- ══════════════════════════════════════════════
--   SCROLL FRAME
-- ══════════════════════════════════════════════
local Scroll = mk("ScrollingFrame", {
    Size                 = UDim2.new(1, -10, 1, -62),
    Position             = UDim2.new(0, 5, 0, 58),
    BackgroundTransparency = 1,
    BorderSizePixel      = 0,
    ScrollBarThickness   = 2,
    ScrollBarImageColor3 = ACCENT,
    ScrollBarImageTransparency = 0.45,
    CanvasSize           = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize  = Enum.AutomaticSize.Y,
    ZIndex               = 3,
}, Main)

mk("UIListLayout", {
    Padding                  = UDim.new(0, 4),
    SortOrder                = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment      = Enum.HorizontalAlignment.Center,
}, Scroll)

mk("UIPadding", {
    PaddingTop    = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft   = UDim.new(0, 2),
    PaddingRight  = UDim.new(0, 2),
}, Scroll)

-- ══════════════════════════════════════════════
--   SHADER BUTTONS  (icon dihapus, hanya teks)
-- ══════════════════════════════════════════════
local activeState = {}
local btnRefs     = {}

local function refreshBtn(data)
    local isOn = activeState[data.name]
    local btn  = btnRefs[data.name]
    if not btn then return end

    local pill = btn:FindFirstChild("Pill")
    local ind  = pill and pill:FindFirstChild("Ind")
    local plbl = pill and pill:FindFirstChild("Lbl")
    local pst  = pill and pill:FindFirstChildOfClass("UIStroke")
    local bst  = btn:FindFirstChildOfClass("UIStroke")
    local glow = btn:FindFirstChild("Glow")
    local tw   = TI(0.18)

    TweenService:Create(btn, tw, {
        BackgroundColor3 = isOn and BTN_ON or BTN
    }):Play()

    if bst then
        TweenService:Create(bst, tw, {
            Color        = isOn and ACCENT or Color3.fromRGB(52, 52, 72),
            Transparency = isOn and 0.05 or 0.72,
        }):Play()
    end
    if glow then
        TweenService:Create(glow, tw, {
            BackgroundTransparency = isOn and 0.82 or 1,
        }):Play()
    end
    if pill then
        TweenService:Create(pill, tw, {
            BackgroundColor3 = isOn and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(52, 74, 108)
        }):Play()
    end
    if pst then
        TweenService:Create(pst, tw, {
            Color        = isOn and ACCENT or Color3.fromRGB(52, 52, 72),
            Transparency = isOn and 0.1 or 0.72,
        }):Play()
    end
    if ind then
        TweenService:Create(ind, tw, {
            Position         = isOn and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
            BackgroundColor3 = isOn and ACCENT or Color3.fromRGB(64, 88, 128),
        }):Play()
    end
    if plbl then
        plbl.Text      = isOn and "ON" or "OFF"
        plbl.TextColor3 = isOn and ACCENT or MUTED
    end
end

for i, data in ipairs(SHADERS) do
    -- main button
    local Btn = mk("TextButton", {
        Name             = data.name,
        Size             = UDim2.new(1, -4, 0, 32),
        BackgroundColor3 = BTN,
        BorderSizePixel  = 0,
        Text             = "",
        LayoutOrder      = i,
        AutoButtonColor  = false,
        ZIndex           = 4,
    }, Scroll)
    rnd(8, Btn)
    strk(Color3.fromRGB(52, 52, 72), 1, 0.72, Btn)

    -- accent glow (visible when ON)
    local Glow = mk("Frame", {
        Name                 = "Glow",
        Size                 = UDim2.new(1, 0, 1, 0),
        BackgroundColor3     = data.color,
        BackgroundTransparency = 1,
        BorderSizePixel      = 0,
        ZIndex               = 4,
    }, Btn)
    rnd(8, Glow)

    -- left color stripe (menggantikan ikon)
    local stripe = mk("Frame", {
        Size             = UDim2.new(0, 3, 0.52, 0),
        Position         = UDim2.new(0, 8, 0.24, 0),
        BackgroundColor3 = data.color,
        BorderSizePixel  = 0,
        ZIndex           = 5,
    }, Btn)
    rnd(3, stripe)

    -- shader name (mulai lebih ke kiri karena tidak ada ikon)
    mk("TextLabel", {
        Size                 = UDim2.new(1, -68, 1, 0),
        Position             = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text                 = data.name,
        TextColor3           = TEXT,
        TextSize             = 9,
        Font                 = Enum.Font.GothamBold,
        TextXAlignment       = Enum.TextXAlignment.Left,
        TextTruncate         = Enum.TextTruncate.AtEnd,
        ZIndex               = 5,
    }, Btn)

    -- toggle pill background
    local Pill = mk("Frame", {
        Name             = "Pill",
        Size             = UDim2.new(0, 40, 0, 20),
        Position         = UDim2.new(1, -46, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(52, 74, 108),
        BorderSizePixel  = 0,
        ZIndex           = 5,
    }, Btn)
    rnd(10, Pill)
    strk(Color3.fromRGB(52, 52, 72), 1, 0.72, Pill)

    -- sliding circle
    local Ind = mk("Frame", {
        Name             = "Ind",
        Size             = UDim2.new(0, 12, 0, 12),
        Position         = UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = Color3.fromRGB(64, 88, 128),
        BorderSizePixel  = 0,
        ZIndex           = 6,
    }, Pill)
    rnd(6, Ind)

    -- ON/OFF label
    mk("TextLabel", {
        Name                 = "Lbl",
        Size                 = UDim2.new(1, -14, 1, 0),
        Position             = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text                 = "OFF",
        TextColor3           = MUTED,
        TextSize             = 6,
        Font                 = Enum.Font.GothamBold,
        ZIndex               = 6,
    }, Pill)

    btnRefs[data.name] = Btn

    -- hover
    Btn.MouseEnter:Connect(function()
        if not activeState[data.name] then
            TweenService:Create(Btn, TI(0.12), {BackgroundColor3 = Color3.fromRGB(52, 74, 108)}):Play()
        end
    end)
    Btn.MouseLeave:Connect(function()
        if not activeState[data.name] then
            TweenService:Create(Btn, TI(0.12), {BackgroundColor3 = BTN}):Play()
        end
    end)

    -- click toggle
    Btn.MouseButton1Click:Connect(function()
        activeState[data.name] = not activeState[data.name]
        if activeState[data.name] then data.on() else data.off() end
        refreshBtn(data)
    end)
end

-- ══════════════════════════════════════════════
--   FLOATING BUTTON (minimized state)
-- ══════════════════════════════════════════════
local FloatBtn = mk("TextButton", {
    Name             = "FloatBtn",
    Size             = UDim2.new(0, 40, 0, 40),
    Position         = UDim2.new(0, 18, 0.5, -22),
    BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel  = 0,
    Text             = "🪐",
    TextSize         = 20,
    Visible          = false,
    ZIndex           = 10,
    AutoButtonColor  = false,
}, SG)
rnd(12, FloatBtn)

do
    local drag, ds, sp = false, nil, nil
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; ds = i.Position; sp = Main.Position
        end
    end)
    TBar.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement
                  or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            Main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X,
                                      sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
end

-- Float button drag (with click detection)
local fbDrag, fbDS, fbSP, fbMoved = false, nil, nil, false
FloatBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        fbDrag = true; fbMoved = false
        fbDS = i.Position; fbSP = FloatBtn.Position
    end
end)
FloatBtn.InputChanged:Connect(function(i)
    if fbDrag and (i.UserInputType == Enum.UserInputType.MouseMovement
               or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - fbDS
        if math.abs(d.X) > 5 or math.abs(d.Y) > 5 then fbMoved = true end
        FloatBtn.Position = UDim2.new(fbSP.X.Scale, fbSP.X.Offset + d.X,
                                      fbSP.Y.Scale,  fbSP.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then fbDrag = false end
end)

-- ══════════════════════════════════════════════
--   MINIMIZE  →  floating 🩷
-- ══════════════════════════════════════════════
MinBtn.MouseButton1Click:Connect(function()
    TweenService:Create(Main, TI(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 188, 0, 0),
    }):Play()
    task.wait(0.22)
    Main.Visible    = false
    FloatBtn.Visible = true
    FloatBtn.Size   = UDim2.new(0, 0, 0, 0)
    TweenService:Create(FloatBtn, TI(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 44, 0, 44),
    }):Play()
end)

-- ══════════════════════════════════════════════
--   RESTORE from floating
-- ══════════════════════════════════════════════
FloatBtn.MouseButton1Click:Connect(function()
    if fbMoved then return end
    FloatBtn.Visible = false
    Main.Visible     = true
    Main.Size        = UDim2.new(0, 188, 0, 0)
    TweenService:Create(Main, TI(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 188, 0, 316),
    }):Play()
end)

-- ══════════════════════════════════════════════
--   CLOSE  →  destroy script
-- ══════════════════════════════════════════════
CloseBtn.MouseButton1Click:Connect(function()
    -- disable all active shaders first
    for _, d in ipairs(SHADERS) do
        if activeState[d.name] then
            pcall(d.off)
        end
    end
    -- restore original lighting
    Lighting.Ambient    = origLight.Ambient
    Lighting.Brightness = origLight.Brightness
    Lighting.ClockTime  = origLight.ClockTime
    Lighting.FogColor   = origLight.FogColor
    Lighting.FogEnd     = origLight.FogEnd

    TweenService:Create(Main, TI(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size                 = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    }):Play()
    task.wait(0.22)
    SG:Destroy()
end)
