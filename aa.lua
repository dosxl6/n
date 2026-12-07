-- [SIEXTHER] VIP UNIV Liquid Glass theme v8 (glass animation, NO blue-screen effect, layout-safe).
-- Same values as VIPUNIV.lua (palette, settings.Glass.surface/.card, GlassTint,
-- GlassFill, panel 0.48 / card 0.88, corner 22/11, sheen timing 1.7s Sine
-- every 7s, hover 0.84/0.88) BUT the sheen sweep is done by tweening the
-- GlassTint UIGradient Offset instead of a moving Frame:
--  * This finisher creates NO GuiObject at all (no Frame/Image/Text).
--    It only adds UIGradient / UICorner / UIStroke, which are NOT layout
--    items, so UIListLayout/UIGridLayout panels can never be scrambled.
--  * No screen effect, no lighting change, no descendant clipping, no Size /
--    Position / ZIndex changes, and no BackgroundColor3 property watcher
--    (nothing fights the original scripts, so toggles/states keep working).
--  * TextLabels/TextBoxes/ImageLabels are never restyled.
-- Singleton: only the first loaded copy runs; everything is pcall-guarded.
if getgenv and getgenv().SIEXTHER_VIP_GLASS_V8 then return end
if getgenv then getgenv().SIEXTHER_VIP_GLASS_V8 = true end
task.spawn(function()
    local TweenService = game:GetService("TweenService")

    -- ===== copied from VIPUNIV.lua: palette + Glass (screen-effect size omitted on purpose) =====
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
    -- Functional parts that must never be glassed: slider fills/knobs, toggle
    -- dots, status indicators, progress fills, check marks.
    local function isFunctionalPart(obj)
        local n = string.lower(obj.Name)
        return string.find(n, "fill", 1, true) or string.find(n, "knob", 1, true)
            or string.find(n, "thumb", 1, true) or string.find(n, "handle", 1, true)
            or string.find(n, "dot", 1, true) or string.find(n, "indicator", 1, true)
            or string.find(n, "checkmark", 1, true) or string.find(n, "progress", 1, true)
            or string.find(n, "sheen", 1, true) or string.find(n, "shadow", 1, true)
    end

    local mainPanels = {} -- [ScreenGui] = panel

    local function stylePanel(panel, gui)
        panel.BackgroundColor3 = settings.bgColor
        panel.BorderSizePixel = 0
        settings.Glass.surface(panel, settings.Glass.panelTransparency, 22, 0.18)
        if panel:GetAttribute("VIPGlassV8Panel") then return end
        panel:SetAttribute("VIPGlassV8Panel", true)
        -- GlassTint copied verbatim from VIPUNIV.
        local tint = panel:FindFirstChild("GlassTint")
        if not tint then
            tint = Instance.new("UIGradient")
            tint.Name = "GlassTint"
            tint.Rotation = 100
            tint.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
                ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
            })
            tint.Parent = panel
        end
        -- LiquidSheen, layout-safe version: the SAME 1.7s Sine sweep every
        -- 7s as VIPUNIV, but it tweens the tint gradient's Offset, so no
        -- moving Frame ever enters the panel or its layout.
        task.spawn(function()
            while panel.Parent do
                if panel.Visible and gui.Enabled then
                    tint.Offset = Vector2.new(-1, 0)
                    local sweep = TweenService:Create(tint,
                        TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                        {Offset = Vector2.new(1, 0)})
                    sweep:Play()
                    sweep.Completed:Wait()
                end
                task.wait(7)
            end
        end)
    end

    local function styleCard(obj)
        if obj:GetAttribute("VIPGlassV8") then return end
        if obj.BackgroundTransparency >= 0.99 then return end
        if isFunctionalPart(obj) then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        local size = absSize(obj)
        if size.X > 0 and (size.X < 40 or size.Y < 18) then return end
        obj:SetAttribute("VIPGlassV8", true)
        if isBlue(c) then
            -- Active/primary element: keep its blue exactly, glass edge only.
            local tr = obj.BackgroundTransparency
            settings.Glass.surface(obj, tr, compactRadius(size, 11), 0.62)
            obj.BackgroundColor3 = c
            obj.BackgroundTransparency = math.max(tr, 0.15)
            return
        end
        glassCard(obj, compactRadius(size, 11))
    end

    local styleObject
    styleObject = function(obj, gui)
        -- Only background-bearing containers/buttons. Labels, text boxes,
        -- images and scrolling frames are left exactly as authored.
        if not (obj:IsA("Frame") or obj:IsA("TextButton")) then return end
        local parent = obj.Parent
        local isPanel = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local size = absSize(obj)
            if size.X >= 110 and size.Y >= 55 then
                isPanel = true
            elseif not obj:GetAttribute("VIPGlassV8Retry") then
                obj:SetAttribute("VIPGlassV8Retry", true)
                task.delay(1, function()
                    if obj.Parent then pcall(styleObject, obj, gui) end
                end)
            end
        end
        if isPanel then
            if not mainPanels[gui] then mainPanels[gui] = obj end
            pcall(stylePanel, obj, gui)
        else
            pcall(styleCard, obj)
        end
    end

    local function rescan(gui)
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
                mainPanels[gui] = best
                pcall(stylePanel, best, gui)
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc, gui)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassV8Watch") then return end
        gui:SetAttribute("VIPGlassV8Watch", true)
        rescan(gui)
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc, gui)
        end)
    end

    local EXTRA_NAMES = {
        BypassGenUI = true, AntiLagFPSBooster = true, SuperRingPartsGUI = true,
        CrosshairHub_UI = true, HeavyWinds2GUI = true, PartOrbitBlackHoleGUI = true,
        AutoTranslateGUI = true, ESPPlayerGUI = true, ToFTargetSelector = true,
        RemoteFirer = true, BackgroundNotif = true, DraggableGui = true,
        Emoter = true, ExplorerSelections = true, FlyModernGUI = true,
        AutoWalkRecorder = true, ModernAudioScanner = true, DayCycleChanger = true,
        ServerBrowserGui = true, TeleportGUI = true,
    }
    local function isTarget(gui)
        if not gui:IsA("ScreenGui") or gui.Name == "SiextherIlhan" then return false end
        local up = string.upper(gui.Name)
        if string.find(up, "SIEXTHER", 1, true) or string.find(up, "SXTHR", 1, true)
            or string.find(up, "HANN", 1, true) or string.find(up, "ILHAN", 1, true) then
            return true
        end
        return EXTRA_NAMES[gui.Name] == true
    end

    local function sweep(root)
        if not root then return end
        for _, child in ipairs(root:GetChildren()) do
            if isTarget(child) then pcall(watchGui, child) end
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
    for _, root in ipairs(roots) do pcall(hookRoot, root) end
    for _ = 1, 5 do
        task.wait(2)
        for _, root in ipairs(roots) do pcall(sweep, root) end
    end
