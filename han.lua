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


local environment = (type(getgenv) == "function" and getgenv()) or _G
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
assert(player, "Run SIEXTHER notifications on the client.")

local previous = environment.__SIEXTHER_IOS_NOTIFICATIONS
if type(previous) == "table" and type(previous.Destroy) == "function" then
    pcall(previous.Destroy)
end

local Config = {
    AppName = "SIEXTHER EVO",
    Width = 240,
    Margin = 12,
    Top = 5, -- Near the screen's safe top edge, without the Roblox topbar offset.
    Gap = 5,
    Radius = 15,
    MaxVisible = 3,
    MaxQueued = 40,
    Accent = Color3.fromRGB(70, 130, 255),
    Background = Color3.fromRGB(70, 130, 255),
    BackgroundTransparency = 0.48,
    BodySize = 11,
    Text = Color3.fromRGB(255, 255, 255),
    Secondary = Color3.fromRGB(219, 232, 255),
    SoundId = "rbxassetid://18723584764",
    Volume = 0.22,
    NativeBlur = true,
}

local Controller = { Config = Config }
local active, pending, connections, records = {}, {}, {}, {}
local destroyed, dragging, pumping, pumpAgain = false, nil, false, false
local sequence = 0
local blurStatus = "not-attempted"
local pump, reflow, dismiss, layoutRecord

local function make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function connect(signal, callback, bucket)
    local connection = signal:Connect(callback)
    table.insert(bucket or connections, connection)
    return connection
end

local function cancelThread(thread)
    if thread then
        pcall(task.cancel, thread)
    end
end

local function cancelTween(tween)
    if tween then
        tween:Cancel()
    end
end

local function tween(record, slot, object, duration, style, direction, goal)
    cancelTween(record.tweens[slot])
    local result = TweenService:Create(object, TweenInfo.new(duration, style, direction), goal)
    record.tweens[slot] = result
    result:Play()
    return result
end

