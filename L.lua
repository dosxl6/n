local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Re-execute: matikan instance lama biar tidak bentrok pose/loop
local genEnv = (type(getgenv) == "function" and getgenv()) or _G
genEnv.__SX_KIMOCHI_GEN = (genEnv.__SX_KIMOCHI_GEN or 0) + 1
local myGen = genEnv.__SX_KIMOCHI_GEN
for _, oldGui in ipairs(playerGui:GetChildren()) do
    if oldGui.Name == "SIEXTHERHANN" then
        oldGui:Destroy()
    end
end
pcall(function() RunService:UnbindFromRenderStep("SIEXTHERMirrorPose") end)
pcall(function() RunService:UnbindFromRenderStep("SIEXTHERCarryPose") end)

-- Variables
local autoHeadsitEnabled = false
local autoHeadsitConnection = nil
local godModeConnection = nil
local movementConnection = nil
local currentTarget = nil
local selectedPlayer = nil
local currentAnimation = nil
local currentMode = 1 -- 1=KIMOCHI 2=RODOK 3=FOLLOW 4=CARRY 5=TEMPEL 6=SERET
-- Troll mode state (dari SIEXTHER TROLL, logic sama persis)
local following = false
local targetPlayer = nil
local trollConnection = nil
local followMode = "default"
local onTargetSelected = nil

-- Warna terpilih: primary solid. Sengaja bukan persis 70,130,255 karena
-- warna itu di-wash putih sama tema glass (tombol terpilih jadi blank).
local SELECTED_COLOR = Color3.fromRGB(66, 126, 252)
-- Merah MATIKAN: deep rose glassy, bukan merah neon flat
local STOP_COLOR = Color3.fromRGB(176, 42, 68)
local STOP_HOVER = Color3.fromRGB(198, 56, 84)
local ROSE_TEXT = Color3.fromRGB(238, 104, 128)

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SIEXTHERHANN"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 240, 0, 370)
mainFrame.Position = UDim2.new(0.5, -120, 0.5, -185)
mainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
mainFrame.BackgroundTransparency = 0
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Add rounded corners
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

-- Add Blue Stroke to Main Frame
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(70, 130, 255)
mainStroke.Thickness = 2
mainStroke.Transparency = 0
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mainStroke.Parent = mainFrame

-- Create Top Bar
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
topBar.BackgroundTransparency = 0
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topBarCorner = Instance.new("UICorner")
topBarCorner.CornerRadius = UDim.new(0, 12)
topBarCorner.Parent = topBar

-- Fix bottom corners of topBar
local topBarFix = Instance.new("Frame")
topBarFix.Size = UDim2.new(1, 0, 0, 12)
topBarFix.Position = UDim2.new(0, 0, 1, -12)
topBarFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
topBarFix.BackgroundTransparency = 0
topBarFix.BorderSizePixel = 0
topBarFix.Parent = topBar

-- Title
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "SIEXTHER TROLL"
title.TextColor3 = Color3.fromRGB(70, 130, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

-- Minimize Button
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeBtn"
minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
minimizeBtn.Position = UDim2.new(1, -58, 0.5, -13)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
minimizeBtn.Text = "–"
minimizeBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
minimizeBtn.TextSize = 18
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = topBar

local minimizeBtnCorner = Instance.new("UICorner")
minimizeBtnCorner.CornerRadius = UDim.new(0, 6)
minimizeBtnCorner.Parent = minimizeBtn

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -28, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
closeBtn.Text = "X"
closeBtn.TextColor3 = ROSE_TEXT
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = topBar

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 6)
closeBtnCorner.Parent = closeBtn

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 1, -48)
contentFrame.Position = UDim2.new(0, 10, 0, 43)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Search Box
local searchBox = Instance.new("TextBox")
searchBox.Name = "SearchBox"
searchBox.Size = UDim2.new(1, 0, 0, 30)
searchBox.Position = UDim2.new(0, 0, 0, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
searchBox.BackgroundTransparency = 0
searchBox.BorderSizePixel = 0
searchBox.PlaceholderText = "Search Player..."
searchBox.PlaceholderColor3 = Color3.fromRGB(176, 189, 211)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(180, 191, 210)
searchBox.TextSize = 11
searchBox.Font = Enum.Font.Gotham
searchBox.ClearTextOnFocus = false
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.Parent = contentFrame

local searchBoxCorner = Instance.new("UICorner")
searchBoxCorner.CornerRadius = UDim.new(0, 6)
searchBoxCorner.Parent = searchBox

local searchBoxPadding = Instance.new("UIPadding")
searchBoxPadding.PaddingLeft = UDim.new(0, 8)
searchBoxPadding.PaddingRight = UDim.new(0, 8)
searchBoxPadding.Parent = searchBox

-- Player Count Label
local playerCountLabel = Instance.new("TextLabel")
playerCountLabel.Name = "PlayerCountLabel"
playerCountLabel.Size = UDim2.new(1, 0, 0, 14)
playerCountLabel.Position = UDim2.new(0, 0, 0, 34)
playerCountLabel.BackgroundTransparency = 1
playerCountLabel.Text = "PLAYERS: 0"
playerCountLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
playerCountLabel.TextSize = 9
playerCountLabel.Font = Enum.Font.Gotham
playerCountLabel.TextXAlignment = Enum.TextXAlignment.Left
playerCountLabel.Parent = contentFrame

-- Player List ScrollFrame
local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Name = "PlayerListFrame"
playerListFrame.Size = UDim2.new(1, 0, 0, 95)
playerListFrame.Position = UDim2.new(0, 0, 0, 50)
playerListFrame.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
playerListFrame.BackgroundTransparency = 0
playerListFrame.BorderSizePixel = 0
playerListFrame.ScrollBarThickness = 3
playerListFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
playerListFrame.Parent = contentFrame

local playerListCorner = Instance.new("UICorner")
playerListCorner.CornerRadius = UDim.new(0, 6)
playerListCorner.Parent = playerListFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.SortOrder = Enum.SortOrder.Name
listLayout.Parent = playerListFrame

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 3)
listPadding.PaddingBottom = UDim.new(0, 3)
listPadding.PaddingLeft = UDim.new(0, 3)
listPadding.PaddingRight = UDim.new(0, 3)
listPadding.Parent = playerListFrame

-- Mode Selection Frame (KIMOCHI/RODOK + mode TROLL: FOLLOW/CARRY/TEMPEL/SERET/ORBIT)
local modeDefs = {
    {label = "KIMOCHI", info = "Kimochi"},
    {label = "RODOK", info = "Rodok"},
    {label = "FOLLOW", info = "Follow", follow = "default"},
    {label = "CARRY", info = "Carry", follow = "carry"},
    {label = "STICK", info = "Stick", follow = "attach"},
    {label = "DRAG", info = "Drag", follow = "drag"},
    {label = "ORBIT", info = "Orbit", follow = "orbit"},
    {label = "CARPET", info = "Carpet", follow = "karpet"},
    {label = "ECHO", info = "Echo", follow = "echo"},
    {label = "MIRROR", info = "Mirror", follow = "bayangan"},
    {label = "SHOULDER", info = "Shoulder", follow = "pundak"},
    {label = "CRAWL", info = "Crawl", follow = "ngesot"},
}

local modeFrame = Instance.new("Frame")
modeFrame.Name = "ModeFrame"
modeFrame.Size = UDim2.new(1, 0, 0, 100)
modeFrame.Position = UDim2.new(0, 0, 0, 153)
modeFrame.BackgroundTransparency = 1
modeFrame.Parent = contentFrame

local modeButtons = {}
for i, def in ipairs(modeDefs) do
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)

    local btn = Instance.new("TextButton")
    btn.Name = "Mode" .. i .. "Btn"
    btn.Size = UDim2.new(0.25, -4.5, 0, 30)
    btn.Position = UDim2.new(col * 0.25, col * 1.5, 0, row * 35)
    btn.BackgroundColor3 = (i == 1) and SELECTED_COLOR or Color3.fromRGB(219, 232, 255)
    btn.Text = def.label
    btn.TextColor3 = (i == 1) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 191, 210)
    btn.TextSize = 8
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = modeFrame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    modeButtons[i] = btn
end

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleBtn"
toggleBtn.Size = UDim2.new(1, 0, 0, 38)
toggleBtn.Position = UDim2.new(0, 0, 0, 261)
toggleBtn.BackgroundColor3 = SELECTED_COLOR
toggleBtn.BackgroundTransparency = 0.08
toggleBtn.Text = "ACTIVATE"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 13
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BorderSizePixel = 0
toggleBtn.Parent = contentFrame

local toggleBtnCorner = Instance.new("UICorner")
toggleBtnCorner.CornerRadius = UDim.new(0, 7)
toggleBtnCorner.Parent = toggleBtn

local toggleSheen = Instance.new("UIGradient")
toggleSheen.Name = "ToggleSheen"
toggleSheen.Rotation = 90
toggleSheen.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 202, 232))
})
toggleSheen.Parent = toggleBtn

-- Info Label
local infoLabel = Instance.new("TextLabel")
infoLabel.Name = "InfoLabel"
infoLabel.Size = UDim2.new(1, 0, 0, 16)
infoLabel.Position = UDim2.new(0, 0, 1, -16)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Select a player to target!"
infoLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
infoLabel.TextSize = 10
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextWrapped = true
infoLabel.Parent = contentFrame

-- Minimized Button (Fire)
local fireBtn = Instance.new("TextButton")
fireBtn.Name = "FireBtn"
fireBtn.Size = UDim2.new(0, 41, 0, 41)
fireBtn.Position = UDim2.new(1, -70, 0.5, -22)
fireBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
fireBtn.Text = "SX"
fireBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
fireBtn.TextSize = 25
fireBtn.Font = Enum.Font.GothamBold
fireBtn.BorderSizePixel = 0
fireBtn.Visible = false
fireBtn.Active = true
fireBtn.Draggable = true
fireBtn.Parent = screenGui

-- Gradient Animation untuk Minimized Button
local MinimizedGradient = Instance.new("UIGradient")
MinimizedGradient.Parent = fireBtn
MinimizedGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(70, 130, 255)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(70, 130, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
MinimizedGradient.Offset = Vector2.new(-1, 0)

task.spawn(function()
    while fireBtn and fireBtn.Parent do
        TweenService:Create(MinimizedGradient, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Offset = Vector2.new(1, 0)
        }):Play()
        task.wait(2)
        
        TweenService:Create(MinimizedGradient, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Offset = Vector2.new(-1, 0)
        }):Play()
        task.wait(2)
    end
