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

local BLACK = Color3.fromRGB(25, 25, 35)
local DARK_GRAY = Color3.fromRGB(52, 74, 108)
local WHITE = Color3.fromRGB(255, 255, 255)
local SKY_BLUE = Color3.fromRGB(70, 130, 255)
local BLUE_STROKE = Color3.fromRGB(70, 130, 255)
local MENU_ALPHA = 0.95

-- OPTIMIZED: Menggunakan thumbnail format untuk loading lebih cepat
local ICON_IMAGE = "rbxthumb://type=Asset&id=11560341824&w=150&h=150"

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

-- Load notification system
loadstring(game:HttpGet("https://raw.githubusercontent.com/dosxl6/n/refs/heads/main/han.lua"))()

-- Get creator thumbnail
local creatorUserId = nil
local creatorThumbnail = ""
local success, result = pcall(function()
    return Players:GetUserIdFromNameAsync("akuramaa_xd")
end)
if success then
    creatorUserId = result
    success, result = pcall(function()
        return Players:GetUserThumbnailAsync(creatorUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if success then
        creatorThumbnail = result
    end
end

-- Notification function using new system
local function sendNotif(titleT, textT)
    pcall(function()
        game.StarterGui:SetCore("SendNotification", {
            Title = titleT,
            Text = textT,
            Duration = 3
        })
    end)
end

-- State
local selectedProductId = nil
local selectedProductName = ""
local spamBuyActive = false
local spamBuyConnection = nil

-- Bypass function
local function Finished(id)
	pcall(function()
		MarketplaceService:SignalPromptProductPurchaseFinished(player.UserId, id, true)
	end)
end

-- Function spam buy
local function startSpamBuy()
    if not selectedProductId then        
        getgenv().Notify({Title = 'TERJADI KESALAHAN', Content = "Pilih item terlebih dahulu!", Duration = 3})
        return
    end
    
    spamBuyActive = true
    while spamBuyActive and selectedProductId do
        Finished(selectedProductId)
        task.wait(0.1)
    end
end

-- Hover effect function
local function hover(btn, col)
	local orig = btn.BackgroundColor3
	btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.16), {BackgroundColor3 = col}):Play() end)
	btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.16), {BackgroundColor3 = orig}):Play() end)
end

