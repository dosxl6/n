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
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Buat ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SiextherAntiStaff"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 280, 0, 220)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 8)
HeaderCorner.Parent = Header

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 8, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SIEXTHER ANTI-STAFF [BETA]"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextColor3 = Color3.fromRGB(70, 130, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Button Minimize
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 26, 0, 26)
MinimizeBtn.Position = UDim2.new(1, -56, 0, 2)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
MinimizeBtn.Text = "–"
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinimizeBtn

-- Button Close
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -28, 0, 2)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

-- Status Text
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 20)
StatusLabel.Position = UDim2.new(0, 8, 0, 38)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Scanning..."
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 10
StatusLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

-- ScrollingFrame untuk Log
local LogFrame = Instance.new("ScrollingFrame")
LogFrame.Name = "LogFrame"
LogFrame.Size = UDim2.new(1, -16, 1, -68)
LogFrame.Position = UDim2.new(0, 8, 0, 60)
LogFrame.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
LogFrame.BorderSizePixel = 0
LogFrame.ScrollBarThickness = 3
LogFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
LogFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
LogFrame.Parent = MainFrame

local LogCorner = Instance.new("UICorner")
LogCorner.CornerRadius = UDim.new(0, 5)
LogCorner.Parent = LogFrame

local LogStroke = Instance.new("UIStroke")
LogStroke.Color = Color3.fromRGB(70, 130, 255)
LogStroke.Thickness = 1
LogStroke.Transparency = 0.5
LogStroke.Parent = LogFrame

local LogLayout = Instance.new("UIListLayout")
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Padding = UDim.new(0, 2)
LogLayout.Parent = LogFrame

-- Icon Minimized
local MinimizedIcon = Instance.new("TextButton")
MinimizedIcon.Name = "MinimizedIcon"
MinimizedIcon.Size = UDim2.new(0, 41, 0, 41)
MinimizedIcon.Position = UDim2.new(1, -65, 0, 15)
MinimizedIcon.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MinimizedIcon.Text = "⭐"
MinimizedIcon.Font = Enum.Font.GothamBold
MinimizedIcon.TextSize = 20
MinimizedIcon.Visible = false
MinimizedIcon.Draggable = true
MinimizedIcon.Parent = ScreenGui

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(0, 12)
IconCorner.Parent = MinimizedIcon

-- Variabel
local logCount = 0
local isRunning = true
local staffKeywords = {"admin", "mod", "moderator", "staff", "owner", "creator", "dev", "developer"}
local staffTitleKeywords = {
    "admin", "mod", "moderator", "staff", "owner", "creator", 
    "dev", "developer", "helper", "support", "manager", 
    "supervisor", "officer", "team", "employee"
}

-- Fungsi Log
local function addLog(text, color)
    logCount = logCount + 1
    
    local LogEntry = Instance.new("TextLabel")
    LogEntry.Size = UDim2.new(1, -8, 0, 18)
    LogEntry.BackgroundTransparency = 1
    LogEntry.Text = text
    LogEntry.Font = Enum.Font.Code
    LogEntry.TextSize = 9
    LogEntry.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    LogEntry.TextXAlignment = Enum.TextXAlignment.Left
    LogEntry.TextTruncate = Enum.TextTruncate.AtEnd
    LogEntry.LayoutOrder = logCount
    LogEntry.Parent = LogFrame
    
    LogFrame.CanvasSize = UDim2.new(0, 0, 0, LogLayout.AbsoluteContentSize.Y)
    LogFrame.CanvasPosition = Vector2.new(0, LogFrame.CanvasSize.Y.Offset)
end

