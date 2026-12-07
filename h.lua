-- [SIEXTHER] VIP UNIV Liquid Glass theme v2: restyles this script's SIEXTHER
-- GUIs exactly like the VIP UNIV main GUI (settings.Glass in VIPUNIV.lua):
--   main panel : Color3 43,62,91 at 0.48 transparency + GlassTint gradient
--   cards/etc  : Color3 219,232,255 at 0.88 transparency + GlassFill gradient
--                + glass edge stroke (primary 70,130,255, transparency 0.62)
--   blue parts : kept primary, given a slight glass transparency
--   red/green/other status colors are left untouched.
-- Everything is pcall-guarded and idempotent; it only watches SIEXTHER-named
-- ScreenGuis and never touches the main VIP UNIV GUI ("SiextherIlhan").
task.spawn(function()
    local PRIMARY = Color3.fromRGB(70, 130, 255)
    local PANEL = Color3.fromRGB(43, 62, 91)
    local CARD = Color3.fromRGB(219, 232, 255)
    local WHITE = Color3.fromRGB(255, 255, 255)

    local function spread(c)
        return (math.max(c.R, math.max(c.G, c.B)) - math.min(c.R, math.min(c.G, c.B))) * 255
    end
    local function isBlue(c)
        return c.B > c.G + 0.08 and c.B > c.R + 0.08
    end
    local function isSemantic(c)
        return spread(c) > 60 and not isBlue(c)
    end

    local function addCorner(obj, radius)
        if not obj:FindFirstChildOfClass("UICorner") then
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, radius)
            corner.Parent = obj
        end
    end
    local function addStroke(obj, thickness, transparency)
        if not obj:FindFirstChildOfClass("UIStroke") then
            local stroke = Instance.new("UIStroke")
            stroke.Color = PRIMARY
            stroke.Thickness = thickness
            stroke.Transparency = transparency
            stroke.Parent = obj
        end
    end
    local function addGradient(obj, name, rotation, colors)
        if obj:FindFirstChild(name) then return end
        local grad = Instance.new("UIGradient")
        grad.Name = name
        grad.Rotation = rotation
        grad.Color = ColorSequence.new(colors)
        grad.Parent = obj
    end

    local applyGlass
    applyGlass = function(obj)
        if not (obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel")
            or obj:IsA("TextBox") or obj:IsA("ScrollingFrame")) then return end
        if obj.BackgroundTransparency >= 0.99 then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        obj:SetAttribute("VIPGlassBusy", true)
        local parent = obj.Parent
        local styled = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local ok, size = pcall(function() return obj.AbsoluteSize end)
            if ok and size.X >= 110 and size.Y >= 55 then
                obj.BackgroundColor3 = PANEL
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.48)
                addGradient(obj, "VIPGlassTint", 100, {
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
                    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
                })
                addCorner(obj, 12)
                addStroke(obj, 2, 0.18)
                styled = true
            end
        end
        if not styled then
            if isBlue(c) then
                if obj.BackgroundTransparency < 0.15 then
                    obj.BackgroundTransparency = 0.15
                end
                styled = true
            else
                obj.BackgroundColor3 = CARD
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.88)
                addGradient(obj, "VIPGlassFill", 105, {
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(183, 207, 243)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 244, 255)),
                })
                addCorner(obj, 11)
                addStroke(obj, 1, 0.62)
                styled = true
            end
        end
        if styled and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
            local tc = obj.TextColor3
            if spread(tc) <= 45 and tc ~= WHITE then
                obj.TextColor3 = WHITE
            end
        end
        obj:SetAttribute("VIPGlassBusy", false)
        if styled then obj:SetAttribute("VIPGlassed", true) end
    end

    local function styleObject(obj)
        pcall(applyGlass, obj)
        -- Scripts often reset a button/frame back to their old dark color
        -- after a press or state change: re-glass neutral colors, but let
        -- blue/state colors win.
        if obj:IsA("GuiObject") and not obj:GetAttribute("VIPGlassWatchObj") then
            obj:SetAttribute("VIPGlassWatchObj", true)
            obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                if obj:GetAttribute("VIPGlassBusy") then return end
                if not obj:GetAttribute("VIPGlassed") then return end
                local c = obj.BackgroundColor3
                if isSemantic(c) or isBlue(c) then return end
                if c == CARD or c == PANEL then return end
                pcall(applyGlass, obj)
            end)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassWatch") then return end
        gui:SetAttribute("VIPGlassWatch", true)
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc)
        end
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc)
        end)
    end

    local function isTarget(gui)
        return gui:IsA("ScreenGui") and gui.Name ~= "SiextherIlhan"
            and string.find(string.upper(gui.Name), "SIEXTHER", 1, true) ~= nil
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
    for _, root in ipairs(roots) do
        pcall(hookRoot, root)
    end
    for _ = 1, 5 do
        task.wait(2)
        for _, root in ipairs(roots) do
            pcall(sweep, root)
        end
    end
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BLACKLIST = {
    "rejoin",
    "resetcheckpoint",
    "resetcp",
    "backtobasecamp",
    "backbc",
    "basecamp",
    "respawn",
    "teleport",
    "afk",
    "afkglobal"
}

