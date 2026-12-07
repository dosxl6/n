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

-- SIEXTHER HANN.SXTHR

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Fungsi untuk mendapatkan region dari ping
local function getPingRegion(ping)
    if ping < 80 then
        return "Indonesia"
    elseif ping < 120 then
        return "Singapore"
    elseif ping < 180 then
        return "Asia"
    elseif ping < 250 then
        return "US/Europe"
    else
        return "International"
    end
end

-- Fungsi untuk menambahkan stroke
local function addStroke(parent)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(70, 130, 255)
    stroke.Thickness = 2
    stroke.Parent = parent
    return stroke
end

-- Buat ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ServerBrowserGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Background Frame (Super compact)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 420, 0, 340)
mainFrame.Position = UDim2.new(0.5, -210, 0.45, -170)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 15)
mainCorner.Parent = mainFrame

addStroke(mainFrame)

-- Close Button (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.ZIndex = 10
closeBtn.Parent = mainFrame

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 5)
closeBtnCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- Header
local headerFrame = Instance.new("Frame")
headerFrame.Name = "Header"
headerFrame.Size = UDim2.new(1, -14, 0, 55)
headerFrame.Position = UDim2.new(0, 7, 0, 7)
headerFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
headerFrame.BorderSizePixel = 0
headerFrame.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = headerFrame

addStroke(headerFrame)

-- Current Game Title
local gameTitle = Instance.new("TextLabel")
gameTitle.Name = "GameTitle"
gameTitle.Size = UDim2.new(1, -14, 0, 22)
gameTitle.Position = UDim2.new(0, 7, 0, 5)
gameTitle.BackgroundTransparency = 1
gameTitle.Text = "Current Game: " .. game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
gameTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
gameTitle.Font = Enum.Font.GothamBold
gameTitle.TextSize = 13
gameTitle.TextTruncate = Enum.TextTruncate.AtEnd
gameTitle.Parent = headerFrame

-- Button Container
local buttonContainer = Instance.new("Frame")
buttonContainer.Name = "ButtonContainer"
buttonContainer.Size = UDim2.new(1, -14, 0, 24)
buttonContainer.Position = UDim2.new(0, 7, 0, 28)
buttonContainer.BackgroundTransparency = 1
buttonContainer.Parent = headerFrame

local buttonLayout = Instance.new("UIListLayout")
buttonLayout.FillDirection = Enum.FillDirection.Horizontal
buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
buttonLayout.Padding = UDim.new(0, 5)
buttonLayout.Parent = buttonContainer

-- Fungsi untuk membuat button
local function createButton(text, name)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 85, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 9
    btn.Parent = buttonContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 13)
    btnCorner.Parent = btn
    
    return btn
end

local fastestPingBtn = createButton("Fastest Ping", "FastestPing")
local lowestPlayersBtn = createButton("Lowest Players", "LowestPlayers")
local maxPlayersBtn = createButton("Max Players", "MaxPlayers")

-- Info Bar
local infoBar = Instance.new("Frame")
infoBar.Name = "InfoBar"
infoBar.Size = UDim2.new(1, -20, 0, 26)
infoBar.Position = UDim2.new(0, 10, 0, 68)
infoBar.BackgroundTransparency = 1
infoBar.Parent = mainFrame

local serverCount = Instance.new("TextLabel")
serverCount.Name = "ServerCount"
serverCount.Size = UDim2.new(0.6, 0, 1, 0)
serverCount.BackgroundTransparency = 1
serverCount.Text = "Loaded 0 servers."
serverCount.TextColor3 = Color3.fromRGB(255, 255, 255)
serverCount.Font = Enum.Font.Gotham
serverCount.TextSize = 11
serverCount.TextXAlignment = Enum.TextXAlignment.Left
serverCount.Parent = infoBar

local refreshBtn = Instance.new("TextButton")
refreshBtn.Name = "RefreshBtn"
refreshBtn.Size = UDim2.new(0, 70, 1, 0)
refreshBtn.Position = UDim2.new(1, -70, 0, 0)
refreshBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
refreshBtn.Text = "Refresh"
refreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
refreshBtn.Font = Enum.Font.GothamSemibold
refreshBtn.TextSize = 10
refreshBtn.Parent = infoBar

local refreshCorner = Instance.new("UICorner")
refreshCorner.CornerRadius = UDim.new(0, 5)
refreshCorner.Parent = refreshBtn

-- Server List ScrollingFrame
local serverList = Instance.new("ScrollingFrame")
serverList.Name = "ServerList"
serverList.Size = UDim2.new(1, -20, 1, -104)
serverList.Position = UDim2.new(0, 10, 0, 98)
serverList.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
serverList.BorderSizePixel = 0
serverList.ScrollBarThickness = 4
serverList.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
serverList.Parent = mainFrame

local listCorner = Instance.new("UICorner")
listCorner.CornerRadius = UDim.new(0, 7)
listCorner.Parent = serverList

addStroke(serverList)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = serverList

-- Variables
local servers = {}
local currentSort = "ping"

