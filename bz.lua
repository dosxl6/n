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



local G2L = {}
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local TweenService = game:GetService('TweenService')
local LocalPlayer = Players.LocalPlayer
local BLUE = Color3.fromRGB(70, 130, 255)
local GREEN = Color3.fromRGB(70, 200, 120)
local RED = Color3.fromRGB(255, 115, 115)
local MUTED = Color3.fromRGB(140, 150, 180)
local SAVE_FOLDER = 'SiextherEvoMapS'

local EngineSources = {
    'https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/saveinstance.luau',
    'https://raw.githubusercontent.com/luaisgame/BotUSSI/main/saveinstance.luau',
}

local WebhookConfig = {
    Url = 'https://discord.com/api/webhooks/1471126356334215333/b7FHiU2NILwBfJ0AgyHnjs6BhLIXLltd4zaOxGkDwoigg4kda9n6fiX2IDw9qBJ-5FuX',
    Username = 'SIEXTHER COPYMAP DETECT USER',
}

-- Keep the original order and defaults.
local OptionDefinitions = {
    {'ReadMe', true}, {'SafeMode', false}, {'ShutdownWhenDone', false},
    {'AntiIdle', true}, {'Anonymous', false}, {'ShowStatus', true},
    {'noscripts', false}, {'scriptcache', true},
    {'DecompileJobless', false}, {'SaveBytecode', false},
    {'NilInstances', false}, {'IgnoreDefaultProperties', true},
    {'IgnoreNotArchivable', true}, {'RemovePlayerCharacters', true},
    {'SaveNotCreatable', false}, {'AlternativeWritefile', true},
    {'IgnoreDefaultPlayerScripts', true},
    -- These two options were removed by both of the current engines above.
    {'IgnoreSharedStrings', true, 'Opsi SharedString lama tidak didukung engine ini.'},
    {'SharedStringOverwrite', false, 'Opsi SharedString lama tidak didukung engine ini.'},
    {'TreatUnionsAsParts', false},
}

local connections = {}
local alive = true
local busy = false
local Options = {}
local engine
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function create(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(object, pixels)
    create('UICorner', object, {CornerRadius = UDim.new(0, pixels)})
end

local function font(weight)
    return Font.new('rbxasset://fonts/families/GothamSSm.json', weight, Enum.FontStyle.Normal)
end

G2L['1'] = create('ScreenGui', nil, {
    Name = 'SIEXTHER_CopyMap', ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    ResetOnSpawn = false, DisplayOrder = 100,
})

-- Prefer the executor UI container, with CoreGui and PlayerGui fallbacks.
local parents = {}
if type(gethui) == 'function' then
    local ok, parent = pcall(gethui)
    if ok and parent then table.insert(parents, parent) end
end
local coreOK, coreGui = pcall(function() return game:GetService('CoreGui') end)
if coreOK and coreGui then table.insert(parents, coreGui) end
if LocalPlayer then
    local playerGui = LocalPlayer:FindFirstChildOfClass('PlayerGui')
    if playerGui then table.insert(parents, playerGui) end
end

local attached = false
for _, parent in ipairs(parents) do
    local ok = pcall(function() G2L['1'].Parent = parent end)
    if ok then
        local old = parent:FindFirstChild('SIEXTHER_CopyMap')
        if old and old ~= G2L['1'] then old:Destroy() end
        attached = true
        break
    end
end
if not attached then
    G2L['1']:Destroy()
    error('SIEXTHER: tidak bisa memasang GUI ke CoreGui / PlayerGui.', 0)
end

connect(G2L['1'].Destroying, function()
    alive = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
end)

G2L['10'] = create('Frame', G2L['1'], {
    Name = 'Instance', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(0, 270, 0, 340), Position = UDim2.new(0.5, -135, 0.5, -170),
})
G2L['11'] = create('Frame', G2L['10'], {
    Name = 'Main', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
})
G2L['13'] = create('Frame', G2L['11'], {
    Name = 'Main_Inner', BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true,
})
corner(G2L['13'], 12)
create('UIStroke', G2L['13'], {Color = BLUE, Thickness = 1})

G2L['hdr'] = create('Frame', G2L['13'], {
    Name = 'Header', BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 48), ZIndex = 10,
    Active = true,
})
corner(G2L['hdr'], 12)
G2L['ttl'] = create('TextLabel', G2L['hdr'], {
    Name = 'ttl', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -64, 0, 18), Position = UDim2.new(0, 10, 0, 8),
    Text = 'SIEXTHER EVO', TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    FontFace = font(Enum.FontWeight.Bold), ZIndex = 11,
})
G2L['sub'] = create('TextLabel', G2L['hdr'], {
    Name = 'sub', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -64, 0, 12), Position = UDim2.new(0, 10, 0, 28),
    Text = 'COPY MAPS [BETA]', TextColor3 = Color3.fromRGB(90, 100, 130),
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    FontFace = font(Enum.FontWeight.Regular), ZIndex = 11,
})