-- Fungsi untuk mencari title di leaderstats
local function checkLeaderstatsTitle(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return false, nil end
    
    -- Cek semua child di leaderstats
    for _, stat in ipairs(leaderstats:GetChildren()) do
        if stat:IsA("StringValue") or stat:IsA("TextLabel") then
            local value = tostring(stat.Value):lower()
            
            for _, keyword in ipairs(staffTitleKeywords) do
                if value:find(keyword) then
                    return true, stat.Name .. ": " .. tostring(stat.Value)
                end
            end
        end
        
        -- Cek nama stat itu sendiri
        local statName = stat.Name:lower()
        if statName == "title" or statName == "rank" or statName == "role" then
            local value = tostring(stat.Value):lower()
            for _, keyword in ipairs(staffTitleKeywords) do
                if value:find(keyword) then
                    return true, stat.Name .. ": " .. tostring(stat.Value)
                end
            end
        end
    end
    
    return false, nil
end

-- Fungsi untuk mencari title di PlayerGui (overhead/nametag)
local function checkPlayerGuiTitle(player)
    local character = player.Character
    if not character then return false, nil end
    
    local head = character:FindFirstChild("Head")
    if not head then return false, nil end
    
    -- Cek BillboardGui atau TextLabel di atas kepala
    for _, obj in ipairs(head:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextBox") then
            local text = obj.Text:lower()
            
            for _, keyword in ipairs(staffTitleKeywords) do
                if text:find(keyword) then
                    return true, "Overhead: " .. obj.Text
                end
            end
        end
    end
    
    return false, nil
end

-- Fungsi Cek Staff (ENHANCED)
local function isStaff(player)
    local name = player.Name:lower()
    local displayName = player.DisplayName:lower()
    
    -- 1. Cek nama dan display name
    for _, keyword in ipairs(staffKeywords) do
        if name:find(keyword) or displayName:find(keyword) then
            addLog("🔍 Detected via name: " .. keyword, Color3.fromRGB(255, 150, 100))
            return true, "Name keyword: " .. keyword
        end
    end
    
    -- 2. Cek leaderstats title
    local hasStaffTitle, titleInfo = checkLeaderstatsTitle(player)
    if hasStaffTitle then
        addLog("🔍 Detected via leaderstats: " .. titleInfo, Color3.fromRGB(255, 150, 100))
        return true, titleInfo
    end
    
    -- 3. Cek overhead title (tunggu character load)
    task.wait(0.5)
    local hasOverheadTitle, overheadInfo = checkPlayerGuiTitle(player)
    if hasOverheadTitle then
        addLog("🔍 Detected via overhead: " .. overheadInfo, Color3.fromRGB(255, 150, 100))
        return true, overheadInfo
    end
    
    -- 4. Cek group rank (opsional)
    local success, rank = pcall(function()
        return player:GetRankInGroup(0) -- Ganti 0 dengan Group ID game
    end)
    
    if success and rank >= 250 then
        addLog("🔍 Detected via group rank: " .. rank, Color3.fromRGB(255, 150, 100))
        return true, "Group rank: " .. rank
    end
    
    return false, nil
end

-- Fungsi Server Hop
local function serverHop(reason)
    addLog("⚠️ STAFF DETECTED! Reason: " .. (reason or "Unknown"), Color3.fromRGB(255, 100, 100))
    StatusLabel.Text = "⚠️ Server Hopping!"
    StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    
    wait(1)
    
    local success, errorMsg = pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
    
    if not success then
        addLog("❌ Hop failed: " .. tostring(errorMsg), Color3.fromRGB(255, 50, 50))
    end
end

-- Fungsi Scan Players
local function scanPlayers()
    while isRunning do
        local playerList = Players:GetPlayers()
        local totalPlayers = #playerList
        local scannedCount = 0
        
        for i, player in ipairs(playerList) do
            if not isRunning then break end
            
            if player ~= LocalPlayer then
                scannedCount = scannedCount + 1
                
                task.spawn(function()
                    addLog("[" .. scannedCount .. "/" .. totalPlayers .. "] Scan: " .. player.Name, Color3.fromRGB(150, 150, 150))
                end)
                
                local staffDetected, reason = isStaff(player)
                
                if staffDetected then
                    addLog("🚨 STAFF: " .. player.Name .. " (" .. (reason or "Unknown") .. ")", Color3.fromRGB(255, 80, 80))
                    
                    game.StarterGui:SetCore("SendNotification", {
                        Title = "⚠️ Staff Alert";
                        Text = player.Name .. " - " .. (reason or "Detected!");
                        Duration = 5;
                    })
                    
                    serverHop(reason)
                    return
                else
                    task.spawn(function()
                        addLog("✓ Safe: " .. player.Name, Color3.fromRGB(100, 200, 100))
                    end)
                end
                
                task.wait(0.3)
            end
        end
        
        StatusLabel.Text = "Semua Aman - Pemindaian Ulang..."
        StatusLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
        
        task.wait(3)
    end
end

-- Event Buttons
MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MinimizedIcon.Visible = true
end)

MinimizedIcon.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    MinimizedIcon.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
    isRunning = false
    ScreenGui:Destroy()
end)

-- Mulai Scanning
addLog("SIEXTHER ANTI STAFF", Color3.fromRGB(70, 130, 255))
addLog("FVCK YOU MODERATOR", Color3.fromRGB(70, 130, 255))
addLog("━━━━━━━━━━━━━━━━━━", Color3.fromRGB(70, 130, 255))


task.spawn(scanPlayers)

-- Monitor player join
Players.PlayerAdded:Connect(function(player)
    task.wait(1)
    addLog("👤 Joined: " .. player.Name, Color3.fromRGB(255, 200, 100))
    
    local staffDetected, reason = isStaff(player)
    if staffDetected then
        addLog("🚨 STAFF JOINED: " .. player.Name .. " (" .. (reason or "Unknown") .. ")", Color3.fromRGB(255, 80, 80))
        
        game.StarterGui:SetCore("SendNotification", {
            Title = "⚠️ Staff Joined!";
            Text = player.Name .. " - " .. (reason or "Detected!");
            Duration = 5;
        })
        
        serverHop(reason)
    end
end)

-- Monitor character added (untuk deteksi overhead title yang baru muncul)
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        task.wait(2) -- Tunggu overhead title load
        
        local hasOverheadTitle, overheadInfo = checkPlayerGuiTitle(player)
        if hasOverheadTitle then
            addLog("🚨 STAFF OVERHEAD DETECTED: " .. player.Name, Color3.fromRGB(255, 80, 80))
            serverHop(overheadInfo)
        end
    end)
end)