local function corner(object, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
end

local gui = make("ScreenGui", {
    Name = "SIEXTHER_iOS_Notifications",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 10000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
-- Existing global glass wrappers must leave this deliberately styled GUI alone.
gui:SetAttribute("VIPGlassIgnore", true)
pcall(function()
    gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
    gui.ClipToDeviceSafeArea = true
end)

local playerGui = player:WaitForChild("PlayerGui")
local coreGui
pcall(function() coreGui = game:GetService("CoreGui") end)
local hosted = false
if coreGui then
    hosted = pcall(function() gui.Parent = coreGui end)
end
if not hosted then
    gui.Parent = playerGui
end

-- Remove the old banner container only when its structure matches the supplied code.
for _, parent in ipairs({ playerGui, coreGui or playerGui }) do
    local old = parent:FindFirstChild("NotificationSystem")
    if old and old:IsA("ScreenGui") then
        local recognized = #old:GetChildren() == 0
        for _, child in ipairs(old:GetChildren()) do
            if child.Name:match("^Notification_%d+$") and child:FindFirstChild("ProgressContainer") then
                recognized = true
                break
            end
        end
        if recognized then old:Destroy() end
    end
end

local host = make("Frame", {
    Name = "BannerHost",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    ClipsDescendants = false,
}, gui)

local function screenSize()
    local size = host.AbsoluteSize
    if size.X > 0 and size.Y > 0 then return size end
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(390, 740)
end

local function bannerWidth()
    return math.max(1, math.min(Config.Width, screenSize().X - Config.Margin * 2))
end

local function bodyHeight(text, width)
    if text == "" then return 0 end
    local ok, bounds = pcall(function()
        return TextService:GetTextSize(text, Config.BodySize, Enum.Font.Gotham, Vector2.new(width, 10000))
    end)
    return math.clamp(ok and math.ceil(bounds.Y) + 2 or 28, 14, 42)
end

local function measure(record)
    record.width = bannerWidth()
    record.bodyHeight = bodyHeight(record.content, math.max(1, record.width - 24))
    record.height = record.content == "" and 45 or 38 + record.bodyHeight
end

local function attemptBlur(surface)
    if not Config.NativeBlur or blurStatus == "unavailable" then return end
    local blur
    local ok = pcall(function()
        blur = Instance.new("UIBlur")
        blur.Name = "LocalBackdrop"
        blur.Enabled = true
        -- Protect each experimental property separately across client versions.
        pcall(function() blur.Color = Color3.new(1, 1, 1) end)
        pcall(function() blur.Color3 = Color3.new(1, 1, 1) end)
        pcall(function() blur.Strength = Enum.UIBlurStrength.Heavy end)
        pcall(function() blur.Transparency = 0 end)
        blur.Parent = surface
    end)
    if ok then
        blurStatus = "component-created-rendering-unverified"
    else
        if blur then blur:Destroy() end
        blurStatus = "unavailable"
    end
end

local function playSound(record)
    if record.options.Sound == false or Config.Volume <= 0 then return end
    local sound = make("Sound", {
        Name = "SIEXTHER_NotificationSound",
        SoundId = Config.SoundId,
        Volume = Config.Volume,
    }, SoundService)
    record.sound = sound
    Debris:AddItem(sound, 6)
    sound:Play()
end

local function removeFrom(list, record)
    local index = table.find(list, record)
    if index then table.remove(list, index) end
end

local function finish(record)
    if record.finished then return end
    record.finished = true
    cancelThread(record.timer)
    cancelThread(record.enterTimer)
    cancelThread(record.cleanupTimer)
    for _, animation in pairs(record.tweens) do cancelTween(animation) end
    for _, connection in ipairs(record.connections) do connection:Disconnect() end
    if dragging and dragging.record == record then dragging = nil end
    if record.sound then record.sound:Destroy() end
    if record.frame then record.frame:Destroy() end
    removeFrom(active, record)
    removeFrom(pending, record)
    records[record] = nil
end

local function fade(record, alpha, duration)
    for index, target in ipairs(record.fades) do
        local value = target.base + (1 - target.base) * alpha
        tween(record, "fade" .. index, target.object, duration,
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { [target.property] = value })
    end
end

local function registerFade(record, object, property)
    record.fades[#record.fades + 1] = {
        object = object,
        property = property,
        base = object[property],
    }
    object[property] = 1
end

local function label(record, name, text, size, color, font, position, dimensions)
    local result = make("TextLabel", {
        Name = name,
        Text = text,
        TextSize = size,
        TextColor3 = color,
        Font = font,
        RichText = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = position,
        Size = dimensions,
        ZIndex = 3,
    }, record.surface)
    registerFade(record, result, "TextTransparency")
    return result
end

local function createVisual(record)
    local frame = make("Frame", {
        Name = "Notification_" .. record.id,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -record.height - 24),
        Size = UDim2.fromOffset(record.width, record.height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10 + record.id % 100,
    }, host)
    record.frame = frame
    record.scale = make("UIScale", { Scale = 0.9 }, frame)

    -- Soft rounded depth, kept behind the glass rather than on its edges.
    for index, expansion in ipairs({ 6, 4, 2 }) do
        local shadow = make("Frame", {
            Name = "SoftShadow" .. index,
            Position = UDim2.fromOffset(-expansion, 3 - expansion),
            Size = UDim2.new(1, expansion * 2, 1, expansion * 2),
            BackgroundColor3 = Color3.fromRGB(43, 62, 91),
            BackgroundTransparency = 0.965 - index * 0.008,
            BorderSizePixel = 0,
            ZIndex = 1,
        }, frame)
        corner(shadow, Config.Radius + expansion)
        registerFade(record, shadow, "BackgroundTransparency")
    end

    local surface = make("Frame", {
        Name = "LiquidGlass",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Config.Background,
        BackgroundTransparency = Config.BackgroundTransparency,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, frame)
    record.surface = surface
    corner(surface, Config.Radius)
    -- Same panel tint and opacity as the supplied VIPUNIV.lua main window.
    make("UIGradient", {
        Name = "GlassTint",
        Rotation = 100,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(219, 232, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(100, 200, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255)),
        }),
    }, surface)
    registerFade(record, surface, "BackgroundTransparency")
    attemptBlur(surface)

    local edge = make("UIStroke", {
        Name = "GlassRim",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Config.Accent,
        Thickness = 1,
        Transparency = 0.18,
    }, surface)
    make("UIGradient", {
        Name = "GlassEdge",
        Rotation = 125,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 200, 255)),
            ColorSequenceKeypoint.new(0.35, Config.Accent),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 130, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.38, 0.36),
            NumberSequenceKeypoint.new(0.72, 0.78),
            NumberSequenceKeypoint.new(1, 0.12),
        }),
    }, edge)
    registerFade(record, edge, "Transparency")

    local sheen = make("Frame", {
        Name = "LiquidReflection",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(100, 200, 255),
        BackgroundTransparency = 0.95,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, surface)
    corner(sheen, Config.Radius)
    record.shine = make("UIGradient", {
        Rotation = -18,
        Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.34, 1),
            NumberSequenceKeypoint.new(0.49, 0.08),
            NumberSequenceKeypoint.new(0.56, 0.08),
            NumberSequenceKeypoint.new(0.72, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, sheen)
    registerFade(record, sheen, "BackgroundTransparency")

    record.app = label(record, "AppName", record.appName, 8, Config.Secondary,
        Enum.Font.GothamMedium, UDim2.fromOffset(12, 6), UDim2.new(1, -76, 0, 10))
    record.time = label(record, "Time", "sekarang", 8, Config.Secondary,
        Enum.Font.Gotham, UDim2.new(1, -63, 0, 6), UDim2.fromOffset(51, 10))
    record.time.TextXAlignment = Enum.TextXAlignment.Right
    record.titleLabel = label(record, "Title", record.title, 12, Config.Text,
        Enum.Font.GothamBold, UDim2.fromOffset(12, 18), UDim2.new(1, -24, 0, 14))
    record.bodyLabel = label(record, "Content", record.content, Config.BodySize, Config.Text,
        Enum.Font.Gotham, UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, record.bodyHeight))
    record.bodyLabel.TextWrapped = true
    record.bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
    record.bodyLabel.Visible = record.content ~= ""

    local hit = make("TextButton", {
        Name = "TapOrSwipeToDismiss",
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        AutoButtonColor = false,
        ZIndex = 20,
    }, surface)
    corner(hit, Config.Radius)
    connect(hit.InputBegan, function(input)
        local kind = input.UserInputType
        if destroyed or record.closing or dragging then return end
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        cancelTween(record.tweens.position)
        dragging = {
            record = record,
            input = input,
            kind = kind,
            start = Vector2.new(input.Position.X, input.Position.Y),
            origin = frame.Position,
            delta = Vector2.new(0, 0),
        }
    end, record.connections)
end

layoutRecord = function(record)
    measure(record)
    if record.frame then
        record.frame.Size = UDim2.fromOffset(record.width, record.height)
        record.bodyLabel.Size = UDim2.new(1, -24, 0, record.bodyHeight)
    end
end

reflow = function()
    local y = Config.Top
    for _, record in ipairs(active) do
        record.restY = y
        if not dragging or dragging.record ~= record then
            tween(record, "position", record.frame, record.entering and 0.48 or 0.32,
                record.entering and Enum.EasingStyle.Back or Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0, y) })
        end
        y = y + record.height + Config.Gap
    end