-- GUI interface
local function createSIEXTHERHan()
    local PlayerGui = player:WaitForChild("PlayerGui")
    if PlayerGui:FindFirstChild("SIEXTHERHan") then PlayerGui["SIEXTHERHan"]:Destroy() end

    local main = Instance.new("ScreenGui")
    main.Name = "SIEXTHERHan"
    main.ResetOnSpawn = false
    main.Parent = PlayerGui

    -- Main frame
    local Frame = Instance.new("Frame")
    Frame.Name = "Frame"
    Frame.Size = UDim2.new(0, 240, 0, 290)
    Frame.Position = UDim2.new(0.5, -120, 0.5, -145)
    Frame.BackgroundColor3 = BLACK
    
    Frame.BorderSizePixel = 0
    Frame.Active = false
    Frame.ClipsDescendants = true
    Frame.Parent = main
    
    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 10)
    frameCorner.Parent = Frame
    
    -- Blue stroke
    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = BLUE_STROKE
    frameStroke.Thickness = 2
    frameStroke.Parent = Frame

    -- Floating button (hidden initially) - CHANGED TO FRAME
    local floatingBtn = Instance.new("Frame")
    floatingBtn.Name = "FloatingButton"
    floatingBtn.Size = UDim2.new(0, 41, 0, 41)
    floatingBtn.Position = UDim2.new(1, -65, 0, 15)
    floatingBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
    floatingBtn.Visible = false
    floatingBtn.Parent = main
    
    local floatCorner = Instance.new("UICorner")
    floatCorner.CornerRadius = UDim.new(0, 12)
    floatCorner.Parent = floatingBtn

    -- ADD IMAGEBUTTON INSIDE FLOATING BUTTON (OPTIMIZED)
    local floatImage = Instance.new("ImageButton")
    floatImage.Name = "FloatIcon"
    floatImage.Size = UDim2.new(1, -6, 1, -6)
    floatImage.Position = UDim2.new(0, 3, 0, 3)
    floatImage.BackgroundTransparency = 1
    floatImage.Image = ICON_IMAGE  -- OPTIMIZED
    floatImage.ScaleType = Enum.ScaleType.Fit
    floatImage.Parent = floatingBtn
    
    local floatIconCorner = Instance.new("UICorner")
    floatIconCorner.CornerRadius = UDim.new(0, 10)
    floatIconCorner.Parent = floatImage

    -- Title bar for dragging
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 35)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundTransparency = 1
    titleBar.Parent = Frame
    titleBar.Active = true

    -- Title
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -70, 0, 35)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.Text = "SIEXTHER FAKE DONATE"
    title.TextColor3 = WHITE
    title.BackgroundTransparency = 1
    title.BorderSizePixel = 0
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = titleBar

    -- Minimize button
    local miniBtn = Instance.new("TextButton")
    miniBtn.Name = "MinimizeButton"
    miniBtn.Size = UDim2.new(0, 28, 0, 28)
    miniBtn.Position = UDim2.new(1, -62, 0, 3.5)
    miniBtn.Text = "–"
    miniBtn.Font = Enum.Font.GothamBold
    miniBtn.TextSize = 18
    miniBtn.TextColor3 = WHITE
    miniBtn.BackgroundColor3 = DARK_GRAY
    miniBtn.Parent = titleBar
    
    local miniCorner = Instance.new("UICorner")
    miniCorner.CornerRadius = UDim.new(0, 6)
    miniCorner.Parent = miniBtn
    hover(miniBtn, Color3.fromRGB(50, 50, 60))

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -32, 0, 3.5)
    closeBtn.Text = "X"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
    closeBtn.BackgroundColor3 = DARK_GRAY
    closeBtn.Parent = titleBar
    closeBtn.ZIndex = 2
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn
    hover(closeBtn, Color3.fromRGB(255, 100, 100))

    local draggingTitleBar = false
    local dragStart, startPos

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingTitleBar = true
            dragStart = input.Position
            startPos = Frame.Position
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingTitleBar = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingTitleBar and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Dragging for floating button - UPDATED TO USE IMAGEBUTTON
    local draggingFloat = false
    local floatDragStart, floatStartPos

    floatImage.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingFloat = true
            floatDragStart = input.Position
            floatStartPos = floatingBtn.Position
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingFloat = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingFloat and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - floatDragStart
            floatingBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + delta.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + delta.Y)
        end
    end)

    local minimized = false
    miniBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Frame.Visible = false
            floatingBtn.Visible = true
        else
            Frame.Visible = true
            floatingBtn.Visible = false
        end
    end)

    -- Floating button click to restore - UPDATED TO USE IMAGEBUTTON
    floatImage.MouseButton1Click:Connect(function()
        Frame.Visible = true
        floatingBtn.Visible = false
        minimized = false
    end)

    -- Close logic
    closeBtn.MouseButton1Click:Connect(function()
        main:Destroy()
    end)

    -- Scroll list
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -83)
    scroll.Position = UDim2.new(0, 10, 0, 45)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = BLUE_STROKE
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
    scroll.ClipsDescendants = true
    scroll.Parent = Frame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = scroll

    -- Button container di bawah (HORIZONTAL layout)
    local btnContainer = Instance.new("Frame")
    btnContainer.Size = UDim2.new(1, -20, 0, 28)
    btnContainer.Position = UDim2.new(0, 10, 1, -38)
    btnContainer.BackgroundTransparency = 1
    btnContainer.Parent = Frame

    -- Purchase button (sky blue) - LEFT side
    local buy = Instance.new("TextButton")
    buy.Name = "BuyButton"
    buy.Text = "BUY"
    buy.Font = Enum.Font.GothamBold
    buy.TextSize = 12
    buy.TextColor3 = WHITE
    buy.BackgroundColor3 = SKY_BLUE
    buy.Size = UDim2.new(0.48, 0, 1, 0)
    buy.Position = UDim2.new(0, 0, 0, 0)
    buy.Active = false
    buy.Parent = btnContainer
    Instance.new("UICorner", buy).CornerRadius = UDim.new(0, 8)
    hover(buy, Color3.fromRGB(90, 150, 255))

    -- SPAM BUY button (sky blue) - RIGHT side
    local spamBuy = Instance.new("TextButton")
    spamBuy.Name = "SpamBuyButton"
    spamBuy.Text = "SPAM BUY"
    spamBuy.Font = Enum.Font.GothamBold
    spamBuy.TextSize = 12
    spamBuy.TextColor3 = WHITE
    spamBuy.BackgroundColor3 = SKY_BLUE
    spamBuy.Size = UDim2.new(0.48, 0, 1, 0)
    spamBuy.Position = UDim2.new(0.52, 0, 0, 0)
    spamBuy.Active = false
    spamBuy.Parent = btnContainer
    Instance.new("UICorner", spamBuy).CornerRadius = UDim.new(0, 8)
    hover(spamBuy, Color3.fromRGB(90, 150, 255))

    -- Card template
    local temp = Instance.new("Frame")
    temp.Size = UDim2.new(1, 0, 0, 48)
    temp.BackgroundColor3 = DARK_GRAY
    temp.BackgroundTransparency = 0.18
    temp.Visible = false
    temp.Parent = scroll
    Instance.new("UICorner", temp).CornerRadius = UDim.new(0, 8)

    local hbg = Instance.new("Frame")
    hbg.Size = UDim2.new(1, 0, 1, 0)
    hbg.BackgroundColor3 = DARK_GRAY
    hbg.BackgroundTransparency = 1
    hbg.Name = "HoverBg"
    hbg.Parent = temp
    Instance.new("UICorner", hbg).CornerRadius = UDim.new(0, 8)

    local sbg = Instance.new("Frame")
    sbg.Size = UDim2.new(1, 0, 1, 0)
    sbg.BackgroundColor3 = BLUE_STROKE
    sbg.BackgroundTransparency = 1
    sbg.Name = "SelectedBg"
    sbg.Parent = temp
    Instance.new("UICorner", sbg).CornerRadius = UDim.new(0, 8)

    -- Icon ImageLabel (OPTIMIZED)
    local icon = Instance.new("ImageLabel")
    icon.Name = "ItemIcon"
    icon.Size = UDim2.new(0, 38, 0, 38)
    icon.Position = UDim2.new(0, 5, 0.5, -19)
    icon.BackgroundTransparency = 1
    icon.Image = ICON_IMAGE  -- OPTIMIZED: Menggunakan thumbnail
    icon.ScaleType = Enum.ScaleType.Fit
    icon.Parent = temp
    
    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 6)
    iconCorner.Parent = icon

    local n = Instance.new("TextLabel")
    n.Name = "NameLabel"
    n.Text = "Name: ..."
    n.Font = Enum.Font.GothamBold
    n.TextColor3 = WHITE
    n.TextSize = 11
    n.BackgroundTransparency = 1
    n.Size = UDim2.new(0.65, -48, 0, 18)
    n.Position = UDim2.new(0, 48, 0, 4)
    n.TextXAlignment = Enum.TextXAlignment.Left
    n.Parent = temp

    local p = Instance.new("TextLabel")
    p.Name = "PriceLabel"
    p.Text = "0 Robux"
    p.Font = Enum.Font.GothamBold
    p.TextColor3 = Color3.fromRGB(255, 255, 255)
    p.TextSize = 10
    p.BackgroundTransparency = 1
    p.Size = UDim2.new(0.4, 0, 0, 16)
    p.Position = UDim2.new(0, 48, 0, 26)
    p.TextXAlignment = Enum.TextXAlignment.Left
    p.Parent = temp

    local clk = Instance.new("TextButton")
    clk.Size = UDim2.new(1, 0, 1, 0)
    clk.BackgroundTransparency = 1
    clk.Text = ""
    clk.Name = "Click"
    clk.Parent = temp

    -- Load products + sort by price
    task.spawn(function()
        local success, products = pcall(MarketplaceService.GetDeveloperProductsAsync, MarketplaceService)
        if not success then 
            getgenv().Notify({Title = 'TERJADI KESALAHAN', Content = "Gagal memuat produk", Duration = 3})
            return 
        end

        local all = {}
        local page = products
        repeat
            for _, v in ipairs(page:GetCurrentPage()) do
                table.insert(all, v)
            end
            if not page.IsFinished then
                page:AdvanceToNextPageAsync()
                task.wait(0.05)
            end
        until page.IsFinished

        if #all == 0 then 
            getgenv().Notify({Title = 'TERJADI KESALAHAN', Content = "Tidak ada item yang ditemukan!", Duration = 3})
            return 
        end

        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("Frame") and c ~= temp then c:Destroy() end
        end

        -- Sort from lowest to highest price
        table.sort(all, function(a, b)
            local priceA = a.PriceInRobux or 0
            local priceB = b.PriceInRobux or 0
            return priceA < priceB
        end)

        getgenv().Notify({Title = "MEMUAT", Content = #all .. " items", Duration = 4})

        local totalH = 0
        for _, info in ipairs(all) do
            local card = temp:Clone()
            card.Visible = true
            card.Parent = scroll
            card.NameLabel.Text = (info.Name or "???")
            card.PriceLabel.Text = (info.PriceInRobux or 0) .. " Robux"

            -- Hover effect
            card.Click.MouseEnter:Connect(function()
                if selectedProductId ~= info.ProductId then
                    TweenService:Create(card.HoverBg, TweenInfo.new(0.2), {BackgroundTransparency = 0.58}):Play()
                end
            end)
            card.Click.MouseLeave:Connect(function()
                if selectedProductId ~= info.ProductId then
                    TweenService:Create(card.HoverBg, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
                end
            end)

            -- Select/Unselect
            card.Click.MouseButton1Click:Connect(function()
                if selectedProductId == info.ProductId then
                    -- Unselect
                    selectedProductId = nil
                    selectedProductName = ""
                    buy.Active = false
                    spamBuy.Active = false

                    TweenService:Create(card.SelectedBg, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
                else
                    -- Select
                    selectedProductId = info.ProductId
                    selectedProductName = info.Name or "Unknown"
                    buy.Active = true
                    spamBuy.Active = true

                    for _, otherCard in ipairs(scroll:GetChildren()) do
                        if otherCard:IsA("Frame") and otherCard:FindFirstChild("SelectedBg") and otherCard ~= card then
                            TweenService:Create(otherCard.SelectedBg, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
                        end
                    end
                    TweenService:Create(card.SelectedBg, TweenInfo.new(0.2), {BackgroundTransparency = 0.75}):Play()
                end
            end)

            totalH = totalH + card.Size.Y.Offset + layout.Padding.Offset
        end

        scroll.CanvasSize = UDim2.new(0, 0, 0, totalH + 8)
    end)

    -- Purchase button
    buy.MouseButton1Click:Connect(function()
        if not selectedProductId then 
            getgenv().Notify({Title = 'TERJADI KESALAHAN', Content = "Pilih item terlebih dahulu!", Duration = 3})
            return 
        end
        
        Finished(selectedProductId)
        getgenv().Notify({Title = 'SUCCESS', Content = "Pembelian berhasil!", Duration = 3})
        
        task.delay(1, function()
            buy.Text = "BUY"
            buy.BackgroundColor3 = SKY_BLUE
        end)
    end)

    -- Spam buy button
    spamBuy.MouseButton1Click:Connect(function()
        if not selectedProductId then
            getgenv().Notify({Title = 'TERJADI KESALAHAN', Content = "Pilih item terlebih dahulu!", Duration = 3})
            return
        end
        
        if spamBuyActive then
            spamBuyActive = false
            if spamBuyConnection then
                spamBuyConnection:Disconnect()
            end
            getgenv().Notify({Title = 'SPAM BUY', Content = 'DIMATIKAN', Duration = 3})
            spamBuy.Text = "SPAM BUY"
            spamBuy.BackgroundColor3 = SKY_BLUE
        else
            spamBuy.Text = "STOP"
            getgenv().Notify({Title = 'SPAM BUY', Content = 'AKTIF', Duration = 3})
            spamBuy.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            startSpamBuy()
        end
    end)

    return main
end

-- Initialize GUI
local guiInstance = createSIEXTHERHan()
guiInstance.Enabled = true