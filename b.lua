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

--### SIEXTHER ### HANN NEW
local main = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local FrameCorner = Instance.new("UICorner")
local FrameStroke = Instance.new("UIStroke")
local TextLabel = Instance.new("TextLabel")
local TextLabelCorner = Instance.new("UICorner")
local speedDisplay = Instance.new("TextLabel")
local speedDisplayCorner = Instance.new("UICorner")
local minus = Instance.new("TextButton")
local minusCorner = Instance.new("UICorner")
local plus = Instance.new("TextButton")
local plusCorner = Instance.new("UICorner")
local onof = Instance.new("TextButton")
local onofCorner = Instance.new("UICorner")
local closebutton = Instance.new("TextButton")
local closebuttonCorner = Instance.new("UICorner")
local mini = Instance.new("TextButton")
local miniCorner = Instance.new("UICorner")
local mini2 = Instance.new("TextButton")
local mini2Corner = Instance.new("UICorner")

main.Name = "main"
main.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
main.ResetOnSpawn = false

Frame.Parent = main
Frame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Frame.BackgroundTransparency = 0.1
Frame.BorderSizePixel = 0
Frame.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
Frame.Size = UDim2.new(0, 200, 0, 90)

FrameCorner.CornerRadius = UDim.new(0, 12)
FrameCorner.Parent = Frame

FrameStroke.Parent = Frame
FrameStroke.Color = Color3.fromRGB(70, 130, 255)
FrameStroke.Thickness = 2
FrameStroke.Transparency = 0
FrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

TextLabel.Parent = Frame
TextLabel.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TextLabel.BackgroundTransparency = 1
TextLabel.BorderSizePixel = 0
TextLabel.Position = UDim2.new(0.05, 0, 0.08, 0)
TextLabel.Size = UDim2.new(0, 80, 0, 25)
TextLabel.Font = Enum.Font.GothamBold
TextLabel.Text = "SIEXTHER"
TextLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
TextLabel.TextSize = 18.000
TextLabel.TextXAlignment = Enum.TextXAlignment.Left

speedDisplay.Name = "speedDisplay"
speedDisplay.Parent = Frame
speedDisplay.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
speedDisplay.BackgroundTransparency = 0
speedDisplay.BorderSizePixel = 0
speedDisplay.Position = UDim2.new(0.05, 0, 0.45, 0)
speedDisplay.Size = UDim2.new(0, 50, 0, 35)
speedDisplay.Font = Enum.Font.GothamBold
speedDisplay.Text = "1"
speedDisplay.TextColor3 = Color3.fromRGB(255, 255, 255)
speedDisplay.TextSize = 20.000

speedDisplayCorner.CornerRadius = UDim.new(0, 8)
speedDisplayCorner.Parent = speedDisplay

minus.Name = "minus"
minus.Parent = Frame
minus.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
minus.BackgroundTransparency = 0
minus.BorderSizePixel = 0
minus.Position = UDim2.new(0.35, 0, 0.45, 0)
minus.Size = UDim2.new(0, 35, 0, 35)
minus.Font = Enum.Font.GothamBold
minus.Text = "-"
minus.TextColor3 = Color3.fromRGB(255, 255, 255)
minus.TextSize = 24.000

minusCorner.CornerRadius = UDim.new(0, 999)
minusCorner.Parent = minus

plus.Name = "plus"
plus.Parent = Frame
plus.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
plus.BackgroundTransparency = 0
plus.BorderSizePixel = 0
plus.Position = UDim2.new(0.565, 0, 0.45, 0)
plus.Size = UDim2.new(0, 35, 0, 35)
plus.Font = Enum.Font.GothamBold
plus.Text = "+"
plus.TextColor3 = Color3.fromRGB(255, 255, 255)
plus.TextSize = 24.000

plusCorner.CornerRadius = UDim.new(0, 999)
plusCorner.Parent = plus

onof.Name = "onof"
onof.Parent = Frame
onof.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
onof.BackgroundTransparency = 0
onof.BorderSizePixel = 0
onof.Position = UDim2.new(0.525, 0, 0.08, 0)
onof.Size = UDim2.new(0, 85, 0, 25)
onof.Font = Enum.Font.GothamBold
onof.Text = "FLY"
onof.TextColor3 = Color3.fromRGB(255, 255, 255)
onof.TextSize = 14.000

onofCorner.CornerRadius = UDim.new(0, 8)
onofCorner.Parent = onof

closebutton.Name = "Close"
closebutton.Parent = Frame
closebutton.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
closebutton.BackgroundTransparency = 0
closebutton.BorderSizePixel = 0
closebutton.Font = Enum.Font.GothamBold
closebutton.Size = UDim2.new(0, 30, 0, 30)
closebutton.Text = "X"
closebutton.TextColor3 = Color3.fromRGB(255, 85, 85)
closebutton.TextSize = 18
closebutton.Position = UDim2.new(0, 170, 0, -35)