end)

local fireBtnCorner = Instance.new("UICorner")
fireBtnCorner.CornerRadius = UDim.new(0, 12)
fireBtnCorner.Parent = fireBtn

-- God Mode Function
local function enableGodMode()
    if godModeConnection then
        godModeConnection:Disconnect()
    end
    
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if char and char:FindFirstChild("Humanoid") then
            local humanoid = char.Humanoid
            
            if humanoid.Health < humanoid.MaxHealth then
                humanoid.Health = humanoid.MaxHealth
            end
            
            humanoid.MaxHealth = math.huge
            humanoid.Health = math.huge
        end
    end)
end

local function disableGodMode()
    if godModeConnection then
        godModeConnection:Disconnect()
        godModeConnection = nil
    end
    
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        local humanoid = char.Humanoid
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
end

-- Load and play animation
local function loadAnimation()
    local char = player.Character
    if not char then return end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    if currentAnimation then
        currentAnimation:Stop()
        currentAnimation = nil
    end
    
    local animation = Instance.new("Animation")
    animation.AnimationId = "rbxassetid://698251653"
    
    currentAnimation = humanoid:LoadAnimation(animation)
    currentAnimation.Looped = false
    currentAnimation:Play()
    currentAnimation.TimePosition = 0.58
    currentAnimation:AdjustSpeed(0.4)
    
    task.spawn(function()
        while currentAnimation and currentAnimation.IsPlaying and autoHeadsitEnabled do
            if currentAnimation.TimePosition >= 0.63 then
                currentAnimation.TimePosition = 0.58
            end
            task.wait()
        end
    end)
end

-- Fungsi animasi maju mundur untuk Mode 1 (Sit)
local function startForwardBackwardMovement()
    if movementConnection then
        movementConnection:Disconnect()
    end
    
    local movementSpeed = 15
    local movementDistance = 0.3
    local time = 0
    
    movementConnection = RunService.Heartbeat:Connect(function(deltaTime)
        time = time + deltaTime * movementSpeed
        
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            return
        end
        
        if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("Head") then
            local targetHead = selectedPlayer.Character.Head
            local targetHRP = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
            
            if targetHRP then
                local targetLook = targetHRP.CFrame.LookVector
                local headPosition = targetHead.CFrame.Position
                
                -- Tambahkan offset maju mundur menggunakan sin wave
                local forwardBackwardOffset = math.sin(time) * movementDistance
                
                local offsetPosition = headPosition + Vector3.new(0, 0.4, 0) - (targetLook * (-1.8 + forwardBackwardOffset))
                local oppositeLook = -targetLook
                
                char.HumanoidRootPart.CFrame = CFrame.new(
                    offsetPosition,
                    offsetPosition + oppositeLook
                )
            end
        end
    end)
end

-- Fungsi untuk Mode 2 (Stand Behind) dengan speed 35
local function startStandBehindMovement()
    if movementConnection then
        movementConnection:Disconnect()
    end
    
    local movementSpeed = 25
    local movementDistance = 0.3
    local time = 0
    
    movementConnection = RunService.Heartbeat:Connect(function(deltaTime)
        time = time + deltaTime * movementSpeed
        
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            return
        end
        
        if selectedPlayer and selectedPlayer.Character then
            local targetHRP = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
            
            if targetHRP then
                local targetLook = targetHRP.CFrame.LookVector
                local targetPosition = targetHRP.CFrame.Position
                
                -- Tambahkan offset maju mundur menggunakan sin wave
                local forwardBackwardOffset = math.sin(time) * movementDistance
                
                -- Posisi di belakang target dengan jarak 2 studs + animasi maju mundur
                local offsetPosition = targetPosition - (targetLook * (1 + forwardBackwardOffset))
                
                -- Menghadap ke arah yang sama dengan target
                char.HumanoidRootPart.CFrame = CFrame.new(
                    offsetPosition,
                    offsetPosition + targetLook
                )
            end
        end
    end)
end

local function stopForwardBackwardMovement()
    if movementConnection then
        movementConnection:Disconnect()
        movementConnection = nil
    end
end

-- Functions
local function updatePlayerList(searchText)
    searchText = searchText or ""
    searchText = searchText:lower()
    
    for _, child in pairs(playerListFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    local playerCount = 0
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local displayName = otherPlayer.DisplayName:lower()
            local userName = otherPlayer.Name:lower()
            
            if searchText == "" or displayName:find(searchText, 1, true) or userName:find(searchText, 1, true) then
                playerCount = playerCount + 1
                
                local playerBtn = Instance.new("TextButton")
                playerBtn.Name = otherPlayer.Name
                playerBtn.Size = UDim2.new(1, -6, 0, 36)
                playerBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
                playerBtn.BackgroundTransparency = 0
                playerBtn.BorderSizePixel = 0
                playerBtn.Text = ""
                playerBtn.AutoButtonColor = false
                playerBtn.Parent = playerListFrame
                
                local playerBtnCorner = Instance.new("UICorner")
                playerBtnCorner.CornerRadius = UDim.new(0, 5)
                playerBtnCorner.Parent = playerBtn
                
                -- Avatar Image
                local avatarImg = Instance.new("ImageLabel")
                avatarImg.Name = "Avatar"
                avatarImg.Size = UDim2.new(0, 28, 0, 28)
                avatarImg.Position = UDim2.new(0, 4, 0.5, -14)
                avatarImg.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
                avatarImg.BorderSizePixel = 0
                avatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. otherPlayer.UserId .. "&w=48&h=48"
                avatarImg.Parent = playerBtn
                
                local avatarCorner = Instance.new("UICorner")
                avatarCorner.CornerRadius = UDim.new(0, 14)
                avatarCorner.Parent = avatarImg
                
                -- Display Name
                local displayNameLabel = Instance.new("TextLabel")
                displayNameLabel.Size = UDim2.new(1, -42, 0, 14)
                displayNameLabel.Position = UDim2.new(0, 36, 0, 4)
                displayNameLabel.BackgroundTransparency = 1
                displayNameLabel.Text = otherPlayer.DisplayName
                displayNameLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
                displayNameLabel.TextSize = 11
                displayNameLabel.Font = Enum.Font.GothamBold
                displayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
                displayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
                displayNameLabel.Parent = playerBtn
                
                -- Username
                local userNameLabel = Instance.new("TextLabel")
                userNameLabel.Size = UDim2.new(1, -42, 0, 11)
                userNameLabel.Position = UDim2.new(0, 36, 0, 18)
                userNameLabel.BackgroundTransparency = 1
                userNameLabel.Text = "@" .. otherPlayer.Name
                userNameLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
                userNameLabel.TextSize = 9
                userNameLabel.Font = Enum.Font.Gotham
                userNameLabel.TextXAlignment = Enum.TextXAlignment.Left
                userNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
                userNameLabel.Parent = playerBtn
                
                playerBtn.MouseButton1Click:Connect(function()
                    selectedPlayer = otherPlayer
                    
                    for _, btn in pairs(playerListFrame:GetChildren()) do
                        if btn:IsA("TextButton") then
                            btn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
                        end
                    end
                    
                    playerBtn.BackgroundColor3 = SELECTED_COLOR
                    infoLabel.Text = "Selected: " .. otherPlayer.DisplayName
                    if onTargetSelected then
                        onTargetSelected(otherPlayer)
                    end
                end)
                
            end
        end
    end
    
    playerCountLabel.Text = "Players: " .. playerCount
    playerListFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 6)
end

local function startHeadsit()
    if autoHeadsitConnection then
        autoHeadsitConnection:Disconnect()
    end
    
    if not selectedPlayer then
        infoLabel.Text = "Please select a target first!"
        return
    end
    
    enableGodMode()
    
    if currentMode == 1 then
        -- Mode 1: Sit
        loadAnimation()
        startForwardBackwardMovement()
        
        autoHeadsitConnection = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                return
            end
            
            if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("Head") then
                currentTarget = selectedPlayer.Name
                
                if char:FindFirstChild("Humanoid") then
                    char.Humanoid.Sit = true
                end
            else
                infoLabel.Text = "Target player not found!"
                infoLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
            end
        end)
    elseif currentMode == 2 then
        -- Mode 2: Stand Behind dengan animasi
        loadAnimation()  -- Tetap pakai animasi
        startStandBehindMovement()  -- Pakai movement maju mundur dengan speed 35
        
        autoHeadsitConnection = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                return
            end
            
            if selectedPlayer and selectedPlayer.Character then
                currentTarget = selectedPlayer.Name
                
                -- Tidak set Sit = true, biarkan berdiri
                if char:FindFirstChild("Humanoid") then
                    char.Humanoid.Sit = false
                end
            else
                infoLabel.Text = "Target player not found!"
                infoLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
            end
        end)
    end
end

local function stopHeadsit()
    if autoHeadsitConnection then
        autoHeadsitConnection:Disconnect()
        autoHeadsitConnection = nil
    end
    
    stopForwardBackwardMovement()
    
    if currentAnimation then
        currentAnimation:Stop()
        currentAnimation = nil
    end
    
    disableGodMode()
    
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.Sit = false
        char.Humanoid.PlatformStand = false
    end
    
    currentTarget = nil
end

-- ===== TROLL modes =====
-- FOLLOW: terkunci random 6/8/9 studs di belakang target + pose target dicermin persis
-- tiap frame jadi jalan/lari/lompat/dance sinkron, walau rig R6 <-> R15.
-- CARRY: pose piggyback prosedural (kaki melingkar pinggang, tangan ke bahu).
-- TEMPEL/SERET: logic asli tidak diubah.
local mirrorPairs = nil
local mirrorMyChar = nil
local mirrorTargetChar = nil
local mirrorConn = nil
local orbitConn = nil
local karpetConn = nil
local newConn = nil
local orbitAngle = 0
local orbitRadius = 5
local orbitPhase = 0
local carryJoints = nil
local carryCharacter = nil
local carryConn = nil
local carryPhase = 0
local animateDisabledFor = nil
local lastTrollMode = nil
local followDistance = 6 -- dipilih random 6/8/9 tiap masuk mode FOLLOW

local function disableAnimate(char)
    if animateDisabledFor == char then return end
    if animateDisabledFor and animateDisabledFor.Parent then
        local old = animateDisabledFor:FindFirstChild("Animate")
        if old and old:IsA("LocalScript") then old.Disabled = false end
    end
    local animate = char:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then
        animate.Disabled = true
        animateDisabledFor = char
    end
end

