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
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

loadstring(game:HttpGet("https://raw.githubusercontent.com/dosxl6/n/refs/heads/main/han.lua"))()

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SIEXTHERDOPE"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999 
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 115)
mainFrame.Position = UDim2.new(0.8, -100, 0.5, -57.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 44, 68)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(70, 130, 255)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Title
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -30, 0, 20)
title.Position = UDim2.new(0, 8, 0, 5)
title.BackgroundTransparency = 1
title.Text = "SIEXTHER COPYHAT"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 11
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

-- Button Close (X)
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 18, 0, 18)
closeButton.Position = UDim2.new(1, -23, 0, 6)
closeButton.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 70, 70)
closeButton.TextSize = 11
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeButton

-- Fungsi Close
closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- Hover Effect Close Button
closeButton.MouseEnter:Connect(function()
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

closeButton.MouseLeave:Connect(function()
    closeButton.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
    closeButton.TextColor3 = Color3.fromRGB(255, 70, 70)
end)

-- Container untuk Grid Compact
local gridContainer = Instance.new("Frame")
gridContainer.Name = "GridContainer"
gridContainer.Size = UDim2.new(1, -16, 1, -33)
gridContainer.Position = UDim2.new(0, 8, 0, 28)
gridContainer.BackgroundTransparency = 1
gridContainer.Parent = mainFrame

-- Data Button dengan Hat IDs
local buttonData = {
    {name = "COPYHAT 1", row = 1, col = 1, hatID = "hat 127226449989167"},
    {name = "COPYHAT 2", row = 1, col = 2, hatID = "hat 96655874457685"},
    {name = "COPYHAT 3", row = 1, col = 3, hatID = "hat 123402086843885"},
    {name = "COPYHAT 4", row = 2, col = 1, hatID = "hat 78300682916056"},
    {name = "COPYHAT 5", row = 2, col = 2, hatID = "hat 86276701020724"},
    {name = "COPYHAT 6", row = 2, col = 3, hatID = "hat 135683585167755"}
}

local cellWidth = 57
local cellHeight = 40
local spacing = 5

-- Membuat Button Papan
for i, data in ipairs(buttonData) do
    local button = Instance.new("TextButton")
    button.Name = "Button" .. i
    button.Size = UDim2.new(0, cellWidth, 0, cellHeight)
    button.Position = UDim2.new(0, (data.col - 1) * (cellWidth + spacing), 0, (data.row - 1) * (cellHeight + spacing))
    button.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
    button.Text = data.name
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 9
    button.Font = Enum.Font.GothamBold
    button.TextWrapped = true
    button.Parent = gridContainer
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 6)
    buttonCorner.Parent = button
    
    -- Tambahkan UIStroke untuk setiap button
    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(40, 40, 45)
    buttonStroke.Thickness = 1
    buttonStroke.Transparency = 0.5
    buttonStroke.Parent = button
    
    -- Click Effect dengan Fungsi Copy Hat ID
    button.MouseButton1Click:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        buttonStroke.Color = Color3.fromRGB(70, 130, 255)
        buttonStroke.Thickness = 2
        buttonStroke.Transparency = 0
        
        -- Copy Hat ID to clipboard
        if setclipboard then
            setclipboard(data.hatID)
            getgenv().Notify({
                Title = "BERHASIL", 
                Content = data.name .. " TELAH DICOPY KE CLIPBOARD",
                Duration = 2
            })
        else
            getgenv().Notify({
                Title = "TERJADI KESALAHAN", 
                Content = "EXECUTOR TIDAK SUPPORT CLIPBOARD",
                Duration = 3
            })
        end
        
        wait(0.15)
        
        button.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        buttonStroke.Color = Color3.fromRGB(40, 40, 45)
        buttonStroke.Thickness = 1
        buttonStroke.Transparency = 0.5
    end)
    
    -- Hover Effect
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
        button.TextColor3 = Color3.fromRGB(70, 130, 255)
        buttonStroke.Transparency = 0
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        buttonStroke.Color = Color3.fromRGB(40, 40, 45)
        buttonStroke.Transparency = 0.5
    end)
end