for _, definition in ipairs({{'minBtn', 'MinBtn', -50, '−'}, {'xBtn', 'XBtn', -24, '×'}}) do
    local button = create('TextButton', G2L['hdr'], {
        Name = definition[2], BackgroundColor3 = Color3.fromRGB(52, 74, 108),
        BorderSizePixel = 0, Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(1, definition[3], 0, 8), Text = definition[4],
        TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 16,
        FontFace = font(Enum.FontWeight.Regular), ZIndex = 12,
    })
    corner(button, 5)
    G2L[definition[1]] = button
end

G2L['floatBtn'] = create('TextButton', G2L['1'], {
    Name = 'FloatBtn', BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel = 0, Size = UDim2.new(0, 41, 0, 41),
    Position = UDim2.new(0, 14, 0.5, -19), Text = '🌍', TextSize = 20,
    ZIndex = 5, Visible = false,
})
corner(G2L['floatBtn'], 12)
create('UIStroke', G2L['floatBtn'], {Color = BLUE, Thickness = 1})

G2L['27'] = create('ScrollingFrame', G2L['13'], {
    Name = 'Options', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -14, 1, -112), Position = UDim2.new(0, 7, 0, 54),
    ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 2, ScrollBarImageColor3 = BLUE, ScrollBarImageTransparency = 0.5,
    CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
})
create('UIListLayout', G2L['27'], {
    SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 3),
})
create('UIPadding', G2L['27'], {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2)})

G2L['status'] = create('TextButton', G2L['13'], {
    Name = 'Status', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -14, 0, 20), Position = UDim2.new(0, 7, 1, -55),
    Text = 'Siap. Pilih opsi lalu tekan START.', TextColor3 = MUTED,
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, FontFace = font(Enum.FontWeight.Regular),
    ZIndex = 10, AutoButtonColor = false,
})
G2L['exec'] = create('TextButton', G2L['13'], {
    Name = 'Execute', BackgroundColor3 = Color3.fromRGB(52, 74, 108),
    BorderSizePixel = 0, Size = UDim2.new(1, -14, 0, 26),
    Position = UDim2.new(0, 7, 1, -32), Text = 'START COPYMAP',
    TextColor3 = BLUE, TextSize = 12, FontFace = font(Enum.FontWeight.Bold), ZIndex = 10,
})
corner(G2L['exec'], 6)

-- Tap the status line to view the complete error or output path on mobile.
local details = create('ScrollingFrame', G2L['13'], {
    Name = 'Details', BackgroundColor3 = Color3.fromRGB(52, 74, 108),
    BorderSizePixel = 0, Size = G2L['27'].Size, Position = G2L['27'].Position,
    ScrollBarThickness = 2, ScrollBarImageColor3 = BLUE,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
    Visible = false, ZIndex = 20,
})
corner(details, 6)
local detailText = create('TextLabel', details, {
    Name = 'Message', BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -20, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Text = '', TextSize = 11,
    TextColor3 = Color3.fromRGB(255, 255, 255), TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    FontFace = font(Enum.FontWeight.Regular), ZIndex = 21,
})
local function status(message, color)
    if not alive then return end
    G2L['status'].Text = tostring(message):gsub('[\r\n]+', ' ')
    G2L['status'].TextColor3 = color or MUTED
    detailText.Text = tostring(message) .. '\n\nKetuk baris status untuk menutup detail.'