local function stopOwnTracks(myHumanoid)
    local animator = myHumanoid:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        track:Stop(0.1)
    end
end

local function cleanupTrollAnim()
    if carryConn then
        carryConn:Disconnect()
        carryConn = nil
    end
    if mirrorConn then
        mirrorConn:Disconnect()
        mirrorConn = nil
    end
    if orbitConn then
        orbitConn:Disconnect()
        orbitConn = nil
    end
    if karpetConn then
        karpetConn:Disconnect()
        karpetConn = nil
    end
    if newConn then
        newConn:Disconnect()
        newConn = nil
    end
    if mirrorPairs then
        for _, pair in ipairs(mirrorPairs) do
            if pair.joint.Parent then
                pair.joint.Transform = CFrame.new()
            end
        end
    end
    mirrorPairs = nil
    mirrorMyChar = nil
    mirrorTargetChar = nil
    if carryJoints then
        for _, joint in pairs(carryJoints) do
            if joint.Parent then
                joint.Transform = CFrame.new()
            end
        end
    end
    carryJoints = nil
    carryCharacter = nil
    if animateDisabledFor and animateDisabledFor.Parent then
        local animate = animateDisabledFor:FindFirstChild("Animate")
        if animate and animate:IsA("LocalScript") then
            animate.Disabled = false
        end
    end
    animateDisabledFor = nil
end

-- Pose joint ke orientasi dunia yang diinginkan (relatif root), rig-agnostic:
-- Transform dihitung dari C0/C1 joint, jadi benar di R6 maupun R15.
local function jointParts(joint)
    if joint:IsA("Motor6D") then
        return joint.Part0, joint.Part1, joint.C0, joint.C1
    elseif joint:IsA("AnimationConstraint") then
        local a0, a1 = joint.Attachment0, joint.Attachment1
        if a0 and a1 then
            return a0.Parent, a1.Parent, a0.CFrame, a1.CFrame
        end
    end
    return nil
end

local function poseJoint(joint, rootCFrame, desiredRelRot)
    if not joint then return end
    local part0, _, c0, c1 = jointParts(joint)
    if not part0 or not c0 or not c1 then return end
    local desiredRot = rootCFrame.Rotation * desiredRelRot
    joint.Transform = c0.Rotation:Inverse()
        * part0.CFrame.Rotation:Inverse()
        * desiredRot
        * c1.Rotation
end

local function buildMirrorPairs(myChar, targetChar)
    local ownJointByPart = {}
    for _, inst in ipairs(myChar:GetDescendants()) do
        if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
            local _, part1 = jointParts(inst)
            if part1 and not ownJointByPart[part1.Name] then
                ownJointByPart[part1.Name] = inst
            end
        end
    end
    local function targetPart(...)
        for _, name in ipairs({...}) do
            local part = targetChar:FindFirstChild(name)
            if part then return part end
        end
        return nil
    end
    -- {part sendiri, part target (R15, R6), part ujung untuk arah limb R6}
    local defs = {
        {"LowerTorso", "LowerTorso", "Torso"},
        {"UpperTorso", "UpperTorso", "Torso"},
        {"Torso", "UpperTorso", "Torso"},
        {"Head", "Head", "Head"},
        {"RightUpperArm", "RightUpperArm", "Right Arm"},
        {"RightLowerArm", "RightLowerArm", "Right Arm"},
        {"RightHand", "RightHand", "Right Arm"},
        {"LeftUpperArm", "LeftUpperArm", "Left Arm"},
        {"LeftLowerArm", "LeftLowerArm", "Left Arm"},
        {"LeftHand", "LeftHand", "Left Arm"},
        {"RightUpperLeg", "RightUpperLeg", "Right Leg"},
        {"RightLowerLeg", "RightLowerLeg", "Right Leg"},
        {"RightFoot", "RightFoot", "Right Leg"},
        {"LeftUpperLeg", "LeftUpperLeg", "Left Leg"},
        {"LeftLowerLeg", "LeftLowerLeg", "Left Leg"},
        {"LeftFoot", "LeftFoot", "Left Leg"},
        {"Right Arm", "RightUpperArm", "Right Arm", "RightHand"},
        {"Left Arm", "LeftUpperArm", "Left Arm", "LeftHand"},
        {"Right Leg", "RightUpperLeg", "Right Leg", "RightFoot"},
        {"Left Leg", "LeftUpperLeg", "Left Leg", "LeftFoot"},
    }
    local pairsList = {}
    for _, def in ipairs(defs) do
        local joint = ownJointByPart[def[1]]
        local part = targetPart(def[2], def[3])
        if joint and part then
            table.insert(pairsList, {
                name = def[1],
                joint = joint,
                part = part,
                endPart = def[4] and targetChar:FindFirstChild(def[4]) or nil,
            })
        end
    end
    return pairsList
end

local function relRotForPair(pair, targetRoot)
    local relRot = targetRoot.CFrame.Rotation:Inverse() * pair.part.CFrame.Rotation
    if pair.endPart and pair.endPart.Parent then
        local d1 = relRot:VectorToWorldSpace(Vector3.new(0, -1, 0))
        local startLocal = targetRoot.CFrame:PointToObjectSpace(pair.part.Position)
        local endLocal = targetRoot.CFrame:PointToObjectSpace(pair.endPart.Position)
        local dir = endLocal - startLocal
        if dir.Magnitude > 0.01 then
            dir = dir.Unit
            local axis = d1:Cross(dir)
            if axis.Magnitude > 0.001 then
                local angle = math.acos(math.clamp(d1:Dot(dir), -1, 1))
                relRot = CFrame.fromAxisAngle(axis.Unit, angle) * relRot
            end
        end
    end
    return relRot
end

-- Cermin pose target persis tiap frame render (jalan/lari/lompat/dance),
-- bekerja walau rig beda (R6 <-> R15) karena yang disalin orientasi limb.
local function applyMirrorPose()
    if myGen ~= genEnv.__SX_KIMOCHI_GEN then
        if mirrorConn then mirrorConn:Disconnect() mirrorConn = nil end
        return
    end
    if not following or followMode ~= "default" then return end
    local myChar = player.Character
    if not myChar or not targetPlayer or not targetPlayer.Character then return end
    local targetChar = targetPlayer.Character
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return end

    if mirrorMyChar ~= myChar or mirrorTargetChar ~= targetChar or not mirrorPairs then
        mirrorPairs = buildMirrorPairs(myChar, targetChar)
        mirrorMyChar = myChar
        mirrorTargetChar = targetChar
    end

    for _, pair in ipairs(mirrorPairs) do
        if pair.joint.Parent and pair.part.Parent then
            poseJoint(pair.joint, myRoot.CFrame, relRotForPair(pair, targetRoot))
        end
    end
end

-- Pose digendong di belakang (piggyback), diterapkan setelah animasi karakter.
-- Sudut adalah orientasi limb relatif root; poseJoint yang menerjemahkan
-- ke Transform joint R6/R15, jadi arahnya benar di kedua rig.
local function applyCarryPose(deltaTime)
    if myGen ~= genEnv.__SX_KIMOCHI_GEN then
        if carryConn then carryConn:Disconnect() carryConn = nil end
        return
    end
    if not following or followMode ~= "carry" then return end
    local char = player.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    if carryCharacter ~= char or not carryJoints then
        carryJoints = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if (inst:IsA("Motor6D") or inst:IsA("AnimationConstraint")) and not carryJoints[inst.Name] then
                carryJoints[inst.Name] = inst
            end
        end
        -- Alias dari nama part, jaga-jaga nama joint beda (AnimationConstraint)
        local aliases = {
            UpperTorso = "Waist", LowerTorso = "Root", Head = "Neck",
            RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow",
            LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow",
            RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee",
            LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee",
            Torso = "RootJoint", ["Right Arm"] = "Right Shoulder",
            ["Left Arm"] = "Left Shoulder", ["Right Leg"] = "Right Hip",
            ["Left Leg"] = "Left Hip",
        }
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
                local _, part1 = jointParts(inst)
                local alias = part1 and aliases[part1.Name]
                if alias and not carryJoints[alias] then
                    carryJoints[alias] = inst
                end
            end
        end
        carryCharacter = char
    end
    local j = carryJoints

    local speed = 0
    if targetPlayer and targetPlayer.Character then
        local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local vel = root.AssemblyLinearVelocity
            speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
        end
    end
    carryPhase = carryPhase + deltaTime * (2 + speed * 0.55)
    local bob = math.sin(carryPhase * 2) * math.clamp(speed / 16, 0, 1) * 3
    local rootCF = myRoot.CFrame

    local waist = j.Waist or j.RootJoint
    if waist then poseJoint(waist, rootCF, CFrame.Angles(math.rad(-14 + bob), 0, 0)) end
    if j.Neck then poseJoint(j.Neck, rootCF, CFrame.Angles(math.rad(-4 - bob * 0.5), 0, 0)) end

    local rShoulder = j.RightShoulder or j["Right Shoulder"]
    local lShoulder = j.LeftShoulder or j["Left Shoulder"]
    if rShoulder then poseJoint(rShoulder, rootCF, CFrame.Angles(math.rad(72 + bob), 0, math.rad(-22))) end
    if lShoulder then poseJoint(lShoulder, rootCF, CFrame.Angles(math.rad(72 - bob), 0, math.rad(22))) end
    if j.RightElbow then poseJoint(j.RightElbow, rootCF, CFrame.Angles(math.rad(110 + bob), 0, math.rad(-36))) end
    if j.LeftElbow then poseJoint(j.LeftElbow, rootCF, CFrame.Angles(math.rad(110 - bob), 0, math.rad(36))) end

    local rHip = j.RightHip or j["Right Hip"]
    local lHip = j.LeftHip or j["Left Hip"]
    if rHip then poseJoint(rHip, rootCF, CFrame.Angles(math.rad(82), 0, math.rad(26))) end
    if lHip then poseJoint(lHip, rootCF, CFrame.Angles(math.rad(82), 0, math.rad(-26))) end
    if j.RightKnee then poseJoint(j.RightKnee, rootCF, CFrame.Angles(math.rad(4 + bob), 0, math.rad(26))) end
    if j.LeftKnee then poseJoint(j.LeftKnee, rootCF, CFrame.Angles(math.rad(4 - bob), 0, math.rad(-26))) end
end

