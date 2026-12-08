

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local isInvisible = false
local heartbeatConnection = nil
local invisHighlight = nil
local toggleKey = Enum.KeyCode.Q

-- Theme
local THEME_BG = Color3.fromRGB(25, 25, 25)
local THEME_STROKE = Color3.fromRGB(70, 130, 255)
local THEME_PANEL = Color3.fromRGB(35, 35, 35)
local THEME_PANEL2 = Color3.fromRGB(45, 45, 45)
local THEME_TEXT = Color3.fromRGB(255, 255, 255)
local THEME_MUTED = Color3.fromRGB(170, 170, 170)

local function updateToggleButton(toggleBtn)
    if isInvisible then
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = THEME_STROKE,
            TextColor3 = Color3.fromRGB(255, 255, 255),
        }):Play()
        toggleBtn.Text = "Enabled"
    else
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = THEME_PANEL2,
            TextColor3 = THEME_MUTED,
        }):Play()
        toggleBtn.Text = "Disabled"
    end
end

local function applyInvisibleFrame()
    local character = LocalPlayer.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart or not humanoid then return end

    for _, descendant in pairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Transparency == 0 then
            descendant.Transparency = 0.6
        end
    end

    if invisHighlight and invisHighlight.Parent ~= character then
        invisHighlight:Destroy()
        invisHighlight = nil
    end

    if not invisHighlight then
        invisHighlight = Instance.new("Highlight")
        invisHighlight.Name = "InvisHighlight"
        invisHighlight.Adornee = character
        invisHighlight.FillTransparency = 1
        invisHighlight.OutlineColor = Color3.fromRGB(70, 130, 255)
        invisHighlight.OutlineTransparency = 0
        invisHighlight.Parent = character
    end

    local originalCFrame = rootPart.CFrame
    local shiftedCFrame = originalCFrame * CFrame.new(0, -9000, 0)
    local cameraOffset = shiftedCFrame:ToObjectSpace(CFrame.new(originalCFrame.Position)).Position

    humanoid.CameraOffset = cameraOffset
    rootPart.CFrame = shiftedCFrame

    RunService.RenderStepped:Wait()

    if humanoid and rootPart then
        humanoid.CameraOffset = Vector3.new(0, 0, 0)
        rootPart.CFrame = originalCFrame
    end
end

local function setInvisible(enabled, toggleBtn)
    isInvisible = enabled

    if isInvisible then
        heartbeatConnection = RunService.Heartbeat:Connect(applyInvisibleFrame)
    else
        if heartbeatConnection then
            heartbeatConnection:Disconnect()
            heartbeatConnection = nil
        end
        if invisHighlight then
            invisHighlight:Destroy()
            invisHighlight = nil
        end
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.CameraOffset = Vector3.new(0, 0, 0)
            end
            for _, descendant in pairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
                    descendant.Transparency = 0
                end
            end
        end
    end

    updateToggleButton(toggleBtn)
end

-- Main GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MinimalInvisibleUI"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 100

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Parent = screenGui
mainFrame.Size = UDim2.new(0, 170, 0, 118)
mainFrame.Position = UDim2.new(0.5, -85, 0.5, -59)
mainFrame.BackgroundColor3 = THEME_BG
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = THEME_STROKE
mainStroke.Thickness = 1.5
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mainStroke.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Parent = mainFrame
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.ZIndex = 2

local titleLabel = Instance.new("TextLabel")
titleLabel.Parent = titleBar
titleLabel.Size = UDim2.new(1, -62, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SIEXTHER INVISIBLE"
titleLabel.TextColor3 = THEME_TEXT
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextStrokeTransparency = 1
titleLabel.TextSize = 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 3

-- Minimize Button (-)
local minimizeButton = Instance.new("TextButton")
minimizeButton.Name = "MinimizeButton"
minimizeButton.Parent = titleBar
minimizeButton.Size = UDim2.new(0, 22, 0, 22)
minimizeButton.Position = UDim2.new(1, -52, 0.5, -11)
minimizeButton.BackgroundColor3 = THEME_PANEL2
minimizeButton.Text = "–"
minimizeButton.TextColor3 = THEME_TEXT
minimizeButton.TextStrokeTransparency = 1
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 14
minimizeButton.BorderSizePixel = 0
minimizeButton.ZIndex = 3
minimizeButton.AutoButtonColor = false

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 6)
minimizeCorner.Parent = minimizeButton

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Parent = titleBar
closeButton.Size = UDim2.new(0, 22, 0, 22)
closeButton.Position = UDim2.new(1, -27, 0.5, -11)
closeButton.BackgroundColor3 = THEME_PANEL2
closeButton.Text = "X"
closeButton.TextColor3 = THEME_TEXT
closeButton.TextStrokeTransparency = 1
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 11
closeButton.BorderSizePixel = 0
closeButton.ZIndex = 3
closeButton.AutoButtonColor = false

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeButton

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Parent = mainFrame
toggleBtn.Size = UDim2.new(1, -20, 0, 32)
toggleBtn.Position = UDim2.new(0, 10, 0, 38)
toggleBtn.BackgroundColor3 = THEME_PANEL2
toggleBtn.Text = "Disabled"
toggleBtn.TextColor3 = THEME_MUTED
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextStrokeTransparency = 1
toggleBtn.TextSize = 12
toggleBtn.BorderSizePixel = 0
toggleBtn.ZIndex = 3
toggleBtn.AutoButtonColor = false

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