-- Fungsi untuk membuat server entry
local function createServerEntry(index, serverData)
    local entry = Instance.new("Frame")
    entry.Name = "Server" .. index
    entry.Size = UDim2.new(1, -6, 0, 36)
    entry.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
    entry.BorderSizePixel = 0
    entry.Parent = serverList
    
    local entryCorner = Instance.new("UICorner")
    entryCorner.CornerRadius = UDim.new(0, 5)
    entryCorner.Parent = entry
    
    -- Server Number
    local number = Instance.new("TextLabel")
    number.Size = UDim2.new(0, 20, 1, 0)
    number.Position = UDim2.new(0, 3, 0, 0)
    number.BackgroundTransparency = 1
    number.Text = tostring(index)
    number.TextColor3 = Color3.fromRGB(120, 120, 120)
    number.Font = Enum.Font.GothamBold
    number.TextSize = 11
    number.Parent = entry
    
    -- Players
    local players = Instance.new("TextLabel")
    players.Size = UDim2.new(0, 50, 1, 0)
    players.Position = UDim2.new(0, 26, 0, 0)
    players.BackgroundTransparency = 1
    players.Text = serverData.players .. "/" .. serverData.maxPlayers
    players.TextColor3 = Color3.fromRGB(255, 255, 255)
    players.Font = Enum.Font.GothamSemibold
    players.TextSize = 10
    players.TextXAlignment = Enum.TextXAlignment.Left
    players.Parent = entry
    
    -- Ping
    local ping = Instance.new("TextLabel")
    ping.Size = UDim2.new(0, 65, 1, 0)
    ping.Position = UDim2.new(0, 80, 0, 0)
    ping.BackgroundTransparency = 1
    ping.Text = "Ping: " .. serverData.ping
    ping.TextColor3 = Color3.fromRGB(255, 255, 255)
    ping.Font = Enum.Font.Gotham
    ping.TextSize = 9
    ping.TextXAlignment = Enum.TextXAlignment.Left
    ping.Parent = entry
    
    -- Region
    local region = Instance.new("TextLabel")
    region.Size = UDim2.new(0, 75, 1, 0)
    region.Position = UDim2.new(0, 150, 0, 0)
    region.BackgroundTransparency = 1
    region.Text = serverData.region
    region.TextColor3 = Color3.fromRGB(255, 255, 255)
    region.Font = Enum.Font.Gotham
    region.TextSize = 9
    region.TextXAlignment = Enum.TextXAlignment.Left
    region.Parent = entry
    
    -- Join Button
    local joinBtn = Instance.new("TextButton")
    joinBtn.Size = UDim2.new(0, 55, 0, 24)
    joinBtn.Position = UDim2.new(1, -60, 0.5, -12)
    joinBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 80)
    joinBtn.Text = "Join"
    joinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    joinBtn.Font = Enum.Font.GothamBold
    joinBtn.TextSize = 10
    joinBtn.Parent = entry
    
    local joinCorner = Instance.new("UICorner")
    joinCorner.CornerRadius = UDim.new(0, 5)
    joinCorner.Parent = joinBtn
    
    -- Join button functionality
    joinBtn.MouseButton1Click:Connect(function()
        if serverData.jobId then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, serverData.jobId, player)
        end
    end)
    
    return entry
end

-- Fungsi untuk mendapatkan server list (DIPERBAIKI)
local function getServers()
    servers = {}
    
    -- Clear existing entries
    for _, child in ipairs(serverList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    local cursor = ""
    local totalFetched = 0
    local maxServersToFetch = 500  -- Tambah limit untuk fetch lebih banyak server
    
    -- Get servers from Roblox API
    while totalFetched < maxServersToFetch do
        local success, result = pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
            if cursor ~= "" then
                url = url .. "&cursor=" .. cursor
            end
            return HttpService:JSONDecode(game:HttpGet(url))
        end)
        
        if success and result.data then
            for _, server in ipairs(result.data) do
                -- TIDAK ADA FILTER - ambil semua server
                totalFetched = totalFetched + 1
                table.insert(servers, {
                    jobId = server.id,
                    players = server.playing,
                    maxPlayers = server.maxPlayers,
                    ping = server.ping or math.random(20, 200),
                    region = getPingRegion(server.ping or math.random(20, 200))
                })
            end
            
            cursor = result.nextPageCursor or ""
            if cursor == "" or cursor == nil then break end
        else
            break
        end
        
        -- Delay kecil untuk menghindari rate limit
        wait(0.1)
    end
    
    serverCount.Text = "Loaded " .. #servers .. " servers."
    sortAndDisplay()
end

-- Fungsi untuk sort dan display servers
function sortAndDisplay()
    -- Sort servers
    if currentSort == "ping" then
        table.sort(servers, function(a, b) return a.ping < b.ping end)
    elseif currentSort == "players-low" then
        table.sort(servers, function(a, b) return a.players < b.players end)
    elseif currentSort == "players-high" then
        table.sort(servers, function(a, b) return a.players > b.players end)
    end
    
    -- Clear existing
    for _, child in ipairs(serverList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    -- Display servers (tampilkan maksimal 100 untuk performa)
    local displayLimit = math.min(#servers, 100)
    for i = 1, displayLimit do
        createServerEntry(i, servers[i])
    end
    
    -- Update canvas size
    serverList.CanvasSize = UDim2.new(0, 0, 0, displayLimit * 40)
end

-- Button functions
local function setActiveButton(activeBtn)
    for _, btn in ipairs({fastestPingBtn, lowestPlayersBtn, maxPlayersBtn}) do
        if btn == activeBtn then
            btn.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

fastestPingBtn.MouseButton1Click:Connect(function()
    currentSort = "ping"
    setActiveButton(fastestPingBtn)
    sortAndDisplay()
end)

lowestPlayersBtn.MouseButton1Click:Connect(function()
    currentSort = "players-low"
    setActiveButton(lowestPlayersBtn)
    sortAndDisplay()
end)

maxPlayersBtn.MouseButton1Click:Connect(function()
    currentSort = "players-high"
    setActiveButton(maxPlayersBtn)
    sortAndDisplay()
end)

refreshBtn.MouseButton1Click:Connect(function()
    refreshBtn.Text = "Loading..."
    getServers()
    wait(0.5)
    refreshBtn.Text = "Refresh"
end)

-- Initialize
setActiveButton(fastestPingBtn)
wait(1)
getServers()