end

dismiss = function(record, direction)
    if destroyed or record.finished or record.closing then return end
    record.closing = true
    if dragging and dragging.record == record then dragging = nil end
    cancelThread(record.timer)
    cancelThread(record.enterTimer)
    if not record.frame then
        finish(record)
        pump()
        return
    end
    removeFrom(active, record)
    reflow()
    fade(record, 1, 0.22)
    tween(record, "scale", record.scale, 0.25, Enum.EasingStyle.Quart,
        Enum.EasingDirection.In, { Scale = 0.92 })
    local goal = UDim2.new(0.5, 0, 0, -record.height - 24)
    if direction == "right" then
        goal = UDim2.new(1, record.width, 0, record.frame.Position.Y.Offset)
    end
    tween(record, "position", record.frame, 0.28, Enum.EasingStyle.Quart,
        Enum.EasingDirection.In, { Position = goal })
    record.cleanupTimer = task.delay(0.3, function()
        record.cleanupTimer = nil
        finish(record)
    end)
    pump()
end

local function show(record)
    record.entering = true
    table.insert(active, record)
    createVisual(record)
    fade(record, 0, 0.25)
    tween(record, "scale", record.scale, 0.5, Enum.EasingStyle.Back,
        Enum.EasingDirection.Out, { Scale = 1 })
    tween(record, "shine", record.shine, 1.2, Enum.EasingStyle.Sine,
        Enum.EasingDirection.InOut, { Offset = Vector2.new(1, 0) })
    reflow()
    playSound(record)
    record.enterTimer = task.delay(0.52, function()
        record.enterTimer = nil
        if destroyed or record.closing or record.finished then return end
        record.entering = false
        if record.duration > 0 then
            record.timer = task.delay(record.duration, function()
                record.timer = nil
                dismiss(record)
            end)
        end
    end)
end

pump = function()
    if destroyed then return end
    if pumping then pumpAgain = true; return end
    pumping = true
    repeat
        pumpAgain = false
        while #pending > 0 and #active < Config.MaxVisible do
            local nextRecord = pending[1]
            measure(nextRecord)
            local used = Config.Top
            for _, record in ipairs(active) do used = used + record.height + Config.Gap end
            if #active > 0 and used + nextRecord.height > screenSize().Y - Config.Margin then break end
            table.remove(pending, 1)
            show(nextRecord)
        end
    until not pumpAgain
    pumping = false
end