-- Pose jalan untuk ORBIT: ayunan kaki/tangan prosedural
local function applyOrbitPose(deltaTime)
    if myGen ~= genEnv.__SX_KIMOCHI_GEN then
        if orbitConn then orbitConn:Disconnect() orbitConn = nil end
        return
    end
    if not following or followMode ~= "orbit" then return end
    local char = player.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    if carryCharacter ~= char or not carryJoints then
        carryJoints = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if (inst:IsA("Motor6D") or inst:IsA("AnimationConstraint")) and not carryJoints[inst.Name] then
                carryJoints[inst.Name] = inst
            end
        end
        local aliases = {
            UpperTorso = "Waist", LowerTorso = "Root", Head = "Neck",
            RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow",
            LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow",
            RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee",
            LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee",
            Torso = "RootJoint", ["Right Arm"] = "Right Shoulder",
            ["Left Arm"] = "Left Shoulder", ["Right Leg"] = "Right Hip",
            ["Left Leg"] = "Left Hip",
        }
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
                local _, part1 = jointParts(inst)
                local alias = part1 and aliases[part1.Name]
                if alias and not carryJoints[alias] then
                    carryJoints[alias] = inst
                end
            end
        end
        carryCharacter = char
    end
    local j = carryJoints
    local rootCF = myRoot.CFrame
    local p = orbitPhase
    local swingR = math.sin(p)
    local swingL = math.sin(p + math.pi)

    local waist = j.Waist or j.RootJoint
    if waist then poseJoint(waist, rootCF, CFrame.Angles(math.rad(-6), math.rad(swingR * 7), math.rad(5))) end
    if j.Neck then poseJoint(j.Neck, rootCF, CFrame.Angles(math.rad(-2), math.rad(-swingR * 5), 0)) end

    local rShoulder = j.RightShoulder or j["Right Shoulder"]
    local lShoulder = j.LeftShoulder or j["Left Shoulder"]
    if rShoulder then poseJoint(rShoulder, rootCF, CFrame.Angles(math.rad(-swingR * 28), 0, math.rad(-6))) end
    if lShoulder then poseJoint(lShoulder, rootCF, CFrame.Angles(math.rad(-swingL * 28), 0, math.rad(6))) end
    if j.RightElbow then poseJoint(j.RightElbow, rootCF, CFrame.Angles(math.rad(-swingR * 28 + 20), 0, math.rad(-8))) end
    if j.LeftElbow then poseJoint(j.LeftElbow, rootCF, CFrame.Angles(math.rad(-swingL * 28 + 20), 0, math.rad(8))) end

    local rHip = j.RightHip or j["Right Hip"]
    local lHip = j.LeftHip or j["Left Hip"]
    local bendR = math.max(0, math.cos(p)) * 42
    local bendL = math.max(0, math.cos(p + math.pi)) * 42
    if rHip then poseJoint(rHip, rootCF, CFrame.Angles(math.rad(swingR * 34), 0, math.rad(2))) end
    if lHip then poseJoint(lHip, rootCF, CFrame.Angles(math.rad(swingL * 34), 0, math.rad(-2))) end
    if j.RightKnee then poseJoint(j.RightKnee, rootCF, CFrame.Angles(math.rad(swingR * 34 - bendR), 0, math.rad(2))) end
    if j.LeftKnee then poseJoint(j.LeftKnee, rootCF, CFrame.Angles(math.rad(swingL * 34 - bendL), 0, math.rad(-2))) end
end

-- Pose KARPET: telentang, tangan bentang ke samping, kaki lurus agak terbuka
local function applyKarpetPose()
    if myGen ~= genEnv.__SX_KIMOCHI_GEN then
        if karpetConn then karpetConn:Disconnect() karpetConn = nil end
        return
    end
    if not following or followMode ~= "karpet" then return end
    local char = player.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    if carryCharacter ~= char or not carryJoints then
        carryJoints = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if (inst:IsA("Motor6D") or inst:IsA("AnimationConstraint")) and not carryJoints[inst.Name] then
                carryJoints[inst.Name] = inst
            end
        end
        local aliases = {
            UpperTorso = "Waist", LowerTorso = "Root", Head = "Neck",
            RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow",
            LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow",
            RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee",
            LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee",
            Torso = "RootJoint", ["Right Arm"] = "Right Shoulder",
            ["Left Arm"] = "Left Shoulder", ["Right Leg"] = "Right Hip",
            ["Left Leg"] = "Left Hip",
        }
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
                local _, part1 = jointParts(inst)
                local alias = part1 and aliases[part1.Name]
                if alias and not carryJoints[alias] then
                    carryJoints[alias] = inst
                end
            end
        end
        carryCharacter = char
    end
    local j = carryJoints
    local rootCF = myRoot.CFrame

    local waist = j.Waist or j.RootJoint
    if waist then poseJoint(waist, rootCF, CFrame.Angles(0, 0, 0)) end
    if j.Neck then poseJoint(j.Neck, rootCF, CFrame.Angles(math.rad(8), 0, 0)) end

    local rShoulder = j.RightShoulder or j["Right Shoulder"]
    local lShoulder = j.LeftShoulder or j["Left Shoulder"]
    if rShoulder then poseJoint(rShoulder, rootCF, CFrame.Angles(0, 0, math.rad(82))) end
    if lShoulder then poseJoint(lShoulder, rootCF, CFrame.Angles(0, 0, math.rad(-82))) end
    if j.RightElbow then poseJoint(j.RightElbow, rootCF, CFrame.Angles(math.rad(12), 0, math.rad(78))) end
    if j.LeftElbow then poseJoint(j.LeftElbow, rootCF, CFrame.Angles(math.rad(12), 0, math.rad(-78))) end

    local rHip = j.RightHip or j["Right Hip"]
    local lHip = j.LeftHip or j["Left Hip"]
    if rHip then poseJoint(rHip, rootCF, CFrame.Angles(0, 0, math.rad(10))) end
    if lHip then poseJoint(lHip, rootCF, CFrame.Angles(0, 0, math.rad(-10))) end
    if j.RightKnee then poseJoint(j.RightKnee, rootCF, CFrame.Angles(0, 0, math.rad(10))) end
    if j.LeftKnee then poseJoint(j.LeftKnee, rootCF, CFrame.Angles(0, 0, math.rad(-10))) end
end

-- ===== Mode troll tambahan =====
local echoHistory = {}
local echoReplay = nil
local crawlPhase = 0

local function ensurePoseJoints(char)
    if carryCharacter ~= char or not carryJoints then
        carryJoints = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if (inst:IsA("Motor6D") or inst:IsA("AnimationConstraint")) and not carryJoints[inst.Name] then
                carryJoints[inst.Name] = inst
            end
        end
        local aliases = {
            UpperTorso = "Waist", LowerTorso = "Root", Head = "Neck",
            RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow",
            LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow",
            RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee",
            LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee",
            Torso = "RootJoint", ["Right Arm"] = "Right Shoulder",
            ["Left Arm"] = "Left Shoulder", ["Right Leg"] = "Right Hip",
            ["Left Leg"] = "Left Hip",
        }
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
                local _, part1 = jointParts(inst)
                local alias = part1 and aliases[part1.Name]
                if alias and not carryJoints[alias] then
                    carryJoints[alias] = inst
                end
            end
        end
        carryCharacter = char
    end
    return carryJoints
end

local function flipRotX(rot)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = rot:GetComponents()
    return CFrame.new(x, y, z, r00, -r01, -r02, -r10, r11, r12, -r20, r21, r22)
end

local function applyNewModePose(deltaTime)
    if myGen ~= genEnv.__SX_KIMOCHI_GEN then
        if newConn then newConn:Disconnect() newConn = nil end
        return
    end
    if not following then return end
    local char = player.Character
    if not char or not targetPlayer or not targetPlayer.Character then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return end
    local rootCF = myRoot.CFrame

    if followMode == "bayangan" or followMode == "echo" then
        if mirrorMyChar ~= char or mirrorTargetChar ~= targetPlayer.Character or not mirrorPairs then
            mirrorPairs = buildMirrorPairs(char, targetPlayer.Character)
            mirrorMyChar = char
            mirrorTargetChar = targetPlayer.Character
        end
        if followMode == "echo" then
            if echoReplay then
                for i, pair in ipairs(mirrorPairs) do
                    local relRot = echoReplay.rots[i]
                    if relRot and pair.joint.Parent then
                        poseJoint(pair.joint, rootCF, relRot)
                    end
                end
            end
        else
            -- BAYANGAN: cermin kiri-kanan dari pose target
            local byName = {}
            for _, pair in ipairs(mirrorPairs) do
                byName[pair.name] = pair
            end
            for _, pair in ipairs(mirrorPairs) do
                local srcName = pair.name:gsub("Right", "TMP"):gsub("Left", "Right"):gsub("TMP", "Left")
                local src = byName[srcName] or pair
                if pair.joint.Parent and src.part.Parent then
                    local relRot = relRotForPair(src, targetRoot)
                    poseJoint(pair.joint, rootCF, flipRotX(relRot))
                end
            end
        end
        return
    end

    local j = ensurePoseJoints(char)
    local waist = j.Waist or j.RootJoint
    local rShoulder = j.RightShoulder or j["Right Shoulder"]
    local lShoulder = j.LeftShoulder or j["Left Shoulder"]
    local rHip = j.RightHip or j["Right Hip"]
    local lHip = j.LeftHip or j["Left Hip"]

    if followMode == "pundak" then
        if waist then poseJoint(waist, rootCF, CFrame.Angles(math.rad(-5), 0, 0)) end
        if j.Neck then poseJoint(j.Neck, rootCF, CFrame.Angles(0, 0, 0)) end
        if rShoulder then poseJoint(rShoulder, rootCF, CFrame.Angles(math.rad(18), 0, math.rad(-38))) end
        if lShoulder then poseJoint(lShoulder, rootCF, CFrame.Angles(math.rad(18), 0, math.rad(38))) end
        if j.RightElbow then poseJoint(j.RightElbow, rootCF, CFrame.Angles(math.rad(35), 0, math.rad(-55))) end
        if j.LeftElbow then poseJoint(j.LeftElbow, rootCF, CFrame.Angles(math.rad(35), 0, math.rad(55))) end
        if rHip then poseJoint(rHip, rootCF, CFrame.Angles(math.rad(85), 0, math.rad(14))) end
        if lHip then poseJoint(lHip, rootCF, CFrame.Angles(math.rad(85), 0, math.rad(-14))) end
        if j.RightKnee then poseJoint(j.RightKnee, rootCF, CFrame.Angles(math.rad(2), 0, math.rad(14))) end
        if j.LeftKnee then poseJoint(j.LeftKnee, rootCF, CFrame.Angles(math.rad(2), 0, math.rad(-14))) end

    elseif followMode == "ngesot" then
        local p = crawlPhase
        local swingR = math.sin(p)
        local swingL = math.sin(p + math.pi)
        if waist then poseJoint(waist, rootCF, CFrame.Angles(math.rad(-10), math.rad(swingR * 8), 0)) end
        if j.Neck then poseJoint(j.Neck, rootCF, CFrame.Angles(math.rad(18), 0, 0)) end
        if rShoulder then poseJoint(rShoulder, rootCF, CFrame.Angles(math.rad(70 + swingR * 45), 0, math.rad(-18))) end
        if lShoulder then poseJoint(lShoulder, rootCF, CFrame.Angles(math.rad(70 + swingL * 45), 0, math.rad(18))) end
        if j.RightElbow then poseJoint(j.RightElbow, rootCF, CFrame.Angles(math.rad(95 + swingR * 35), 0, math.rad(-14))) end
        if j.LeftElbow then poseJoint(j.LeftElbow, rootCF, CFrame.Angles(math.rad(95 + swingL * 35), 0, math.rad(14))) end
        if rHip then poseJoint(rHip, rootCF, CFrame.Angles(math.rad(swingL * 30), 0, math.rad(10))) end
        if lHip then poseJoint(lHip, rootCF, CFrame.Angles(math.rad(swingR * 30), 0, math.rad(-10))) end
        if j.RightKnee then poseJoint(j.RightKnee, rootCF, CFrame.Angles(math.rad(-35 + swingL * 25), 0, math.rad(10))) end
        if j.LeftKnee then poseJoint(j.LeftKnee, rootCF, CFrame.Angles(math.rad(-35 + swingR * 25), 0, math.rad(-10))) end


    end
