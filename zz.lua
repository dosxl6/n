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
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local Working_Scripts = 0
local UnWorking_Scripts = 0


local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SxthrUNC"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 220, 0, 280)
Main.Position = UDim2.new(0.5, -110, 0.5, -140)
Main.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- Title bar
local Title = Instance.new("Frame")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 28)
Title.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Title.BorderSizePixel = 0
Title.Active = true
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 10)
TitleFix.Position = UDim2.new(0, 0, 1, -10)
TitleFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = Title

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Size = UDim2.new(1, -34, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.Text = "Siexther UNC Checker"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Title

-- Close (X) button
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 22, 0, 22)
CloseButton.Position = UDim2.new(1, -26, 0, 3)
CloseButton.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 90, 90)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 13
CloseButton.AutoButtonColor = true
CloseButton.Parent = Title

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseButton

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Status label (works/failed count)
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.BackgroundTransparency = 1
StatusLabel.Size = UDim2.new(1, -16, 0, 16)
StatusLabel.Position = UDim2.new(0, 8, 0, 32)
StatusLabel.Text = "Menjalankan tes..."
StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = Main

-- Scrolling list of results
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ResultList"
ScrollFrame.Size = UDim2.new(1, -16, 1, -56)
ScrollFrame.Position = UDim2.new(0, 8, 0, 50)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.Parent = Main

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 6)
ScrollCorner.Parent = ScrollFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 1)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ScrollFrame

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 4)
ListPadding.PaddingLeft = UDim.new(0, 4)
ListPadding.PaddingRight = UDim.new(0, 4)
ListPadding.Parent = ScrollFrame

-- ===== DRAGGING (seluruh Main, drag via Title) =====
local dragging = false
local dragStart = nil
local startPos = nil

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ===== TEST FUNCTION (dengan GUI) =====
local order = 0
local function test(name, func)
    order = order + 1
    local row = Instance.new("Frame")
    row.Name = name
    row.Size = UDim2.new(1, 0, 0, 18)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order
    row.Parent = ScrollFrame

    local icon = Instance.new("TextLabel")
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 18, 1, 0)
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 12
    icon.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.new(0, 20, 0, 0)
    label.Text = name
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    if func ~= nil then
        icon.Text = "✅"
        icon.TextColor3 = Color3.fromRGB(80, 220, 130)
        Working_Scripts = Working_Scripts + 1
    else
        icon.Text = "📛"
        icon.TextColor3 = Color3.fromRGB(255, 80, 90)
        UnWorking_Scripts = UnWorking_Scripts + 1
    end
end

game.StarterGui:SetCore("DevConsoleVisible", true)