closebuttonCorner.CornerRadius = UDim.new(0, 8)
closebuttonCorner.Parent = closebutton

mini.Name = "minimize"
mini.Parent = Frame
mini.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
mini.BackgroundTransparency = 0
mini.BorderSizePixel = 0
mini.Font = Enum.Font.GothamBold
mini.Size = UDim2.new(0, 30, 0, 30)
mini.Text = "-"
mini.TextColor3 = Color3.fromRGB(70, 130, 255)
mini.TextSize = 26
mini.Position = UDim2.new(0, 135, 0, -35)

miniCorner.CornerRadius = UDim.new(0, 8)
miniCorner.Parent = mini

mini2.Name = "minimize2"
mini2.Parent = main
mini2.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
mini2.BorderSizePixel = 0
mini2.Font = Enum.Font.GothamBold
mini2.Size = UDim2.new(0, 41, 0, 41)
mini2.Text = "FLY"
mini2.TextColor3 = Color3.fromRGB(255, 255, 255)
mini2.TextSize = 20
mini2.Position = UDim2.new(1, -65, 0, 15)
mini2.Visible = false
mini2.Active = true
mini2.Draggable = true
mini2.ZIndex = 5

mini2Corner.CornerRadius = UDim.new(0, 12)
mini2Corner.Parent = mini2

speeds = 1

local speaker = game:GetService("Players").LocalPlayer
local chr = game.Players.LocalPlayer.Character
local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")

nowe = false

-- Emote system variables (DARI SCRIPT KEDUA)
local CurrentTrack = nil
-- Random Emote IDs - 5 Different Fly Modes
local EMOTE_IDS = {
	"127260900197753",
	"102256275785620",
	"124591303389670",
	"101697162917215"
}
local function getRandomEmoteID()
	return EMOTE_IDS[math.random(1, #EMOTE_IDS)]
end

-- Function to load and play emote (DARI SCRIPT KEDUA)
local function LoadTrack(id)
    if CurrentTrack then 
        CurrentTrack:Stop(0) 
    end

    local animId
    local ok, result = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(id))
    end)

    if ok and result and #result > 0 then
        local anim = result[1]
        if anim:IsA("Animation") then
            animId = anim.AnimationId
        else
            animId = "rbxassetid://" .. tostring(id)
        end
    else
        animId = "rbxassetid://" .. tostring(id)
    end

    local newAnim = Instance.new("Animation")
    newAnim.AnimationId = animId
    local newTrack = hum:LoadAnimation(newAnim)
    newTrack.Priority = Enum.AnimationPriority.Action4

    newTrack:Play(0.1, 1, 1)
    
    CurrentTrack = newTrack

    return newTrack
end

-- Function to stop emote (DARI SCRIPT KEDUA)
local function StopTrack()
    if CurrentTrack then
        CurrentTrack:Stop(0.1)
        CurrentTrack = nil
    end
end

Frame.Active = true
Frame.Draggable = true