end)
-- [/SIEXTHER VIP UNIV v8]
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

loadstring(game:HttpGet("https://raw.githubusercontent.com/dosxl6/n/refs/heads/main/han.lua"))()

-- Database System
local DATABASE_NAME = "SiextherSpam"
local savedMessages = {}

local function loadMessages()
    local success, result = pcall(function()
        return HttpService:JSONDecode(readfile(DATABASE_NAME .. ".json"))
    end)
    
    if success and result then
        savedMessages = result
    else
        -- Default messages
        savedMessages = {
            "SIEXTHER",
            "SXTHR",
            "SIEXTHER WAS HERE",
            "WSP ALL KACUNG",
            "SIEXTHER 🔥🔥🔥",
            "",
            "",
            "",
            "",
            ""
        }
    end
end

-- Save messages to database
local function saveMessages()
    pcall(function()
        writefile(DATABASE_NAME .. ".json", HttpService:JSONEncode(savedMessages))
    end)
end

-- Initialize
loadMessages()

-- Spam Variables
local isSpamming = false
local DELAY = 0.001
local CHANGE_INTERVAL = 0.8
local currentMessageIndex = 1
local lastChangeTime = tick()

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SiextherSpamHan"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 380, 0, 340)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -199)
mainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(70, 130, 255)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleBar

-- Title fix for bottom corners
local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1, 0, 0, 10)
titleFix.Position = UDim2.new(0, 0, 1, -10)
titleFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
titleFix.BorderSizePixel = 0
titleFix.Parent = titleBar

-- Title Text
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -75, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SIEXTHER SPAM  |  DWYOR!!!"
titleLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
titleLabel.TextSize = 14
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Minimize Button
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeBtn"
minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
minimizeBtn.Position = UDim2.new(1, -58, 0.5, -13)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
minimizeBtn.Text = "–"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 16
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = titleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minimizeBtn

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -28, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -14, 1, -40)
contentFrame.Position = UDim2.new(0, 7, 0, 35)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local textBoxes = {}
local ROW_COUNT = 5
local COL_COUNT = 2
local BOX_WIDTH = 178
local BOX_HEIGHT = 48
local SPACING_X = 6
local SPACING_Y = 5