-- Function untuk cek apakah remote di-blacklist
local function isBlacklisted(remoteName)
    local lowerName = remoteName:lower()
    for _, keyword in ipairs(BLACKLIST) do
        if lowerName:find(keyword:lower()) then
            return true
        end
    end
    return false
end

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RemoteFirer"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Main Frame (UKURAN DIPERKECIL)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "SIEXTHERDOMB"
mainFrame.Size = UDim2.new(0, 260, 0, 300)
mainFrame.Position = UDim2.new(0.5, -130, 0.5, -180)
mainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(70, 130, 255)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, -90, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SIEXTHER INJECTION"
titleLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 27, 0, 27)
closeButton.Position = UDim2.new(1, -35, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeButton.BorderSizePixel = 0
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Floating Button
local floatingButton = Instance.new("TextButton")
floatingButton.Name = "FloatingButton"
floatingButton.Size = UDim2.new(0, 55, 0, 55)
floatingButton.Position = UDim2.new(1, -75, 1, -75)
floatingButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
floatingButton.BorderSizePixel = 0
floatingButton.Text = "⭐"
floatingButton.TextSize = 28
floatingButton.Font = Enum.Font.GothamBold
floatingButton.Visible = false
floatingButton.Active = true
floatingButton.Draggable = true
floatingButton.Parent = screenGui

local floatingCorner = Instance.new("UICorner")
floatingCorner.CornerRadius = UDim.new(1, 0)
floatingCorner.Parent = floatingButton

local floatingStroke = Instance.new("UIStroke")
floatingStroke.Color = Color3.fromRGB(255, 255, 255)
floatingStroke.Thickness = 2
floatingStroke.Parent = floatingButton

-- Log Display Frame
local logFrame = Instance.new("Frame")
logFrame.Name = "LogFrame"
logFrame.Size = UDim2.new(1, -16, 1, -100)
logFrame.Position = UDim2.new(0, 8, 0, 48)
logFrame.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
logFrame.BorderSizePixel = 0
logFrame.Parent = mainFrame

local logCorner = Instance.new("UICorner")
logCorner.CornerRadius = UDim.new(0, 8)
logCorner.Parent = logFrame

local logScroll = Instance.new("ScrollingFrame")
logScroll.Name = "LogScroll"
logScroll.Size = UDim2.new(1, -10, 1, -10)
logScroll.Position = UDim2.new(0, 5, 0, 5)
logScroll.BackgroundTransparency = 1
logScroll.BorderSizePixel = 0
logScroll.ScrollBarThickness = 4
logScroll.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
logScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
logScroll.Parent = logFrame

local logLayout = Instance.new("UIListLayout")
logLayout.SortOrder = Enum.SortOrder.LayoutOrder
logLayout.Padding = UDim.new(0, 3)
logLayout.Parent = logScroll

-- Action Button (WARNA AWAL SKY BLUE)
local actionButton = Instance.new("TextButton")
actionButton.Name = "ActionButton"
actionButton.Size = UDim2.new(1, -16, 0, 40)
actionButton.Position = UDim2.new(0, 8, 1, -48)
actionButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)  -- SKY BLUE untuk SCAN
actionButton.BorderSizePixel = 0
actionButton.Text = "SCAN"
actionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
actionButton.TextSize = 15
actionButton.Font = Enum.Font.GothamBold
actionButton.Parent = mainFrame

local actionCorner = Instance.new("UICorner")
actionCorner.CornerRadius = UDim.new(0, 8)
actionCorner.Parent = actionButton

-- Variables
local isSpamming = false
local isDone = false
local remoteButtons = {}

-- Function to add log
local function addLog(message, color)
    local logEntry = Instance.new("TextLabel")
    logEntry.Size = UDim2.new(1, -5, 0, 18)
    logEntry.BackgroundTransparency = 1
    logEntry.Text = "[" .. os.date("%H:%M:%S") .. "] " .. message
    logEntry.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    logEntry.TextSize = 10
    logEntry.Font = Enum.Font.Code
    logEntry.TextXAlignment = Enum.TextXAlignment.Left
    logEntry.TextWrapped = true
    logEntry.TextYAlignment = Enum.TextYAlignment.Top
    logEntry.LayoutOrder = #logScroll:GetChildren()
    logEntry.Parent = logScroll
    
    task.wait()
    logScroll.CanvasSize = UDim2.new(0, 0, 0, logLayout.AbsoluteContentSize.Y + 10)
    logScroll.CanvasPosition = Vector2.new(0, logScroll.CanvasSize.Y.Offset)
end