-- Keybind
local keybindLabel = Instance.new("TextLabel")
keybindLabel.Parent = mainFrame
keybindLabel.Size = UDim2.new(0, 60, 0, 18)
keybindLabel.Position = UDim2.new(0, 10, 0, 82)
keybindLabel.BackgroundTransparency = 1
keybindLabel.Text = "Keybind:"
keybindLabel.TextColor3 = THEME_MUTED
keybindLabel.Font = Enum.Font.GothamMedium
keybindLabel.TextStrokeTransparency = 1
keybindLabel.TextSize = 10
keybindLabel.TextXAlignment = Enum.TextXAlignment.Left
keybindLabel.ZIndex = 3

local keybindBox = Instance.new("TextBox")
keybindBox.Parent = mainFrame
keybindBox.Size = UDim2.new(0, 58, 0, 20)
keybindBox.Position = UDim2.new(1, -68, 0, 81)
keybindBox.BackgroundColor3 = THEME_PANEL
keybindBox.Text = tostring(toggleKey):gsub("Enum.KeyCode.", "")
keybindBox.TextColor3 = THEME_TEXT
keybindBox.Font = Enum.Font.GothamBold
keybindBox.TextStrokeTransparency = 1
keybindBox.TextSize = 11
keybindBox.BorderSizePixel = 0
keybindBox.ZIndex = 3
keybindBox.ClearTextOnFocus = false

local keybindCorner = Instance.new("UICorner")
keybindCorner.CornerRadius = UDim.new(0, 5)
keybindCorner.Parent = keybindBox

-- Floating Button 👻 (hidden by default) - pojok kanan, 15px dari tepi kanan, di bawah topbar Roblox
local FLOATING_POS = UDim2.new(1, -57, 0, 70)

local floatingBtn = Instance.new("TextButton")
floatingBtn.Name = "FloatingButton"
floatingBtn.Parent = screenGui
floatingBtn.Size = UDim2.new(0, 42, 0, 42)
floatingBtn.Position = FLOATING_POS
floatingBtn.BackgroundColor3 = THEME_BG
floatingBtn.Text = "👻"
floatingBtn.TextSize = 20
floatingBtn.Font = Enum.Font.GothamBold
floatingBtn.TextColor3 = THEME_TEXT
floatingBtn.TextStrokeTransparency = 1
floatingBtn.BorderSizePixel = 0
floatingBtn.Visible = false
floatingBtn.Active = true
floatingBtn.AutoButtonColor = false
floatingBtn.ZIndex = 10

local floatingCorner = Instance.new("UICorner")
floatingCorner.CornerRadius = UDim.new(1, 12)
floatingCorner.Parent = floatingBtn


-- Minimize / Restore Logic
minimizeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    -- Floating selalu muncul di pojok kanan atas
    floatingBtn.Position = FLOATING_POS
    floatingBtn.Visible = true
end)

local floatingDragged = false
floatingBtn.MouseButton1Click:Connect(function()
    if floatingDragged then return end
    floatingBtn.Visible = false
    mainFrame.Visible = true
end)

-- Keybind change
keybindBox.FocusLost:Connect(function()
    local upper = string.upper(keybindBox.Text)
    local ok = pcall(function()
        toggleKey = Enum.KeyCode[upper]
    end)
    if ok then
        keybindBox.Text = upper
    else
        keybindBox.Text = tostring(toggleKey):gsub("Enum.KeyCode.", "")
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == toggleKey then
        setInvisible(not isInvisible, toggleBtn)
    end
end)

-- Drag for MainFrame
local dragging = false
local dragInput = nil
local dragStart = nil
local frameStartPosition = nil

local function moveFrame(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(
        frameStartPosition.X.Scale,
        frameStartPosition.X.Offset + delta.X,
        frameStartPosition.Y.Scale,
        frameStartPosition.Y.Offset + delta.Y
    )
end

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStartPosition = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

-- Drag for Floating Button
local fDragging = false
local fDragInput = nil
local fDragStart = nil
local fStartPos = nil

floatingBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fDragging = true
        floatingDragged = false
        fDragStart = input.Position
        fStartPos = floatingBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                fDragging = false
                task.wait(0.05)
                floatingDragged = false
            end
        end)
    end
end)

floatingBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        fDragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        moveFrame(input)
    end
    if input == fDragInput and fDragging then
        local delta = input.Position - fDragStart
        if delta.Magnitude > 5 then
            floatingDragged = true
        end
        floatingBtn.Position = UDim2.new(
            fStartPos.X.Scale,
            fStartPos.X.Offset + delta.X,
            fStartPos.Y.Scale,
            fStartPos.Y.Offset + delta.Y
        )
    end
end)

-- Hover effects
closeButton.MouseEnter:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.15), {
        BackgroundColor3 = Color3.fromRGB(200, 50, 50),
        TextColor3 = Color3.fromRGB(255, 255, 255),
    }):Play()
end)

closeButton.MouseLeave:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.15), {
        BackgroundColor3 = THEME_PANEL2,
        TextColor3 = THEME_MUTED,
    }):Play()
end)

minimizeButton.MouseEnter:Connect(function()
    TweenService:Create(minimizeButton, TweenInfo.new(0.15), {
        BackgroundColor3 = THEME_STROKE,
    }):Play()
end)

minimizeButton.MouseLeave:Connect(function()
    TweenService:Create(minimizeButton, TweenInfo.new(0.15), {
        BackgroundColor3 = THEME_PANEL2,
    }):Play()
end)

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    setInvisible(false, toggleBtn)
end)

toggleBtn.MouseEnter:Connect(function()
    if not isInvisible then
        TweenService:Create(toggleBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(55, 55, 55),
        }):Play()
    end
end)

toggleBtn.MouseLeave:Connect(function()
    if not isInvisible then
        TweenService:Create(toggleBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = THEME_PANEL2,
        }):Play()
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    setInvisible(not isInvisible, toggleBtn)
end)

LocalPlayer.CharacterAdded:Connect(function()
    if isInvisible then
        setInvisible(false, toggleBtn)
    end
end)