for row = 0, ROW_COUNT - 1 do
    for col = 0, COL_COUNT - 1 do
        local index = row * COL_COUNT + col + 1
        
        -- Container for each textbox + buttons
        local container = Instance.new("Frame")
        container.Name = "Container" .. index
        container.Size = UDim2.new(0, BOX_WIDTH, 0, BOX_HEIGHT)
        container.Position = UDim2.new(0, col * (BOX_WIDTH + SPACING_X), 0, row * (BOX_HEIGHT + SPACING_Y))
        container.BackgroundTransparency = 1
        container.Parent = contentFrame
        
        -- TextBox
        local textBox = Instance.new("TextBox")
        textBox.Name = "TextBox" .. index
        textBox.Size = UDim2.new(1, 0, 0, 26)
        textBox.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
        textBox.Text = savedMessages[index] or ""
        textBox.PlaceholderText = "Message " .. index
        textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        textBox.PlaceholderColor3 = Color3.fromRGB(110, 135, 175)
        textBox.TextSize = 11
        textBox.Font = Enum.Font.Gotham
        textBox.ClearTextOnFocus = false
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.BorderSizePixel = 0
        textBox.Parent = container
        
        local tbCorner = Instance.new("UICorner")
        tbCorner.CornerRadius = UDim.new(0, 5)
        tbCorner.Parent = textBox
        
        local tbPadding = Instance.new("UIPadding")
        tbPadding.PaddingLeft = UDim.new(0, 6)
        tbPadding.PaddingRight = UDim.new(0, 6)
        tbPadding.Parent = textBox
        
        table.insert(textBoxes, textBox)
        
        -- Save Button
        local saveBtn = Instance.new("TextButton")
        saveBtn.Name = "SaveBtn" .. index
        saveBtn.Size = UDim2.new(0.48, 0, 0, 18)
        saveBtn.Position = UDim2.new(0, 0, 0, 29)
        saveBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 80)
        saveBtn.Text = "Save"
        saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        saveBtn.TextSize = 9
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.BorderSizePixel = 0
        saveBtn.Parent = container
        
        local saveCorner = Instance.new("UICorner")
        saveCorner.CornerRadius = UDim.new(0, 4)
        saveCorner.Parent = saveBtn
        
        -- Reset Button
        local resetBtn = Instance.new("TextButton")
        resetBtn.Name = "ResetBtn" .. index
        resetBtn.Size = UDim2.new(0.48, 0, 0, 18)
        resetBtn.Position = UDim2.new(0.52, 0, 0, 29)
        resetBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
        resetBtn.Text = "Reset"
        resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        resetBtn.TextSize = 9
        resetBtn.Font = Enum.Font.GothamBold
        resetBtn.BorderSizePixel = 0
        resetBtn.Parent = container
        
        local resetCorner = Instance.new("UICorner")
        resetCorner.CornerRadius = UDim.new(0, 4)
        resetCorner.Parent = resetBtn
        
        -- Button Functions
        saveBtn.MouseButton1Click:Connect(function()
            savedMessages[index] = textBox.Text
            saveMessages()
            
            -- Notification
            getgenv().Notify({
                Title = 'MESSAGE SAVED', 
                Content = 'Message ' .. index .. ' saved successfully!', 
                Duration = 3
            })
            
            -- Animation
            local originalColor = saveBtn.BackgroundColor3
            saveBtn.BackgroundColor3 = Color3.fromRGB(70, 200, 100)
            wait(0.2)
            saveBtn.BackgroundColor3 = originalColor
        end)
        
        resetBtn.MouseButton1Click:Connect(function()
            textBox.Text = ""
            savedMessages[index] = ""
            saveMessages()
            
            -- Notification
            getgenv().Notify({
                Title = 'MESSAGE RESET', 
                Content = 'Message ' .. index .. ' has been cleared!', 
                Duration = 3
            })
            
            -- Animation
            local originalColor = resetBtn.BackgroundColor3
            resetBtn.BackgroundColor3 = Color3.fromRGB(220, 100, 70)
            wait(0.2)
            resetBtn.BackgroundColor3 = originalColor
        end)
    end
end

-- Control Buttons Frame
local controlFrame = Instance.new("Frame")
controlFrame.Name = "ControlFrame"
controlFrame.Size = UDim2.new(1, -14, 0, 35)
controlFrame.Position = UDim2.new(0, 7, 1, -40)
controlFrame.BackgroundTransparency = 1
controlFrame.Parent = mainFrame