end

-- Tinggi HRP-ke-tanah terukur (bukan tebakan HipHeight, yang di game
-- berskala avatar bisa meleset dan bikin melayang/tenggelam)
local myCenterHeight = nil
local myCenterChar = nil
local targetCenterHeight = nil

local function groundYAt(pos, excludeA, excludeB)
    local excludes = {excludeA, excludeB}
    local origin = Vector3.new(pos.X, pos.Y + 15, pos.Z)
    for _ = 1, 4 do
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = excludes
        local hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), params)
        if not hit then
            return nil
        end
        if hit.Position.Y <= pos.Y + 8 then
            return hit.Position.Y
        end
        -- Kena kanopi/atap jauh di atas kepala: lewati, cari tanah di bawahnya
        table.insert(excludes, hit.Instance)
    end
    return nil
end

local function fallbackCenterHeight(root, humanoid)
    return humanoid.HipHeight + root.Size.Y / 2
end

-- Y yang bikin kaki napak tanah di posisi basePos (target di tanah),
-- atau ngikutin lompatan target pakai selisih tinggi terukur
local function groundedY(basePos, myRoot, myHumanoid, targetRoot, targetHumanoid, myChar, targetChar)
    local myHeight = (myCenterChar == myChar and myCenterHeight)
        or fallbackCenterHeight(myRoot, myHumanoid)
    local targetGrounded = targetHumanoid.FloorMaterial ~= Enum.Material.Air
    if targetGrounded then
        local tgy = groundYAt(targetRoot.Position, myChar, targetChar)
        if tgy then
            targetCenterHeight = targetRoot.Position.Y - tgy
        end
        local gy = groundYAt(basePos, myChar, targetChar)
        if gy then
            return gy + myHeight
        end
    end
    local targetHeight = targetCenterHeight or fallbackCenterHeight(targetRoot, targetHumanoid)
    return targetRoot.Position.Y + (myHeight - targetHeight)
end

-- Y permukaan di bawah target (tanah kalau target di tanah,
-- kaki target kalau lagi lompat/terbang)
local function surfaceYUnderTarget(myChar, targetChar, targetRoot, targetHumanoid)
    if targetHumanoid.FloorMaterial ~= Enum.Material.Air then
        local gy = groundYAt(targetRoot.Position, myChar, targetChar)
        if gy then
            targetCenterHeight = targetRoot.Position.Y - gy
            return gy
        end
    end
    local targetHeight = targetCenterHeight or fallbackCenterHeight(targetRoot, targetHumanoid)
    return targetRoot.Position.Y - targetHeight
end

local function startFollowing()
    if not selectedPlayer then return end

    following = true
    targetPlayer = selectedPlayer
    lastTrollMode = nil
    targetCenterHeight = nil
    if player.Character and myCenterChar ~= player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if root and humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
            local gy = groundYAt(root.Position, player.Character, selectedPlayer.Character)
            if gy then
                myCenterHeight = root.Position.Y - gy
                myCenterChar = player.Character
            end
        end
    end

    if trollConnection then
        trollConnection:Disconnect()
    end

    trollConnection = RunService.Heartbeat:Connect(function(deltaTime)
        if myGen ~= genEnv.__SX_KIMOCHI_GEN then
            if trollConnection then
                trollConnection:Disconnect()
                trollConnection = nil
            end
            return
        end
        if not following or not targetPlayer then
            if trollConnection then
                trollConnection:Disconnect()
                trollConnection = nil
            end
            return
        end

        -- Target / karakter sendiri lagi respawn: tunggu, jangan putus
        if not targetPlayer.Character or not player.Character then return end

        local targetChar = targetPlayer.Character
        local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = targetChar:FindFirstChild("Humanoid")

        if not targetRoot or not targetHumanoid then return end

        local myRoot = player.Character:FindFirstChild("HumanoidRootPart")
        local myHumanoid = player.Character:FindFirstChild("Humanoid")

        if not myRoot or not myHumanoid then return end

        -- Ganti mode troll: bersihkan animasi/pose mode sebelumnya dulu
        if followMode ~= lastTrollMode then
            cleanupTrollAnim()
            myHumanoid.PlatformStand = false
            lastTrollMode = followMode
            if followMode == "echo" then
                echoHistory = {}
                echoReplay = nil
            end
            if followMode == "orbit" then
                local dx = myRoot.Position.X - targetRoot.Position.X
                local dz = myRoot.Position.Z - targetRoot.Position.Z
                orbitAngle = math.atan2(dz, dx)
                orbitRadius = math.clamp(math.sqrt(dx * dx + dz * dz), 3, 9)
            end
            if followMode == "default" then
                followDistance = ({6, 8, 9})[math.random(1, 3)]
                infoLabel.Text = "FOLLOW (" .. followDistance .. " studs): " .. targetPlayer.DisplayName
                infoLabel.TextColor3 = Color3.fromRGB(70, 255, 130)
            end
        end

        if followMode == "default" then
            -- FOLLOW: persis 4 studs di belakang target, arah sama,
            -- posisi + animasi terkunci ke target (jalan/lari/lompat/dance)
            disableAnimate(player.Character)
            stopOwnTracks(myHumanoid)
            if not mirrorConn then
                mirrorConn = RunService.PreSimulation:Connect(applyMirrorPose)
            end
            myHumanoid.PlatformStand = true
            myHumanoid.Sit = false
            local baseCF = targetRoot.CFrame * CFrame.new(0, 0, followDistance)
            local desiredY = groundedY(baseCF.Position, myRoot, myHumanoid, targetRoot, targetHumanoid, player.Character, targetChar)
            myRoot.CFrame = CFrame.new(baseCF.Position.X, desiredY, baseCF.Position.Z) * targetRoot.CFrame.Rotation
            myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
            myRoot.AssemblyAngularVelocity = targetRoot.AssemblyAngularVelocity

        elseif followMode == "carry" then
            -- CARRY: digendong di belakang, pose piggyback
            disableAnimate(player.Character)
            stopOwnTracks(myHumanoid)
            if not carryConn then
                carryConn = RunService.PreSimulation:Connect(applyCarryPose)
            end
            myHumanoid.PlatformStand = true
            myHumanoid.Sit = false
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0.85, 1.15)
            myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
            myRoot.AssemblyAngularVelocity = targetRoot.AssemblyAngularVelocity

        elseif followMode == "attach" then
            myRoot.CFrame = targetRoot.CFrame
            myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
            myRoot.AssemblyAngularVelocity = targetRoot.AssemblyAngularVelocity
            myHumanoid.Sit = targetHumanoid.Sit
            myHumanoid.WalkSpeed = targetHumanoid.WalkSpeed

            if targetHumanoid:GetState() ~= myHumanoid:GetState() then
                myHumanoid:ChangeState(targetHumanoid:GetState())
            end

        elseif followMode == "drag" then
            local dragOffset = targetRoot.CFrame.LookVector * -2.8
            local targetDragPos = targetRoot.Position + dragOffset + Vector3.new(0, -1.8, 0)
            myHumanoid.PlatformStand = true

            local currentPos = myRoot.Position
            local lerpAlpha = 0.35
            local newPos = currentPos:Lerp(targetDragPos, lerpAlpha)
            local lookDirection = (targetRoot.Position - myRoot.Position).Unit
            myRoot.CFrame = CFrame.new(newPos, newPos + lookDirection) * CFrame.Angles(math.rad(90), 0, 0)
            myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity * 0.95
            myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

            local distance = (myRoot.Position - targetDragPos).Magnitude
            if distance > 0.5 then
                local dragForce = (targetDragPos - myRoot.Position) * 8
                myRoot.AssemblyLinearVelocity = myRoot.AssemblyLinearVelocity + dragForce
            end

        elseif followMode == "orbit" then
            -- ORBIT: jalan muterin target, radius 5 studs, hadap arah jalan
            disableAnimate(player.Character)
            stopOwnTracks(myHumanoid)
            if not orbitConn then
                orbitConn = RunService.PreSimulation:Connect(applyOrbitPose)
            end
            local orbitSpeed = 8 -- studs/detik
            orbitRadius = orbitRadius + (5 - orbitRadius) * math.min(1, deltaTime * 3)
            orbitAngle = orbitAngle + deltaTime * (orbitSpeed / orbitRadius)
            orbitPhase = orbitPhase + deltaTime * orbitSpeed * 0.65
            local center = targetRoot.Position
            local orbitPos = Vector3.new(
                center.X + math.cos(orbitAngle) * orbitRadius,
                center.Y,
                center.Z + math.sin(orbitAngle) * orbitRadius
            )
            local desiredY = groundedY(orbitPos, myRoot, myHumanoid, targetRoot, targetHumanoid, player.Character, targetChar)
                + 0.15 + math.abs(math.sin(orbitPhase)) * 0.08
            local tangent = Vector3.new(-math.sin(orbitAngle), 0, math.cos(orbitAngle))
            local finalPos = Vector3.new(orbitPos.X, desiredY, orbitPos.Z)
            myHumanoid.PlatformStand = true
            myHumanoid.Sit = false
            myRoot.CFrame = CFrame.lookAt(finalPos, finalPos + tangent)
            myRoot.AssemblyLinearVelocity = tangent * orbitSpeed + Vector3.new(0, targetRoot.AssemblyLinearVelocity.Y, 0)
            myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

        elseif followMode == "karpet" then
            -- KARPET: telentang persis di bawah kaki target, kepala di depan
            disableAnimate(player.Character)
            stopOwnTracks(myHumanoid)
            if not karpetConn then
                karpetConn = RunService.PreSimulation:Connect(applyKarpetPose)
            end
            local surfaceY = surfaceYUnderTarget(player.Character, targetChar, targetRoot, targetHumanoid)
            local karpetPos = Vector3.new(targetRoot.Position.X, surfaceY + 0.55, targetRoot.Position.Z)
            local look = targetRoot.CFrame.LookVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if flatLook.Magnitude < 0.01 then
                flatLook = Vector3.new(0, 0, -1)
            end
            local yawRot = CFrame.lookAt(karpetPos, karpetPos + flatLook).Rotation
            myHumanoid.PlatformStand = true
            myHumanoid.Sit = false
            myRoot.CFrame = CFrame.new(karpetPos) * yawRot
                * CFrame.Angles(0, math.pi, 0)
                * CFrame.Angles(math.pi / 2, 0, 0)
            myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
            myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

        elseif followMode == "echo" or followMode == "bayangan"
            or followMode == "pundak" or followMode == "ngesot" then
            disableAnimate(player.Character)
            stopOwnTracks(myHumanoid)
            if not newConn then
                newConn = RunService.PreSimulation:Connect(applyNewModePose)
            end
            myHumanoid.PlatformStand = true
            myHumanoid.Sit = false
            local flatLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
            if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) end
            flatLook = flatLook.Unit

            if followMode == "echo" then
                -- Rekam posisi + pose target, putar ulang 2 detik kemudian
                if mirrorMyChar ~= player.Character or mirrorTargetChar ~= targetChar or not mirrorPairs then
                    mirrorPairs = buildMirrorPairs(player.Character, targetChar)
                    mirrorMyChar = player.Character
                    mirrorTargetChar = targetChar
                end
                local now = tick()
                local rots = {}
                for i, pair in ipairs(mirrorPairs) do
                    if pair.part.Parent then
                        rots[i] = relRotForPair(pair, targetRoot)
                    end
                end
                table.insert(echoHistory, {t = now, rootCF = targetRoot.CFrame, rots = rots})
                while #echoHistory > 0 and echoHistory[1].t < now - 3.5 do
                    table.remove(echoHistory, 1)
                end
                echoReplay = nil
                for i = #echoHistory, 1, -1 do
                    if echoHistory[i].t <= now - 2 then
                        echoReplay = echoHistory[i]
                        break
                    end
                end
                if echoReplay then
                    local myHeight = (myCenterChar == player.Character and myCenterHeight)
                        or fallbackCenterHeight(myRoot, myHumanoid)
                    local targetHeight = targetCenterHeight or fallbackCenterHeight(targetRoot, targetHumanoid)
                    local pos = echoReplay.rootCF.Position
                    myRoot.CFrame = CFrame.new(pos.X, pos.Y + (myHeight - targetHeight), pos.Z)
                        * echoReplay.rootCF.Rotation
                else
                    local baseCF = targetRoot.CFrame * CFrame.new(0, 0, 4)
                    local desiredY = groundedY(baseCF.Position, myRoot, myHumanoid, targetRoot, targetHumanoid, player.Character, targetChar)
                    myRoot.CFrame = CFrame.new(baseCF.Position.X, desiredY, baseCF.Position.Z)
                        * targetRoot.CFrame.Rotation
                end
                myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
                myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

            elseif followMode == "bayangan" then
                local baseCF = targetRoot.CFrame * CFrame.new(0, 0, -4)
                local desiredY = groundedY(baseCF.Position, myRoot, myHumanoid, targetRoot, targetHumanoid, player.Character, targetChar)
                local pos = Vector3.new(baseCF.Position.X, desiredY, baseCF.Position.Z)
                myRoot.CFrame = CFrame.lookAt(pos,
                    Vector3.new(targetRoot.Position.X, desiredY, targetRoot.Position.Z))
                myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
                myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

            elseif followMode == "pundak" then
                myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 1.95, 0.15)
                myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
                myRoot.AssemblyAngularVelocity = targetRoot.AssemblyAngularVelocity

            elseif followMode == "ngesot" then
                local targetSpeed = Vector3.new(
                    targetRoot.AssemblyLinearVelocity.X, 0,
                    targetRoot.AssemblyLinearVelocity.Z).Magnitude
                crawlPhase = crawlPhase + deltaTime * (3 + targetSpeed * 0.8)
                local surfaceY = surfaceYUnderTarget(player.Character, targetChar, targetRoot, targetHumanoid)
                local behind = targetRoot.Position - flatLook * 3
                local pos = Vector3.new(behind.X, surfaceY + 0.55, behind.Z)
                local yawRot = CFrame.lookAt(pos, pos + flatLook).Rotation
                myRoot.CFrame = CFrame.new(pos) * yawRot * CFrame.Angles(-math.pi / 2, 0, 0)
                myRoot.AssemblyLinearVelocity = targetRoot.AssemblyLinearVelocity
                myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

            end
        end
    end)