connect(UserInputService.InputChanged, function(input)
    local gesture = dragging
    if not gesture then return end
    if gesture.kind == Enum.UserInputType.Touch then
        if input ~= gesture.input then return end
    elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end
    local record = gesture.record
    local delta = Vector2.new(input.Position.X, input.Position.Y) - gesture.start
    gesture.delta = delta
    record.frame.Position = UDim2.new(gesture.origin.X.Scale,
        gesture.origin.X.Offset + math.max(0, delta.X), 0,
        gesture.origin.Y.Offset + (delta.Y < 0 and delta.Y or delta.Y * 0.18))
end)

connect(UserInputService.InputEnded, function(input)
    local gesture = dragging
    if not gesture then return end
    if gesture.kind == Enum.UserInputType.Touch then
        if input ~= gesture.input then return end
    elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end
    dragging = nil
    local record, delta = gesture.record, gesture.delta
    if record.finished or record.closing then return end
    if delta.Y < -32 or delta.X > record.width * 0.22 then
        dismiss(record, delta.X > math.abs(delta.Y) and "right" or "up")
    elseif delta.Magnitude < 9 then
        dismiss(record)
        if type(record.options.OnClick) == "function" then
            task.spawn(function()
                local ok, message = pcall(record.options.OnClick)
                if not ok then warn("SIEXTHER notification OnClick: " .. tostring(message)) end
            end)
        end
    else
        reflow()
    end
end)

connect(UserInputService.WindowFocusReleased, function()
    if dragging then dragging = nil; reflow() end
end)

connect(host:GetPropertyChangedSignal("AbsoluteSize"), function()
    if destroyed then return end
    dragging = nil
    for _, record in ipairs(active) do layoutRecord(record) end
    -- On rotation, move excess cards back into the queue without dropping them.
    local used, overflow = Config.Top, {}
    for index, record in ipairs(active) do
        if index > 1 and used + record.height > screenSize().Y - Config.Margin then
            table.insert(overflow, record)
        else
            used = used + record.height + Config.Gap
        end
    end
    for index = #overflow, 1, -1 do
        local record = overflow[index]
        removeFrom(active, record)
        cancelThread(record.timer)
        cancelThread(record.enterTimer)
        record.timer, record.enterTimer = nil, nil
        for _, animation in pairs(record.tweens) do cancelTween(animation) end
        for _, connection in ipairs(record.connections) do connection:Disconnect() end
        if record.sound then record.sound:Destroy(); record.sound = nil end
        record.frame:Destroy()
        record.frame, record.tweens, record.connections, record.fades = nil, {}, {}, {}
        table.insert(pending, 1, record)
    end
    reflow()
    pump()
end)

function Controller.Notify(options)
    if destroyed then return nil, "Notification system has been destroyed." end
    options = type(options) == "table" and options or { Content = tostring(options or "") }
    if #pending >= Config.MaxQueued then return nil, "Notification queue is full." end
    local duration = tonumber(options.Duration)
    if not duration or duration ~= duration then duration = 5 end
    duration = math.clamp(duration, 0, 86400) -- 0 keeps the banner until dismissed.
    sequence = sequence + 1
    local record = {
        id = sequence,
        options = options,
        title = tostring(options.Title or "Notification"),
        content = tostring(options.Content or "No content provided"),
        appName = tostring(options.AppName or Config.AppName),
        duration = duration,
        tweens = {},
        connections = {},
        fades = {},
    }
    local handle = {}
    function handle.Close() dismiss(record) end
    function handle.IsClosed() return record.closing == true or record.finished == true end
    records[record] = true
    table.insert(pending, record)
    pump()
    return handle
end

function Controller.Clear()
    local queued = pending
    pending = {}
    for _, record in ipairs(queued) do record.closing = true; finish(record) end
    local shown = {}
    for _, record in ipairs(active) do table.insert(shown, record) end
    for _, record in ipairs(shown) do dismiss(record) end
end

function Controller.Status()
    return {
        Active = #active,
        Queued = #pending,
        NativeBlur = blurStatus,
        RenderingVerified = false,
        CameraEffects = false,
    }
end

function Controller.Destroy()
    if destroyed then return end
    destroyed = true
    dragging = nil
    for _, connection in ipairs(connections) do connection:Disconnect() end
    -- Include queued banners and banners already in their closing animation.
    local remaining = {}
    for record in pairs(records) do table.insert(remaining, record) end
    for _, record in ipairs(remaining) do finish(record) end
    gui:Destroy()
    if environment.Notify == Controller.Notify then environment.Notify = nil end
    if environment.__SIEXTHER_IOS_NOTIFICATIONS == Controller then
        environment.__SIEXTHER_IOS_NOTIFICATIONS = nil
    end
end

environment.__SIEXTHER_IOS_NOTIFICATIONS = Controller
environment.Notify = Controller.Notify

return Controller