-- Fire remote function
function fireRemote(remote)
    local args = {remote.Name, 42, true}
    
    if remote:IsA("RemoteEvent") then
        remote:FireServer(unpack(args))
        addLog("✓ Injection: " .. remote.Name, Color3.fromRGB(100, 255, 100))
        print("Injection RemoteEvent: " .. remote:GetFullName() .. " dengan argumen: " .. table.concat(args, ", "))
    elseif remote:IsA("RemoteFunction") then
        local success, result = pcall(function()
            return remote:InvokeServer(unpack(args))
        end)
        if success then
            addLog("✓ Dipanggil: " .. remote.Name, Color3.fromRGB(100, 200, 255))
            print("Fungsi Jarak Jauh yang Dipanggil: " .. remote:GetFullName() .. " dengan argumen: " .. table.concat(args, ", ") .. " | Hasil: " .. tostring(result))
        else
            addLog("x Gagal: " .. remote.Name, Color3.fromRGB(255, 100, 100))
            warn("Gagal memanggil RemoteFunction: " .. remote:GetFullName() .. " | Kesalahan: " .. tostring(result))
        end
    end
end

-- Populate remotes dengan FILTER BLACKLIST
local function populateRemotes()
    for _, button in ipairs(remoteButtons) do
        button:Destroy()
    end
    remoteButtons = {}
    
    local remotes = {}
    local ignoredCount = 0
    
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            if isBlacklisted(obj.Name) then
                -- SKIP remote yang di-blacklist
                ignoredCount = ignoredCount + 1
                addLog("⊘ Skip: " .. obj.Name, Color3.fromRGB(150, 150, 150))
            else
                table.insert(remotes, obj)
            end
        end
    end
    
    -- Create invisible buttons
    for _, remote in ipairs(remotes) do
        local button = Instance.new("TextButton")
        button.Name = remote.Name .. "_" .. remote:GetFullName()
        button.Visible = false
        button.Parent = screenGui
        
        button.MouseButton1Click:Connect(function()
            fireRemote(remote)
        end)
        
        table.insert(remoteButtons, button)
    end
    
    addLog("Ditemukan " .. #remotes .. " remotes (" .. ignoredCount .. " skip)", Color3.fromRGB(255, 200, 100))
    print("Ditemukan " .. #remotes .. " remotes, skip " .. ignoredCount .. " masuk daftar hitam remotes")
    
    return #remotes
end

-- Start spam
local function startSpam()
    if isSpamming or isDone then return end
    
    isSpamming = true
    actionButton.Text = "BERHENTI"
    actionButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)  -- RED untuk BERHENTI
    
    addLog("—— SCAN DIMULAI ——", Color3.fromRGB(70, 130, 255))
    
    local totalRemotes = populateRemotes()
    
    if totalRemotes == 0 then
        addLog("⚠ Tidak ada remote yang ditemukan!", Color3.fromRGB(255, 150, 50))
        stopSpam()
        return
    end
    
    spawn(function()
        addLog(">>> Siklus spam dimulai <<<", Color3.fromRGB(150, 150, 255))
        
        for i, button in ipairs(remoteButtons) do
            if not isSpamming then break end
            
            addLog("Injection [" .. i .. "/" .. #remoteButtons .. "] " .. button.Name:match("(.-)_"), Color3.fromRGB(200, 200, 255))
            
            for _, connection in pairs(getconnections(button.MouseButton1Click)) do
                connection:Fire()
            end
            
            wait(0.05)
        end
        
        if isSpamming then
            addLog(">>> Penyelesaian Injection! <<<", Color3.fromRGB(100, 255, 150))
            isSpamming = false
            isDone = true
            actionButton.Text = "SELESAI"
            actionButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)  -- Kembali SKY BLUE
        end
    end)
end

local function stopSpam()
    isSpamming = false
    if not isDone then
        actionButton.Text = "SCAN"
        actionButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)  -- Kembali SKY BLUE
        addLog("—— SCAN DIBERHENTIKAN ——", Color3.fromRGB(220, 50, 50))
    end
end

-- Button Events
actionButton.MouseButton1Click:Connect(function()
    if isDone then
        screenGui:Destroy()
    elseif isSpamming then
        stopSpam()
    else
        startSpam()
    end
end)

floatingButton.MouseButton1Click:Connect(function()
    floatingButton.Visible = false
    mainFrame.Visible = true
end)

closeButton.MouseButton1Click:Connect(function()
    isSpamming = false
    screenGui:Destroy()
end)

-- Hover effects
local function addHoverEffect(button, hoverColor, normalColor)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = hoverColor}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = normalColor}):Play()
    end)
end

addHoverEffect(actionButton, Color3.fromRGB(90, 150, 255), Color3.fromRGB(70, 130, 255))
addHoverEffect(closeButton, Color3.fromRGB(255, 70, 70), Color3.fromRGB(220, 50, 50))
addHoverEffect(floatingButton, Color3.fromRGB(90, 150, 255), Color3.fromRGB(70, 130, 255))

-- Initial log
addLog("—————————————————————————", Color3.fromRGB(70, 130, 255))
addLog("        S I E X T H E R     ", Color3.fromRGB(70, 130, 255))
addLog("—————————————————————————", Color3.fromRGB(70, 130, 255))
addLog("Klik SCAN untuk memulai scanning backdoor...", Color3.fromRGB(150, 150, 150))