end

local function stopFollowing()
    following = false
    targetPlayer = nil
    lastTrollMode = nil
    cleanupTrollAnim()
    if trollConnection then
        trollConnection:Disconnect()
        trollConnection = nil
    end

    if player.Character then
        local myHumanoid = player.Character:FindFirstChild("Humanoid")
        if myHumanoid then
            myHumanoid.PlatformStand = false
        end
    end
end

local function startCurrentMode()
    if currentMode <= 2 then
        startHeadsit()
    else
        followMode = modeDefs[currentMode].follow
        startFollowing()
    end
end

local function stopCurrentMode()
    if currentMode <= 2 then
        stopHeadsit()
    else
        stopFollowing()
    end
end

-- Ganti target langsung saat aktif, tanpa tekan MATIKAN dulu.
-- KIMOCHI/RODOK membaca selectedPlayer tiap frame; mode troll
-- diarahkan ulang ke target baru + state per-target direset.
onTargetSelected = function(newTarget)
    if not autoHeadsitEnabled then return end
    if currentMode > 2 and following then
        targetPlayer = newTarget
        targetCenterHeight = nil
        mirrorPairs = nil
        mirrorTargetChar = nil
        echoHistory = {}
        echoReplay = nil
        lastTrollMode = nil
    end
    infoLabel.Text = modeDefs[currentMode].label .. ": " .. newTarget.DisplayName
    infoLabel.TextColor3 = Color3.fromRGB(70, 255, 130)
end

local function updateModeButtons()
    for i, btn in ipairs(modeButtons) do
        if i == currentMode then
            btn.BackgroundColor3 = SELECTED_COLOR
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
            btn.TextColor3 = Color3.fromRGB(180, 191, 210)
        end
    end
end

-- Fungsi untuk mengganti mode dengan restart otomatis jika sedang aktif
local function switchMode(newMode)
    if currentMode == newMode then
        return -- Sudah di mode yang sama
    end

    local wasEnabled = autoHeadsitEnabled
    local oldMode = currentMode

    -- TROLL ke TROLL saat aktif: sama seperti aslinya, cukup ganti followMode
    -- (loop Heartbeat membaca followMode tiap frame, tidak restart)
    if wasEnabled and oldMode > 2 and newMode > 2 then
        currentMode = newMode
        followMode = modeDefs[newMode].follow
        updateModeButtons()
        infoLabel.Text = modeDefs[newMode].label .. ": " .. selectedPlayer.DisplayName
        infoLabel.TextColor3 = Color3.fromRGB(70, 255, 130)
        return
    end

    -- Jika sedang aktif, stop dulu mode lama
    if wasEnabled then
        stopCurrentMode()
    end

    -- Ganti mode
    currentMode = newMode
    if newMode > 2 then
        followMode = modeDefs[newMode].follow
    end
    updateModeButtons()

    -- Jika sebelumnya aktif, start lagi dengan mode baru
    if wasEnabled then
        startCurrentMode()
        infoLabel.Text = modeDefs[newMode].label .. ": " .. selectedPlayer.DisplayName
        infoLabel.TextColor3 = Color3.fromRGB(70, 255, 130)
    else
        infoLabel.Text = "Mode " .. modeDefs[newMode].info
        infoLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
    end
end

-- Mode Selection - Sekarang bisa ganti kapan saja
for i, btn in ipairs(modeButtons) do
    btn.MouseButton1Click:Connect(function()
        switchMode(i)
    end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    updatePlayerList(searchBox.Text)
end)

searchBox.Focused:Connect(function()
    searchBox.PlaceholderText = "Type to search..."
end)

searchBox.FocusLost:Connect(function()
    searchBox.PlaceholderText = "Search player..."
end)

toggleBtn.MouseButton1Click:Connect(function()
    if not selectedPlayer then
        infoLabel.Text = "Please select a target first!"
        infoLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
        
        TweenService:Create(toggleBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(255, 150, 100)}):Play()
        wait(0.1)
        TweenService:Create(toggleBtn, TweenInfo.new(0.1), {BackgroundColor3 = SELECTED_COLOR}):Play()
        
        wait(2)
        infoLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
        infoLabel.Text = "Select a player to target!"
        return
    end
    
    autoHeadsitEnabled = not autoHeadsitEnabled
    
    if autoHeadsitEnabled then
        toggleBtn.Text = "DEACTIVATE"
        toggleBtn.BackgroundColor3 = STOP_COLOR
        
        infoLabel.Text = modeDefs[currentMode].label .. ": " .. selectedPlayer.DisplayName
        
        infoLabel.TextColor3 = Color3.fromRGB(70, 255, 130)
        startCurrentMode()
    else
        toggleBtn.Text = "ACTIVATE"
        toggleBtn.BackgroundColor3 = SELECTED_COLOR
        infoLabel.Text = "Select a player to target!"
        infoLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
        stopCurrentMode()
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    TweenService:Create(mainFrame, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    TweenService:Create(mainStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
    for _, child in pairs(mainFrame:GetDescendants()) do
        if child:IsA("GuiObject") then
            local props = {BackgroundTransparency = 1}
            if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                props.TextTransparency = 1
            end
            TweenService:Create(child, TweenInfo.new(0.3), props):Play()
        end
    end
    
    wait(0.3)
    stopCurrentMode()
    screenGui:Destroy()
end)

minimizeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    fireBtn.Visible = true
end)