onof.MouseButton1Down:connect(function()

	if nowe == true then
		nowe = false
		
		-- Stop emote when fly is disabled
		StopTrack()

		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,true)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,true)
		speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
	else 
		nowe = true
		
		-- Play random emote when fly is enabled
		local randomEmoteID = getRandomEmoteID()
		LoadTrack(randomEmoteID)

		for i = 1, speeds do
			spawn(function()
				local hb = game:GetService("RunService").Heartbeat	
				tpwalking = true
				local chr = game.Players.LocalPlayer.Character
				local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
				while tpwalking and hb:Wait() and chr and hum and hum.Parent do
					if hum.MoveDirection.Magnitude > 0 then
						chr:TranslateBy(hum.MoveDirection)
					end
				end
			end)
		end
		game.Players.LocalPlayer.Character.Animate.Disabled = true
		local Char = game.Players.LocalPlayer.Character
		local Hum = Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController")

		for i,v in next, Hum:GetPlayingAnimationTracks() do
			v:AdjustSpeed(0)
		end
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,false)
		speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,false)
		speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
	end

	if game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid").RigType == Enum.HumanoidRigType.R6 then
		local plr = game.Players.LocalPlayer
		local torso = plr.Character.Torso
		local flying = true
		local deb = true
		local ctrl = {f = 0, b = 0, l = 0, r = 0}
		local lastctrl = {f = 0, b = 0, l = 0, r = 0}
		local maxspeed = 50
		local speed = 0

		local bg = Instance.new("BodyGyro", torso)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.cframe = torso.CFrame
		local bv = Instance.new("BodyVelocity", torso)
		bv.velocity = Vector3.new(0,0.1,0)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
		if nowe == true then
			plr.Character.Humanoid.PlatformStand = true
		end
		while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
			game:GetService("RunService").RenderStepped:Wait()

			if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
				speed = speed+.5+(speed/maxspeed)
				if speed > maxspeed then
					speed = maxspeed
				end
			elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
				speed = speed-1
				if speed < 0 then
					speed = 0
				end
			end
			if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
				lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
			elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
			else
				bv.velocity = Vector3.new(0,0,0)
			end
			bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
		end
		ctrl = {f = 0, b = 0, l = 0, r = 0}
		lastctrl = {f = 0, b = 0, l = 0, r = 0}
		speed = 0
		bg:Destroy()
		bv:Destroy()
		plr.Character.Humanoid.PlatformStand = false
		game.Players.LocalPlayer.Character.Animate.Disabled = false
		tpwalking = false

	else
		local plr = game.Players.LocalPlayer
		local UpperTorso = plr.Character.UpperTorso
		local flying = true
		local deb = true
		local ctrl = {f = 0, b = 0, l = 0, r = 0}
		local lastctrl = {f = 0, b = 0, l = 0, r = 0}
		local maxspeed = 50
		local speed = 0

		local bg = Instance.new("BodyGyro", UpperTorso)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.cframe = UpperTorso.CFrame
		local bv = Instance.new("BodyVelocity", UpperTorso)
		bv.velocity = Vector3.new(0,0.1,0)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
		if nowe == true then
			plr.Character.Humanoid.PlatformStand = true
		end
		while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
			wait()

			if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
				speed = speed+.5+(speed/maxspeed)
				if speed > maxspeed then
					speed = maxspeed
				end
			elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
				speed = speed-1
				if speed < 0 then
					speed = 0
				end
			end
			if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
				lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
			elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
				bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
			else
				bv.velocity = Vector3.new(0,0,0)
			end
			bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
		end
		ctrl = {f = 0, b = 0, l = 0, r = 0}
		lastctrl = {f = 0, b = 0, l = 0, r = 0}
		speed = 0
		bg:Destroy()
		bv:Destroy()
		plr.Character.Humanoid.PlatformStand = false
		game.Players.LocalPlayer.Character.Animate.Disabled = false
		tpwalking = false
	end
end)

game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function(char)
	wait(0.7)
	game.Players.LocalPlayer.Character.Humanoid.PlatformStand = false
	game.Players.LocalPlayer.Character.Animate.Disabled = false
	StopTrack()
end)

plus.MouseButton1Down:connect(function()
	speeds = speeds + 1
	speedDisplay.Text = speeds
	if nowe == true then

		tpwalking = false
		for i = 1, speeds do
			spawn(function()
				local hb = game:GetService("RunService").Heartbeat	
				tpwalking = true
				local chr = game.Players.LocalPlayer.Character
				local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
				while tpwalking and hb:Wait() and chr and hum and hum.Parent do
					if hum.MoveDirection.Magnitude > 0 then
						chr:TranslateBy(hum.MoveDirection)
					end
				end
			end)
		end
	end
end)

minus.MouseButton1Down:connect(function()
	if speeds == 1 then
		speedDisplay.Text = 'min 1'
		wait(1)
		speedDisplay.Text = speeds
	else
		speeds = speeds - 1
		speedDisplay.Text = speeds
		if nowe == true then
			tpwalking = false
			for i = 1, speeds do
				spawn(function()
					local hb = game:GetService("RunService").Heartbeat	
					tpwalking = true
					local chr = game.Players.LocalPlayer.Character
					local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
					while tpwalking and hb:Wait() and chr and hum and hum.Parent do
						if hum.MoveDirection.Magnitude > 0 then
							chr:TranslateBy(hum.MoveDirection)
						end
					end
				end)
			end
		end
	end
end)

closebutton.MouseButton1Click:Connect(function()
	StopTrack()
	main:Destroy()
end)

mini.MouseButton1Click:Connect(function()
	TextLabel.Visible = false
	onof.Visible = false
	speedDisplay.Visible = false
	minus.Visible = false
	plus.Visible = false
	mini.Visible = false
	closebutton.Visible = false
	mini2.Visible = true
	Frame.Visible = false
end)

mini2.MouseButton1Click:Connect(function()
	TextLabel.Visible = true
	onof.Visible = true
	speedDisplay.Visible = true
	minus.Visible = true
	plus.Visible = true
	mini.Visible = true
	closebutton.Visible = true
	mini2.Visible = false
	Frame.Visible = true
end)