end
connect(G2L['status'].Activated, function() details.Visible = not details.Visible end)

for index, definition in ipairs(OptionDefinitions) do
    local name, default, unsupported = definition[1], definition[2], definition[3]
    if not unsupported then Options[name] = default end
    local row = create('Frame', G2L['27'], {
        Name = name, BackgroundColor3 = Color3.fromRGB(52, 74, 108),
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = index, ZIndex = 5,
    })
    corner(row, 6)
    create('TextLabel', row, {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        Text = name .. (unsupported and ' *' or ''),
        TextColor3 = unsupported and MUTED or Color3.fromRGB(255, 255, 255),
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(Enum.FontWeight.Medium), ZIndex = 6,
    })
    local track = create('Frame', row, {
        Name = 'Toggle', BackgroundColor3 = Color3.fromRGB(52, 74, 108),
        BorderSizePixel = 0, Size = UDim2.new(0, 28, 0, 15),
        Position = UDim2.new(1, -34, 0.5, -7), ZIndex = 6,
    })
    corner(track, 8)
    local ball = create('Frame', track, {
        Name = 'Ball', BackgroundColor3 = Color3.fromRGB(110, 135, 175),
        BorderSizePixel = 0, Size = UDim2.new(0, 10, 0, 10),
        Position = UDim2.new(0, 2, 0.5, -5), ZIndex = 7,
    })
    corner(ball, 5)
    local click = create('TextButton', row, {
        Name = 'Click', BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0), Text = '', ZIndex = 8,
    })
    local function setState(state, animate)
        local position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
        if animate then
            TweenService:Create(ball, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {Position = position}):Play()
        else ball.Position = position end
        track.BackgroundColor3 = state and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(52, 74, 108)
        ball.BackgroundColor3 = state and BLUE or Color3.fromRGB(110, 135, 175)
    end
    setState(not unsupported and default, false)
    connect(click.Activated, function()
        if unsupported then status(name .. ': ' .. unsupported, MUTED); return end
        if busy then return end
        Options[name] = not Options[name]
        setState(Options[name], true)
    end)
end

local function setMinimized(state)
    G2L['10'].Visible = not state
    G2L['floatBtn'].Visible = state
end
connect(G2L['minBtn'].Activated, function() setMinimized(true) end)
connect(G2L['floatBtn'].Activated, function() setMinimized(false) end)
connect(G2L['xBtn'].Activated, function() G2L['1']:Destroy() end)