task.spawn(function()
    -- synapse
    test("syn", syn)

    -- default luau
    test("game", game)
    test("game.CoreGui", game.CoreGui)
    test("workspace", workspace)
    test("task", task)
    test("table", table)
    test("string", string)

    -- teleport
    test("Teleport", Teleport)
    test("TeleportAsync", TeleportAsync)
    test("TeleportToPlaceInstance", TeleportToPlaceInstance)

    -- property
    test("sethiddenproperty", sethiddenproperty)
    test("gethiddenproperty", gethiddenproperty)
    test("set_hidden_property", set_hidden_property)
    test("get_hidden_property", get_hiddenp_roperty)
    test("setrenderproperty", setrenderproperty)
    test("getrenderproperty", getrenderproperty)
    test("setsimulationradius", setsimulationradius)
    test("set_simulation_radius", set_simulation_radius)
    test("set_render_property", set_render_property)
    test("get_render_property", get_render_property)

    -- clipboard
    test("setclipboard", setclipboard)
    test("setrbxclipboard", setrbxclipboard)
    test("getclipboard", getclipboard)
    test("toclipboard", toclipboard)
    test("writeclipboard", writeclipboard)
    test("messagebox", messagebox)

    -- files
    test("makefolder", makefolder)
    test("writefile", writefile)
    test("appendfile", appendfile)
    test("loadfile", loadfile)
    test("isfolder", isfolder)
    test("isfile", isfile)
    test("readfile", readfile)
    test("listfiles", listfiles)
    test("dofile", dofile)
    test("delfile", delfile)
    test("delfolder", delfolder)
    test("readprotectedfile", readprotectedfile)
    test("writeprotectedfile", writeprotectedfile)

    -- env
    test("getgenv", getgenv)
    test("getfenv", getfenv)
    test("getsenv", getsenv)
    test("getreg", getreg)
    test("getgc", getgc)
    test("getrenv", getrenv)
    test("setfenv", setfenv)

    -- instances
    test("getinstances", getinstances)
    test("getnilinstances", getnilinstances)
    test("gethiddeninstances", gethiddeninstances)
    test("sethiddeninstances", sethiddeninstances)
    test("compareinstances", compareinstances)

    -- instance
    test("Instance", Instance)
    test("dumpinstance", dumpinstance)
    test("dump_instance", dump_instance)
    test("spoofinstance", spoofinstance)
    test("unspoofinstance", unspoofinstance)
    test("spoof_instance", spoof_instance)
    test("unspoof_instance", unspoof_instance)
    test("hookinstance", hookinstance)
    test("unhookinstance", unhookinstance)
    test("hook_instance", hook_instance)
    test("unhook_instance", unhook_instance)
    test("saveinstance", saveinstance)
    test("save_instance", save_instance)
    test("protectinstance", protectinstance)
    test("unprotectinstance", unprotectinstance)
    test("protect_instance", protect_instance)
    test("unprotect_instance", protect_instance)

    -- console
    test("rconsolesettitle", rconsolesettitle)
    test("rconsoleprint", rconsoleprint)
    test("rconsoleerr", rconsoleerr)
    test("rconsolewarn", rconsolewarn)
    test("rconsolecreate", rconsolecreate)
    test("rconsoledestroy", rconsoledestroy)
    test("rconsoleclear", rconsoleclear)
    test("rconsoleinput", rconsoleinput)
    test("consolesettitle", consolesettitle)
    test("consoleprint", consoleprint)
    test("consoleerr", consoleerr)
    test("consolewarn", consolewarn)
    test("consolecreate", consolecreate)
    test("consoledestroy", consoledestroy)
    test("consoleclear", consoleclear)
    test("consoleinput", consoleinput)

    -- execute
    test("require", require)
    test("loadstring", loadstring)
    test("LoadString", LoadString)

    -- globals
    test("getglobals", getglobals)
    test("setglobals", setglobals)

    -- queue
    test("queueonteleport", queueonteleport)
    test("queue_on_teleport", queue_on_teleport)

    -- networkowner
    test("isnetworkowner", isnetworkowner)
    test("setnetworkowner", setnetworkowner)
    test("getnetworkowner", getnetworkowner)

    -- machine
    test("gethwid", gethwid)
    test("getmachineid", getmachineid)
    test("getfingerprint", getfingerprint)

    -- executor
    test("getexecutorname", getexecutorname)
    test("identifyexecutor", identifyexecutor)

    -- identify
    test("getidentify", getidentify)
    test("setidentify", setidentify)

    -- dump
    test("dumpstring", dumpstring)
    test("decompile", decompile)

    -- active
    test("isgameactive", isgameactive)
    test("isrbxactive", isrbxactive)

    -- threads
    test("getthreadcontext", getthreadcontext)
    test("getthreadidentity", getthreadidentity)
    test("setthreadidentity", setthreadidentity)

    -- asset
    test("getsynasset", getsynasset)
    test("getcustomasset", getcustomasset)
    test("getspecialinfo", getspecialinfo)

    -- modules
    test("getmodules", getmodules)
    test("getmoduleinfo", getmoduleinfo)
    test("getloadedmodules", getloadedmodules)
    test("getthreads", getthreads)

    -- fflag
    test("setfflag", setfflag)
    test("getfflag", getfflag)

    -- fps
    test("setfpscap", setfpscap)
    test("setfps", setfps)
    test("getfps", getfps)

    -- compress
    test("lz4compress", lz4compress)
    test("lz4decompress", lz4decompress)

    -- closure
    test("islclosure", islclosure)
    test("isourclosure", isourclosure)
    test("iscclosure", iscclosure)
    test("newcclosure", newcclosure)
    test("iskrnlclosure", iskrnlclosure)
    test("issynclosure", issynclosure)
    test("is_l_closure", is_l_closure)
    test("isexecclosure", isexecclosure)
    test("isexecutorclosure", isexecutorclosure)
    test("getscriptclosure", getscriptclosure)
    test("checkclosure", checkclosure)
    test("replacesclosure", replacesclosure)

    -- function
    test("hookfunc", hookfunc)
    test("hookfunction", hookfunction)
    test("ishooked", ishooked)
    test("isfunctionhooked", isfunctionhooked)
    test("clonefunction", clonefunction)
    test("clonefunc", clonefunc)
    test("restorefunction", restorefunction)
    test("is_exploit_function", is_exploit_function)
    test("is_synapse_function", is_synapse_function)
    test("getfunctionhash", getfunctionhash)

    -- script
    test("getscripts", getscripts)
    test("get_scripts", get_scripts)
    test("setscriptable", setscriptable)
    test("isscriptable", isscriptable)
    test("getcallingscript", getcallingscript)
    test("getrunningscripts", getrunningscripts)
    test("getscripthash", getscripthash)
    test("setscriptbytecode", setscriptbytecode)
    test("getscriptbytecode", getscriptbytecode)
    test("restorescriptbytecode", restorescriptbytecode)

    -- gui
    test("getprotectedguis", getprotectedguis)
    test("protectgui", protectgui)
    test("unprotectgui", unprotectgui)
    test("protect_gui", protect_gui)
    test("unprotect_gui", unprotect_gui)
    test("sethui", sethui)
    test("gethui", gethui)

    -- fire
    test("fireserver", fireserver)
    test("fireclient", fireclient)
    test("firesignal", firesignal)
    test("fireclickdetector", fireclickdetector)
    test("fireproximityprompt", fireproximityprompt)
    test("firetouchinterest", firetouchinterest)
    test("replicatesignal", replicatesignal)
    test("cansignalreplicate", cansignalreplicate)
    test("getsignalarguments", getsignalarguments)

    -- metatable
    test("getmetatable", getmetatable)
    test("setmetatable", setmetatable)
    test("checkmetatable", checkmetatable)
    test("spoofmetatable", spoofmetatable)
    test("getrawmetatable", getrawmetatable)
    test("setrawmetatable", setrawmetatable)
    test("readonly", readonly)
    test("setreadonly", setreadonly)
    test("isreadonly", isreadonly)
    test("hookmetamethod", hookmetamethod)
    test("unhookmetamethod", unhookmetamethod)

    -- Drawing
    test("Drawing", Drawing)
    test("Drawing.new", Drawing.Fonts)
    test("Drawing.Fonts", Drawing.Fonts)
    test("cleardrawcache", cleardrawcache)
    test("isrenderobj", isrenderobj)

    -- debug
    test("debug", debug)
    test("setupvalue", setupvalue)
    test("getupvalues", getupvalues)
    test("setproto", setproto)
    test("traceback", traceback)
    test("setstack", setstack)
    test("getstack", getstack)
    test("debug.getinfo", debug.getinfo)
    test("debug.setupvalue", debug.setupvalue)
    test("debug.getupvalues", debug.getupvalues)
    test("debug.setproto", debug.setproto)
    test("debug.setstack", debug.setstack)
    test("debug.getstack", debug.getstack)
    test("debug.traceback", debug.traceback)
    test("debug.getmetatable", debug.getmetatable)
    test("debug.setmetatable", debug.setmetatable)
    test("debug.getregistry", debug.getregistry)
    test("debug.getconstants", debug.getconstants)
    test("debug.setconstant", debug.setconstant)

    -- connections
    test("getconnections", getconnections)
    test("disableconnection", disableconnection)
    test("enableconnection", enableconnection)
    test("isconnectionenabled", isconnectionenabled)
    test("disconnect_all_connections", disconnect_all_connections)

    -- mouse
    test("mouse1press", mouse1press)
    test("mouse2press", mouse2press)
    test("mouse1click", mouse1press)
    test("mouse2click", mouse2press)
    test("mouse1release", mouse1release)
    test("mouse2release", mouse2release)
    test("mousescroll", mousescroll)
    test("keypress", keypress)
    test("keyrelease", keyrelease)
    test("mousemove", mousemove)
    test("mousemoveabs", mousemoveabs)
    test("mousemoverel", mousemoverel)

    -- cache
    test("cache", cache)
    test("cache.iscached", cache.iscached)
    test("cache.invalidate", cache.invalidate)
    test("cache.replace", cache.replace)

    -- crypt
    test("crypt", crypt)
    test("crypt.base64decode", crypt.base64decode)
    test("crypt.base64encode", crypt.base64encode)
    test("crypt.decrypt", crypt.decrypt)
    test("crypt.encrypt", crypt.encrypt)

    -- calls
    test("getcaller", getcaller)
    test("checkcaller", checkcaller)
    test("getnamecallmethod", getnamecallmethod)
    test("setnamecallmethod", setnamecallmethod)
    test("getcallbackvalue", getcallbackvalue)
    test("setcallbackvalue", setcallbackvalue)

    -- http
    test("request", request)
    test("http_request", http_request)
    test("HttpGet", HttpGet)
    test("HttpSpy", HttpSpy)
    test("httpget", httpget)
    test("httppost", httppost)
    test("WebSocket", WebSocket)
    test("WebSocket.Connect", WebSocket.Connect)

    StatusLabel.Text = string.format("✅ %d  |  📛 %d  (%.0f%%)", Working_Scripts, UnWorking_Scripts, (Working_Scripts/130)*100)
end)