fireBtn.MouseButton1Click:Connect(function()
    fireBtn.Visible = false
    mainFrame.Visible = true
end)

local function addHoverEffect(btn, normalColor, hoverColor)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = hoverColor}):Play()
    end)
    
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = normalColor}):Play()
    end)
end

addHoverEffect(closeBtn, Color3.fromRGB(219, 232, 255), Color3.fromRGB(255, 205, 215))
addHoverEffect(minimizeBtn, Color3.fromRGB(219, 232, 255), Color3.fromRGB(205, 225, 255))
addHoverEffect(fireBtn, Color3.fromRGB(219, 232, 255), Color3.fromRGB(205, 225, 255))

toggleBtn.MouseEnter:Connect(function()
    if autoHeadsitEnabled then
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = STOP_HOVER}):Play()
    else
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(90, 150, 255)}):Play()
    end
end)

toggleBtn.MouseLeave:Connect(function()
    if autoHeadsitEnabled then
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = STOP_COLOR}):Play()
    else
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = SELECTED_COLOR}):Play()
    end
end)

updatePlayerList()

Players.PlayerAdded:Connect(function()
    wait(0.5)
    updatePlayerList(searchBox.Text)
end)

Players.PlayerRemoving:Connect(function(removingPlayer)
    updatePlayerList(searchBox.Text)
    
    if selectedPlayer == removingPlayer then
        selectedPlayer = nil
        if autoHeadsitEnabled then
            autoHeadsitEnabled = false
            toggleBtn.Text = "ACTIVATE"
            toggleBtn.BackgroundColor3 = SELECTED_COLOR
            infoLabel.Text = "The target player left the game."
            infoLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
            stopCurrentMode()
        end
    end
end)

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/n.lua
-- ============================================================================
task.spawn(function()
	local ok, err = pcall(function()
		local Players = game:GetService("Players")
		local Lighting = game:GetService("Lighting")
		local TweenService = game:GetService("TweenService")
		local LocalPlayer = Players.LocalPlayer
		if not LocalPlayer then
			return
		end

		local GUI_CONFIG = {
			{ Name = "SIEXTHERHANN", Mode = "full" },
		}
		local RUNTIME_NEUTRAL = false

		local PRIMARY = Color3.fromRGB(70, 130, 255)
		local BG = Color3.fromRGB(43, 62, 91)
		local CARD = Color3.fromRGB(219, 232, 255)
		local CONTAINER = Color3.fromRGB(50, 65, 90)
		local STROKE_BLUE = Color3.fromRGB(55, 108, 211)
		local MUTED = Color3.fromRGB(176, 189, 211)
		local PANEL_TRANS = 0.48
		local CARD_TRANS = 0.88

		-- Global duplicate guard: several themed files (or re-executing the
		-- same file) must never stack watchers/decorations on one GUI.
		local env = (type(getgenv) == "function" and getgenv()) or _G
		local registry = env.__SIEXTHER_VIPUNIV_GLASS
		if type(registry) ~= "table" then
			registry = { themed = setmetatable({}, { __mode = "k" }), watching = {} }
			env.__SIEXTHER_VIPUNIV_GLASS = registry
		end

		local function colorEq(a, b)
			return math.abs(a.R - b.R) < 0.004
				and math.abs(a.G - b.G) < 0.004
				and math.abs(a.B - b.B) < 0.004
		end

		local function addGlassEdge(stroke)
			if stroke:FindFirstChild("GlassEdge") then
				return
			end
			local shine = Instance.new("UIGradient")
			shine.Name = "GlassEdge"
			shine.Rotation = 125
			shine.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
				ColorSequenceKeypoint.new(0.35, PRIMARY),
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

		local function addGlassFill(object)
			if object:FindFirstChild("GlassFill") then
				return
			end
			if object:FindFirstChildOfClass("UIGradient") then
				return
			end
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

		local function removeGlassFill(object)
			local fill = object:FindFirstChild("GlassFill")
			if fill then
				fill:Destroy()
			end
		end

		-- VIPUNIV Glass.surface: transparency + corner + primary stroke + edge.
		local function glassSurface(object, transparency, radius, edge)
			object.BackgroundTransparency = transparency
			object.BorderSizePixel = 0
			local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
			corner.CornerRadius = UDim.new(0, radius)
			local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", object)
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = PRIMARY
			stroke.Thickness = radius >= 20 and 1.6 or 1
			stroke.Transparency = edge or 0.78
			addGlassEdge(stroke)
			return stroke
		end

		local function animateStroke(gui, stroke)
			task.spawn(function()
				local edge = stroke:FindFirstChild("GlassEdge")
				if not edge then
					return
				end
				edge.Offset = Vector2.new(-1, 0)
				while gui.Parent and edge.Parent do
					local forth = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(1, 0) }
					)
					forth:Play()
					forth.Completed:Wait()
					if not (gui.Parent and edge.Parent) then
						break
					end
					local back = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(-1, 0) }
					)
					back:Play()
					back.Completed:Wait()
				end
			end)
		end

		local containers = {}
		local function addContainer(inst)
			if inst and not table.find(containers, inst) then
				table.insert(containers, inst)
			end
		end
		pcall(function()
			if gethui then
				addContainer(gethui())
			end
		end)
		pcall(function()
			addContainer(game:GetService("CoreGui"))
		end)
		pcall(function()
			addContainer(LocalPlayer:WaitForChild("PlayerGui", 5))
		end)

		local function guiMatches(gui, cfg)
			if not gui:IsA("ScreenGui") or gui.Name ~= cfg.Name then
				return false
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return false
			end
			if cfg.Require then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d.Name == cfg.Require then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			if cfg.RequireText then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d:IsA("TextButton") and d.Text == cfg.RequireText then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			return true
		end

		local function depthOf(gui, inst)
			local depth = 0
			local cur = inst
			while cur and cur ~= gui do
				depth += 1
				cur = cur.Parent
			end
			return depth
		end

		local function findPanel(gui)
			local camera = workspace.CurrentCamera
			local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
			local best, bestArea = nil, 0
			for _, d in ipairs(gui:GetDescendants()) do
				if (d:IsA("Frame") or d:IsA("CanvasGroup")) and depthOf(gui, d) <= 4 then
					if d.BackgroundTransparency < 0.9 then
						local w = math.max(d.AbsoluteSize.X, d.Size.X.Offset)
						local h = math.max(d.AbsoluteSize.Y, d.Size.Y.Offset)
						local fullScreen = w >= viewport.X * 0.98 and h >= viewport.Y * 0.98
						if w >= 140 and h >= 70 and not fullScreen and w * h > bestArea then
							bestArea = w * h
							best = d
						end
					end
				end
			end
			return best
		end

		local function themeGui(gui, cfg, attempt)
			if registry.themed[gui] or gui:GetAttribute("SIEXTHERGlassVIPUNIV") then
				return
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return
			end
			-- Wait briefly for children/layout (and for GUIs that start
			-- disabled until their modern UI is ready).
			if (attempt or 0) < 24 and (#gui:GetChildren() == 0 or (cfg.Mode == "full" and not gui.Enabled)) then
				task.delay(0.25, themeGui, gui, cfg, (attempt or 0) + 1)
				return
			end
			registry.themed[gui] = true
			gui:SetAttribute("SIEXTHERGlassVIPUNIV", true)

			local connections = {}
			local function connect(signal, fn)
				local c = signal:Connect(fn)
				table.insert(connections, c)
				return c
			end

			-- No blur: destroy a leftover "Ilhan" blur from a previous
			-- execute so re-running in the same session removes it.
			local leftoverBlur = Lighting:FindFirstChild("Ilhan")
			if leftoverBlur and leftoverBlur:IsA("BlurEffect") then
				leftoverBlur:Destroy()
			end

			local panel = nil
			local shadow = nil
			local overlay = nil
			if cfg.Mode == "full" then
				panel = findPanel(gui)
			end

			if panel then
				panel.BackgroundColor3 = BG
				local panelStroke = glassSurface(panel, PANEL_TRANS, 22, 0.18)
				if not panel:FindFirstChild("GlassTint") then
					local tint = Instance.new("UIGradient")
					tint.Name = "GlassTint"
					tint.Rotation = 100
					tint.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
						ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
					})
					tint.Parent = panel
				end
				animateStroke(gui, panelStroke)

				-- Rim + sheen in a clipping overlay; the panel's own
				-- ClipsDescendants is left exactly as the script set it.
				overlay = Instance.new("Frame")
				overlay.Name = "SIEXTHERGlassOverlay"
				overlay.Active = false
				overlay.BackgroundTransparency = 1
				overlay.BorderSizePixel = 0
				overlay.Size = UDim2.fromScale(1, 1)
				overlay.ZIndex = panel.ZIndex
				overlay.ClipsDescendants = true
				Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 22)
				overlay.Parent = panel

				local innerRim = Instance.new("Frame")
				innerRim.Name = "LiquidInnerRim"
				innerRim.Active = false
				innerRim.Size = UDim2.new(1, -6, 1, -6)
				innerRim.Position = UDim2.new(0, 3, 0, 3)
				innerRim.BackgroundTransparency = 1
				innerRim.ZIndex = panel.ZIndex
				innerRim.Parent = overlay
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
				sheen.Parent = overlay
				local sheenFade = Instance.new("UIGradient", sheen)
				sheenFade.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.45, 0.18),
					NumberSequenceKeypoint.new(0.55, 0.18),
					NumberSequenceKeypoint.new(1, 1),
				})
				task.spawn(function()
					while gui.Parent and sheen.Parent do
						if panel.Visible and gui.Enabled then
							sheen.Position = UDim2.new(0, -90, 0, 0)
							local sweep = TweenService:Create(
								sheen,
								TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								{ Position = UDim2.new(1, 60, 0, 0) }
							)
							sweep:Play()
							sweep.Completed:Wait()
						end
						task.wait(7)
					end
				end)

				-- Exterior soft shadow (sibling of the panel, 5 layers).
				if panel.Parent then
					shadow = Instance.new("Frame")
					shadow.Name = "GlassShadow"
					shadow.Active = false
					shadow.AnchorPoint = panel.AnchorPoint
					shadow.BackgroundTransparency = 1
					shadow.BorderSizePixel = 0
					shadow.ZIndex = panel.ZIndex - 1
					shadow.Visible = false
					shadow.Parent = panel.Parent
					for i = 1, 5 do
						local layer = Instance.new("Frame")
						layer.Name = "ShadowLayer"
						layer.Active = false
						layer.AnchorPoint = Vector2.new(0.5, 0.5)
						layer.Position = UDim2.new(0.5, 0, 0.5, 5)
						layer.Size = UDim2.new(1, i * 5, 1, i * 5)
						layer.BackgroundColor3 = Color3.fromRGB(4, 8, 18)
						layer.BackgroundTransparency = 0.96
						layer.BorderSizePixel = 0
						layer.Parent = shadow
						Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 22 + i * 2)
					end
					local function syncShadow()
						if not shadow.Parent then
							return
						end
						shadow.AnchorPoint = panel.AnchorPoint
						shadow.Position = panel.Position
						shadow.Size = panel.Size
						shadow.Visible = panel.Visible and gui.Enabled
					end
					connect(panel:GetPropertyChangedSignal("Position"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Size"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Visible"), syncShadow)
					connect(gui:GetPropertyChangedSignal("Enabled"), syncShadow)
					syncShadow()
				end
			end

			-- Floating/minimized buttons: glass + animated stroke, like the
			-- Cobalt floating button. Size/position are never touched.
			local floated = setmetatable({}, { __mode = "k" })
			local function maybeFloat(object)
				if floated[object] or cfg.Mode == "overlay" then
					return
				end
				if not object:IsA("GuiButton") then
					return
				end
				if panel and object:IsDescendantOf(panel) then
					local n = object.Name:lower()
					if not (n:find("float") or n:find("open") or n:find("show")) then
						return
					end
				end
				if depthOf(gui, object) > 3 then
					return
				end
				local w = math.max(object.AbsoluteSize.X, object.Size.X.Offset)
				local h = math.max(object.AbsoluteSize.Y, object.Size.Y.Offset)
				local n = object.Name:lower()
				local named = n:find("float") or n:find("open") or n:find("show") or n:find("mini")
				if not named and object.Parent ~= gui then
					return
				end
				if w > 110 or h > 110 then
					return
				end
				if object.BackgroundTransparency >= 0.95 and not named then
					return
				end
				floated[object] = true
				object.BackgroundColor3 = BG
				local stroke = glassSurface(object, PANEL_TRANS, 11, 0.18)
				addGlassFill(object)
				animateStroke(gui, stroke)
			end

			-- Card/container watcher. Only touches BackgroundTransparency
			-- when the script left it at 0 (or at our value); disabled/fade/
			-- overlay state values are never fought.
			local ourTrans = setmetatable({}, { __mode = "k" })
			local applying = setmetatable({}, { __mode = "k" })

			local function glassTransFor(object)
				local c = object.BackgroundColor3
				local size = object.AbsoluteSize
				local large = size.X >= 200 and size.Y >= 80
				if colorEq(c, CARD) then
					return CARD_TRANS
				elseif colorEq(c, CONTAINER) then
					return large and 0.55 or 0.7
				elseif colorEq(c, BG) then
					return large and 0.55 or 0.7
				elseif colorEq(c, PRIMARY) then
					if size.X >= 24 and size.Y >= 16 then
						return 0.28
					end
					return nil
				elseif colorEq(c, MUTED) then
					if size.X >= 24 and size.Y >= 12 and size.Y <= 40 then
						return 0.7
					end
					return nil
				end
				return nil
			end


			-- Seamless bars: a full-width header/footer bar (or sidebar)
			-- that is a direct child of the panel must not render as a
			-- solid strip over the glass panel (black TitleBar bug).
			-- Make its background fully transparent so the panel glass
			-- shows through; title/buttons on it stay untouched. Cover
			-- frames inside such a bar go transparent too.
			local bars = setmetatable({}, { __mode = "k" })
			local function isBar(object)
				if not panel or not object:IsA("Frame") then
					return false
				end
				local size = object.AbsoluteSize
				local psize = panel.AbsoluteSize
				if psize.X <= 0 or psize.Y <= 0 or size.X <= 0 then
					return false
				end
				if bars[object.Parent] and size.X >= psize.X * 0.9 then
					return true
				end
				if object.Parent ~= panel then
					return false
				end
				local pos = object.AbsolutePosition
				local ppos = panel.AbsolutePosition
				if size.X >= psize.X * 0.9 and size.Y <= 64 and size.Y >= 8 then
					local top = math.abs(pos.Y - ppos.Y) <= 3
					local bottom = math.abs((pos.Y + size.Y) - (ppos.Y + psize.Y)) <= 3
					if top or bottom then
						return true
					end
				end
				if size.Y >= psize.Y * 0.9 and size.X <= 72 and size.X >= 24 then
					return true
				end
				return false
			end

			local applyObject
			applyObject = function(object)
				if applying[object] or not object.Parent or cfg.Mode == "overlay" then
					return
				end
				if object == panel or object == shadow or floated[object] then
					return
				end
				if shadow and object:IsDescendantOf(shadow) then
					return
				end
				if overlay and object:IsDescendantOf(overlay) then
					return
				end
				if isBar(object) then
					bars[object] = true
					local cur = object.BackgroundTransparency
					if cur == 0 or cur == ourTrans[object] then
						object.BackgroundTransparency = 1
						ourTrans[object] = 1
						removeGlassFill(object)
					end
					return
				end
				applying[object] = true
				-- dex-style serialized GUIs use Color3.new floats; remap
				-- neutral dark surfaces at runtime (visual only).
				if RUNTIME_NEUTRAL and object.BackgroundTransparency == 0 then
					local c = object.BackgroundColor3
					local mx = math.max(c.R, c.G, c.B)
					local mn = math.min(c.R, c.G, c.B)
					if mx - mn < 0.14 and mx < 0.32 and not colorEq(c, BG) and not colorEq(c, CONTAINER) then
						object.BackgroundColor3 = mx <= 0.18 and BG or CONTAINER
					end
				end
				local target = glassTransFor(object)
				local current = object.BackgroundTransparency
				if target then
					if current == 0 or current == ourTrans[object] then
						if current ~= target then
							object.BackgroundTransparency = target
						end
						ourTrans[object] = target
						addGlassFill(object)
						local size = object.AbsoluteSize
						if size.X >= 48 and size.Y >= 22 then
							local corner = object:FindFirstChildOfClass("UICorner")
							if corner and corner.CornerRadius.Scale == 0 and corner.CornerRadius.Offset < 11 then
								corner.CornerRadius = UDim.new(0, 11)
							end
							local stroke = object:FindFirstChildOfClass("UIStroke")
							if stroke and (colorEq(stroke.Color, CARD) or colorEq(stroke.Color, STROKE_BLUE)) then
								stroke.Color = PRIMARY
								stroke.Transparency = 0.62
								addGlassEdge(stroke)
							end
						end
					end
				else
					if ourTrans[object] ~= nil and current == ourTrans[object] then
						object.BackgroundTransparency = 0
					end
					ourTrans[object] = nil
					removeGlassFill(object)
				end
				applying[object] = nil
			end

			local function applyStroke(stroke)
				if cfg.Mode == "overlay" then
					return
				end
				local parent = stroke.Parent
				if not parent or parent == panel or floated[parent] then
					return
				end
				if shadow and stroke:IsDescendantOf(shadow) then
					return
				end
				if overlay and stroke:IsDescendantOf(overlay) then
					return
				end
				local c = stroke.Color
				local mx = math.max(c.R, c.G, c.B)
				local mn = math.min(c.R, c.G, c.B)
				local neutral = mx - mn < 0.14
				if colorEq(c, CARD) or colorEq(c, STROKE_BLUE) or (neutral and mx < 0.6) or colorEq(c, Color3.new(1, 1, 1)) then
					stroke.Color = PRIMARY
					if stroke.Transparency == 0 then
						stroke.Transparency = 0.62
					end
					addGlassEdge(stroke)
				elseif not colorEq(c, PRIMARY) then
					local edge = stroke:FindFirstChild("GlassEdge")
					if edge then
						edge:Destroy()
					end
				end
			end

			local watched = setmetatable({}, { __mode = "k" })
			local function watch(inst)
				if watched[inst] then
					return
				end
				if inst:IsA("GuiObject") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("BackgroundColor3"), function()
						applyObject(inst)
					end)
					connect(inst:GetPropertyChangedSignal("BackgroundTransparency"), function()
						if inst.BackgroundTransparency == 0 then
							applyObject(inst)
						end
					end)
					connect(inst:GetPropertyChangedSignal("AbsoluteSize"), function()
						applyObject(inst)
						maybeFloat(inst)
					end)
					connect(inst.ChildAdded, function(child)
						if child:IsA("UIGradient") and child.Name ~= "GlassFill" then
							removeGlassFill(inst)
						end
					end)
					maybeFloat(inst)
					applyObject(inst)
					task.defer(function()
						maybeFloat(inst)
						applyObject(inst)
					end)
				elseif inst:IsA("UIStroke") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("Color"), function()
						applyStroke(inst)
					end)
					applyStroke(inst)
				end
			end

			for _, inst in ipairs(gui:GetDescendants()) do
				watch(inst)
			end
			connect(gui.DescendantAdded, watch)

			connect(gui.Destroying, function()
				registry.themed[gui] = nil
				for _, c in ipairs(connections) do
					pcall(function()
						c:Disconnect()
					end)
				end
				if shadow then
					shadow:Destroy()
				end
			end)

		end

		-- Theme IMMEDIATELY (no startup delay): card literals are light
		-- (219,232,255) and only become glass once transparency is applied,
		-- so any wait shows white buttons on first execute. The container
		-- watcher below catches GUIs created later / replacements in the
		-- same frame they are parented.
		for _, cfg in ipairs(GUI_CONFIG) do
			for _, container in ipairs(containers) do
				for _, child in ipairs(container:GetChildren()) do
					if guiMatches(child, cfg) then
						pcall(themeGui, child, cfg)
					end
				end
			end
			if not registry.watching[cfg.Name] then
				registry.watching[cfg.Name] = true
				for _, container in ipairs(containers) do
					container.DescendantAdded:Connect(function(inst)
						if guiMatches(inst, cfg) then
							pcall(themeGui, inst, cfg)
						end
					end)
				end
			end
		end
	end)
	-- Silent on failure by user request: no print/warn theme messages.
	local _ = ok
end)