-- Spam Button
local spamBtn = Instance.new("TextButton")
spamBtn.Name = "SpamBtn"
spamBtn.Size = UDim2.new(0.48, 0, 1, 0)
spamBtn.Position = UDim2.new(0, 0, 0, 0)
spamBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
spamBtn.Text = "START"
spamBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spamBtn.TextSize = 12
spamBtn.Font = Enum.Font.GothamBold
spamBtn.BorderSizePixel = 0
spamBtn.Parent = controlFrame

local spamCorner = Instance.new("UICorner")
spamCorner.CornerRadius = UDim.new(0, 6)
spamCorner.Parent = spamBtn

-- Stop Button
local stopBtn = Instance.new("TextButton")
stopBtn.Name = "StopBtn"
stopBtn.Size = UDim2.new(0.48, 0, 1, 0)
stopBtn.Position = UDim2.new(0.52, 0, 0, 0)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
stopBtn.Text = "STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 12
stopBtn.Font = Enum.Font.GothamBold
stopBtn.BorderSizePixel = 0
stopBtn.Parent = controlFrame

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 6)
stopCorner.Parent = stopBtn

local floatingBtn = Instance.new("TextButton")
floatingBtn.Name = "FloatingBtn"
floatingBtn.Size = UDim2.new(0, 41, 0, 41)
floatingBtn.Position = UDim2.new(1, -70, 0, 20)
floatingBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
floatingBtn.Text = "🦊"
floatingBtn.TextSize = 20
floatingBtn.Font = Enum.Font.GothamBold
floatingBtn.BorderSizePixel = 0
floatingBtn.Visible = false
floatingBtn.Parent = screenGui
floatingBtn.Draggable = true

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 12)
floatCorner.Parent = floatingBtn

-- Spam Function
local function startSpam()
    isSpamming = true
    spamBtn.Text = "SPAMMING..."
    spamBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
    
    -- Notification
    getgenv().Notify({
        Title = 'SPAM STARTED', 
        Content = 'Spamming is now active!', 
        Duration = 3
    })
    
    spawn(function()
        while isSpamming do
            if tick() - lastChangeTime >= CHANGE_INTERVAL then
                local availableMessages = {}
                for i, msg in ipairs(savedMessages) do
                    if msg and msg ~= "" then
                        table.insert(availableMessages, msg)
                    end
                end
                
                if #availableMessages > 0 then
                    currentMessageIndex = math.random(1, #availableMessages)
                    lastChangeTime = tick()
                end
            end
            
            local availableMessages = {}
            for i, msg in ipairs(savedMessages) do
                if msg and msg ~= "" then
                    table.insert(availableMessages, msg)
                end
            end
            
            if #availableMessages > 0 then
                local currentMessage = availableMessages[currentMessageIndex]
                
                pcall(function()
                    local channel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                    if channel then
                        channel:SendAsync(currentMessage)
                    end
                end)
                
                pcall(function()
                    ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(currentMessage, "All")
                end)
            end
            
            wait(DELAY)
        end
    end)
end

local function stopSpam()
    isSpamming = false
    spamBtn.Text = "START"
    spamBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    
    -- Notification
    getgenv().Notify({
        Title = 'SPAM STOPPED', 
        Content = 'Spamming has been disabled!', 
        Duration = 3
    })
end

-- Button Connections
spamBtn.MouseButton1Click:Connect(function()
    if not isSpamming then
        startSpam()
    end
end)

stopBtn.MouseButton1Click:Connect(function()
    stopSpam()
end)

minimizeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    floatingBtn.Visible = true
end)

floatingBtn.MouseButton1Click:Connect(function()
    floatingBtn.Visible = false
    mainFrame.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    stopSpam()
    screenGui:Destroy()
end)

-- Make GUI Draggable
local dragging
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Hover Effects
local function addHoverEffect(button, normalColor, hoverColor)
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = hoverColor
    end)
    
    button.MouseLeave:Connect(function()
        if button == spamBtn and isSpamming then
            button.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
        else
            button.BackgroundColor3 = normalColor
        end
    end)
end

addHoverEffect(minimizeBtn, Color3.fromRGB(30, 30, 35), Color3.fromRGB(50, 50, 55))
addHoverEffect(closeBtn, Color3.fromRGB(180, 50, 50), Color3.fromRGB(220, 70, 70))
addHoverEffect(spamBtn, Color3.fromRGB(70, 130, 255), Color3.fromRGB(90, 150, 255))
addHoverEffect(stopBtn, Color3.fromRGB(180, 0, 0), Color3.fromRGB(220, 70, 70))