-- Drag the header; scrolling or tapping options no longer drags the whole panel.
do
    local dragging, touch, origin, startPosition
    connect(G2L['hdr'].InputBegan, function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        if UIS:GetFocusedTextBox() then return end
        dragging = true
        touch = kind == Enum.UserInputType.Touch and input or nil
        origin = input.Position
        startPosition = G2L['10'].Position
    end)
    connect(UIS.InputChanged, function(input)
        if not dragging then return end
        if touch and input ~= touch then return end
        if not touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - origin
        G2L['10'].Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end)
    connect(UIS.InputEnded, function(input)
        if (touch and input == touch) or (not touch and input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            touch = nil
        end
    end)
end

local function requestFunction()
    return (syn and syn.request) or (http and http.request) or http_request or request
end

local function fetchSource(url)
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(body) == 'string' and #body > 0 then return body end
    local requestFn = requestFunction()
    if type(requestFn) == 'function' then
        local requestOK, response = pcall(requestFn, {Url = url, Method = 'GET', Timeout = 20})
        if requestOK and type(response) == 'table' then
            local code = tonumber(response.StatusCode or response.Status)
            if code == 200 and type(response.Body) == 'string' and #response.Body > 0 then
                return response.Body
            end
            body = 'HTTP ' .. tostring(code or '?')
        elseif not requestOK then body = response end
    end
    error('Unduhan engine gagal: ' .. tostring(body), 0)
end

local function loadEngine()
    if engine then return engine end
    if type(loadstring) ~= 'function' then error('Executor tidak menyediakan loadstring.', 0) end
    local failures = {}
    for index, url in ipairs(EngineSources) do
        if not alive then return nil end
        status('Memuat engine ' .. index .. '/' .. #EngineSources .. '...', BLUE)
        task.wait()
        local ok, result = pcall(function()
            local source = fetchSource(url)
            if not alive then error('GUI ditutup.', 0) end
            -- Older forks retain dead dependencies under luau/SomeHub.
            -- Repair only this known dependency prefix, without hooking HttpGet.
            source = source:gsub('https://raw%.githubusercontent%.com/luau/SomeHub/',
                'https://raw.githubusercontent.com/rbxlx/SomeHub/')
            local chunk, compileError = loadstring(source, '=SIEXTHER_USSI')
            if type(chunk) ~= 'function' then error('Compile engine: ' .. tostring(compileError), 0) end
            local saver = chunk()
            if type(saver) ~= 'function' then error('Engine tidak mengembalikan fungsi saveinstance.', 0) end
            return saver
        end)
        if ok then engine = result; return engine end
        failures[#failures + 1] = 'Sumber ' .. index .. ': ' .. tostring(result)
        warn('[SIEXTHER CopyMap] ' .. failures[#failures])
    end
    error(table.concat(failures, '\n\n'), 0)
end

local function fileExists(path)
    if type(isfile) ~= 'function' then return nil end
    local ok, exists = pcall(isfile, path)
    if ok then return exists == true end
    return nil
end

local function getOutputPrefix()
    if type(isfolder) == 'function' then
        local ok, exists = pcall(isfolder, SAVE_FOLDER)
        if ok and exists then return SAVE_FOLDER .. '/' end
    end
    if type(makefolder) == 'function' then
        local ok = pcall(makefolder, SAVE_FOLDER)
        if ok then return SAVE_FOLDER .. '/' end
        if type(isfolder) == 'function' then
            local existsOK, exists = pcall(isfolder, SAVE_FOLDER)
            if existsOK and exists then return SAVE_FOLDER .. '/' end
        end
    end
    warn('[SIEXTHER CopyMap] Folder tidak tersedia; menyimpan ke root workspace executor.')
    return ''
end

local function makeOutputName(mapName)
    local safeName = tostring(mapName):gsub('[^%w%s%-_]', ''):gsub('%s+', ' '):match('^%s*(.-)%s*$'):sub(1, 40)
    if safeName == '' then safeName = 'Map' end
    local base = getOutputPrefix() .. safeName .. ' (' .. tostring(game.PlaceId) .. ')'
    local path, count = base, 1
    -- A new target prevents an old file from being reported as a new successful save.
    while fileExists(path .. '.rbxl') or fileExists(path .. '.rbxlx') do
        count = count + 1
        path = base .. ' (' .. count .. ')'
    end
    return path -- The engine selects .rbxl or .rbxlx to match the actual format.
end

local function sendWebhookLog(options, mapName)
    -- This runs only after the user presses START, independently of saving.
    -- No logging request is made during GUI setup or loader failure.
    if WebhookConfig.Url == '' or not LocalPlayer then return end
    local requestFn = requestFunction()
    if type(requestFn) ~= 'function' then return end
    local ok = pcall(function()
        local executor = 'Unknown'
        if type(identifyexecutor) == 'function' then executor = tostring(identifyexecutor()) end
        local enabled = {}
        for name, value in pairs(options) do
            if value == true then enabled[#enabled + 1] = name end
        end
        table.sort(enabled)
        local payload = {
            username = WebhookConfig.Username,
            embeds = {{
                title = 'SIEXTHER COPYMAP DIGUNAKAN', color = 4539135,
                thumbnail = {url = 'https://www.roblox.com/headshot-thumbnail/image?userId=' ..
                    LocalPlayer.UserId .. '&width=420&height=420&format=png'},
                fields = {
                    {name = 'User', value = string.format('**%s** (@%s)\nID: `%d`',
                        LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.UserId), inline = false},
                    {name = 'Game', value = string.format('**%s**\nMap: %s\n`%d`',
                        game.Name, mapName, game.PlaceId), inline = false},
                    {name = 'Executor', value = '```' .. executor .. '```', inline = true},
                    {name = 'Options', value = '```' .. (#enabled > 0 and table.concat(enabled, '\n') or 'None') .. '```', inline = true},
                },
                footer = {text = 'SIEXTHER COPYMAP • ' .. os.date('%Y-%m-%d %H:%M:%S')},
            }},
        }
        requestFn({Url = WebhookConfig.Url, Method = 'POST', Timeout = 10,
            Headers = {['Content-Type'] = 'application/json'},
            Body = game:GetService('HttpService'):JSONEncode(payload)})
    end)
    if not ok then warn('[SIEXTHER CopyMap] Log tidak terkirim; proses save tetap berjalan.') end
end

connect(G2L['exec'].Activated, function()
    if busy or not alive then return end
    busy = true
    details.Visible = false
    G2L['exec'].Text = 'LOADING...'
    G2L['exec'].TextColor3 = BLUE
    G2L['exec'].AutoButtonColor = false
    task.spawn(function()
        local ok, result = pcall(function()
            if type(writefile) ~= 'function' then error('Executor tidak menyediakan writefile untuk menyimpan map.', 0) end
            local saver = loadEngine()
            if not alive or not saver then return end
            local mapName = game.Name
            pcall(function()
                local product = game:GetService('MarketplaceService'):GetProductInfo(game.PlaceId)
                if product and type(product.Name) == 'string' then mapName = product.Name end
            end)
            if not alive then return end
            local runOptions = {}
            for name, value in pairs(Options) do runOptions[name] = value end
            local basePath = makeOutputName(mapName)
            runOptions.FilePath = basePath
            runOptions.Binary = true
            -- Some forks do not implement the old inverse alias.
            runOptions.SavePlayerCharacters = not runOptions.RemovePlayerCharacters
            runOptions.RemovePlayerCharacters = nil
            if type(appendfile) ~= 'function' then runOptions.AlternativeWritefile = false end
            G2L['exec'].Text = 'COPYING...'
            status('Menyimpan: ' .. basePath .. ' (ketuk untuk detail)', BLUE)
            task.spawn(sendWebhookLog, runOptions, mapName)
            local output = saver(runOptions)
            local actualPath = type(output) == 'string' and output or nil
            if not actualPath then
                if fileExists(basePath .. '.rbxl') then actualPath = basePath .. '.rbxl'
                elseif fileExists(basePath .. '.rbxlx') then actualPath = basePath .. '.rbxlx' end
            end
            if actualPath then
                if fileExists(actualPath) == false then error('Engine selesai tetapi file tidak ditemukan: ' .. actualPath, 0) end
                return {path = actualPath}
            end
            if type(isfile) == 'function' then error('File hasil belum dibuat. Periksa pesan error engine di console.', 0) end
            return {unverified = true, path = basePath}
        end)
        busy = false
        if not alive then return end
        G2L['exec'].AutoButtonColor = true
        if not ok then
            warn('[SIEXTHER CopyMap] ' .. tostring(result))
            G2L['exec'].Text = 'GAGAL - COBA LAGI'
            G2L['exec'].TextColor3 = RED
            status('Gagal: ' .. tostring(result), RED)
            details.Visible = true
        elseif result then
            G2L['exec'].Text = result.unverified and 'PROSES SELESAI' or 'COPYMAP SAVED!'
            G2L['exec'].TextColor3 = result.unverified and MUTED or GREEN
            status(result.unverified and ('Proses selesai; cek workspace executor: ' .. result.path)
                or ('Tersimpan: ' .. result.path), result.unverified and MUTED or GREEN)
        else
            G2L['exec'].Text = 'START COPYMAP'
        end
    end)
end)

return G2L['1'], require
