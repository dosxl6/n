local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Variables
local isRecording = false
local isPlaying = false
local isAutoRepeat = false
local isSingleAutoPlay = false
local isPausedRecording = false
local isPausedPlaying = false
local currentRecording = {}
local recordings = {}
local recordingName = ""
local fileName = "SiextherAutoWalk.json"
local recordConnection = nil
local playConnection = nil
local pausedFrameIndex = 1
local currentReorderFrame = nil
local savedPosition = nil
local currentFrameIndex = 0
local showRecordingsList = false
local isMinimized = false
local currentAutoPlayRecording = nil
local preventRecordStop = false

-- Modern Color Scheme
local colors = {
    background = Color3.fromRGB(43, 62, 91),
    surface = Color3.fromRGB(43, 62, 91),
    surfaceLight = Color3.fromRGB(43, 62, 91),
    accent = Color3.fromRGB(70, 130, 255),
    accentHover = Color3.fromRGB(90, 150, 255),
    text = Color3.fromRGB(245, 245, 250),
    textDim = Color3.fromRGB(180, 191, 210),
    success = Color3.fromRGB(34, 197, 94),
    warning = Color3.fromRGB(251, 146, 60),
    danger = Color3.fromRGB(239, 68, 68),
    stroke = Color3.fromRGB(70, 130, 255),
    buttonDark = Color3.fromRGB(219, 232, 255),
    purple = Color3.fromRGB(168, 85, 247),
}

-- Helper functions
local function serializeCFrame(cf)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    return {x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22}
end

local function deserializeCFrame(data)
    return CFrame.new(unpack(data))
end

local function serializeVector3(v)
    return {v.X, v.Y, v.Z}
end

local function deserializeVector3(data)
    return Vector3.new(data[1] or 0, data[2] or 0, data[3] or 0)
end

local function loadRecordings()
    local success, result = pcall(function()
        return readfile(fileName)
    end)
    
    if success then
        local decoded = HttpService:JSONDecode(result)
        recordings = decoded or {}
        print("Loaded recordings:", #recordings, "recordings found")
    else
        recordings = {}
        print("No existing recordings found, starting fresh")
    end
end

local function saveRecordings()
    local encoded = HttpService:JSONEncode(recordings)
    writefile(fileName, encoded)
    print("Recordings saved to", fileName)
end

local function addStroke(element, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or colors.stroke
    stroke.Thickness = thickness or 2
    stroke.Transparency = 0
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = element
    return stroke
end

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoWalkRecorder"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Toggle Button
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 45, 0, 45)
toggleButton.Position = UDim2.new(0, 20, 0.5, -25)
toggleButton.BackgroundColor3 = colors.buttonDark
toggleButton.Text = "🎥"
toggleButton.TextColor3 = colors.accent
toggleButton.TextSize = 24
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Draggable = true
toggleButton.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 12)
toggleCorner.Parent = toggleButton

-- Main Frame (Made Larger)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 280, 0, 260)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -130)
mainFrame.BackgroundColor3 = colors.background
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

addStroke(mainFrame, colors.stroke, 2)

-- Top Bar
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 32)
topBar.BackgroundColor3 = colors.surface
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SIEXTHER AUTO WALK"
titleLabel.TextColor3 = colors.accent
titleLabel.TextSize = 12
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -33, 0, 4)
closeBtn.BackgroundColor3 = colors.danger
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 10
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 1, -40)
contentFrame.Position = UDim2.new(0, 10, 0, 36)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- Recording Name Input
local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(1, 0, 0, 18)
nameLabel.Position = UDim2.new(0, 0, 0, 0)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = "Nama Rekaman:"
nameLabel.TextColor3 = colors.text
nameLabel.TextSize = 10
nameLabel.Font = Enum.Font.Gotham
nameLabel.TextXAlignment = Enum.TextXAlignment.Left
nameLabel.Parent = contentFrame

local nameInput = Instance.new("TextBox")
nameInput.Size = UDim2.new(1, 0, 0, 28)
nameInput.Position = UDim2.new(0, 0, 0, 20)
nameInput.BackgroundColor3 = colors.surface
nameInput.Text = ""
nameInput.PlaceholderText = "Masukkan nama..."
nameInput.PlaceholderColor3 = colors.textDim
nameInput.TextColor3 = colors.text
nameInput.TextSize = 10
nameInput.Font = Enum.Font.Gotham
nameInput.BorderSizePixel = 0
nameInput.Parent = contentFrame

local nameCorner = Instance.new("UICorner")
nameCorner.CornerRadius = UDim.new(0, 6)
nameCorner.Parent = nameInput

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 22)
statusLabel.Position = UDim2.new(0, 0, 0, 52)
statusLabel.BackgroundColor3 = colors.surface
statusLabel.Text = "Status: Siap"
statusLabel.TextColor3 = colors.success
statusLabel.TextSize = 10
statusLabel.Font = Enum.Font.GothamBold
statusLabel.BorderSizePixel = 0
statusLabel.Parent = contentFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 6)
statusCorner.Parent = statusLabel

-- Record Button
local recordBtn = Instance.new("TextButton")
recordBtn.Size = UDim2.new(0.31, -2, 0, 32)
recordBtn.Position = UDim2.new(0, 0, 0, 78)
recordBtn.BackgroundColor3 = colors.danger
recordBtn.Text = "🔴 REC"
recordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
recordBtn.TextSize = 10
recordBtn.Font = Enum.Font.GothamBold
recordBtn.BorderSizePixel = 0
recordBtn.Parent = contentFrame

local recordCorner = Instance.new("UICorner")
recordCorner.CornerRadius = UDim.new(0, 6)
recordCorner.Parent = recordBtn

-- Pause Button
local pauseBtn = Instance.new("TextButton")
pauseBtn.Size = UDim2.new(0.31, -2, 0, 32)
pauseBtn.Position = UDim2.new(0.34, 0, 0, 78)
pauseBtn.BackgroundColor3 = colors.warning
pauseBtn.Text = "⏸"
pauseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
pauseBtn.TextSize = 12
pauseBtn.Font = Enum.Font.GothamBold
pauseBtn.Visible = false
pauseBtn.BorderSizePixel = 0
pauseBtn.Parent = contentFrame

local pauseCorner = Instance.new("UICorner")
pauseCorner.CornerRadius = UDim.new(0, 6)
pauseCorner.Parent = pauseBtn

-- Stop Button
local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0.31, -2, 0, 32)
stopBtn.Position = UDim2.new(0.68, 0, 0, 78)
stopBtn.BackgroundColor3 = colors.surfaceLight
stopBtn.Text = "⏹"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 12
stopBtn.Font = Enum.Font.GothamBold
stopBtn.BorderSizePixel = 0
stopBtn.Parent = contentFrame

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 6)
stopCorner.Parent = stopBtn

-- Frame Navigation Container
local navContainer = Instance.new("Frame")
navContainer.Name = "NavContainer"
navContainer.Size = UDim2.new(1, 0, 0, 32)
navContainer.Position = UDim2.new(0, 0, 0, 114)
navContainer.BackgroundTransparency = 1
navContainer.Visible = true
navContainer.Parent = contentFrame

-- Previous Button
local prevBtn = Instance.new("TextButton")
prevBtn.Size = UDim2.new(0.48, -2, 1, 0)
prevBtn.Position = UDim2.new(0, 0, 0, 0)
prevBtn.BackgroundColor3 = colors.surfaceLight
prevBtn.Text = "◀ CUT"
prevBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
prevBtn.TextSize = 12
prevBtn.Font = Enum.Font.GothamBold
prevBtn.BorderSizePixel = 0
prevBtn.Parent = navContainer

local prevCorner = Instance.new("UICorner")
prevCorner.CornerRadius = UDim.new(0, 6)
prevCorner.Parent = prevBtn

-- Respawn Protection Button (Next Button diganti)
local nextBtn = Instance.new("TextButton")
nextBtn.Size = UDim2.new(0.48, -2, 1, 0)
nextBtn.Position = UDim2.new(0.52, 0, 0, 0)
nextBtn.BackgroundColor3 = colors.surfaceLight
nextBtn.Text = "💀 OFF"
nextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nextBtn.TextSize = 10
nextBtn.Font = Enum.Font.GothamBold
nextBtn.BorderSizePixel = 0
nextBtn.Parent = navContainer

local nextCorner = Instance.new("UICorner")
nextCorner.CornerRadius = UDim.new(0, 6)
nextCorner.Parent = nextBtn

-- Auto Repeat Button
local autoRepeatBtn = Instance.new("TextButton")
autoRepeatBtn.Size = UDim2.new(1, 0, 0, 32)
autoRepeatBtn.Position = UDim2.new(0, 0, 0, 150)
autoRepeatBtn.BackgroundColor3 = colors.surfaceLight
autoRepeatBtn.Text = "AUTO PLAY ALL"
autoRepeatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
autoRepeatBtn.TextSize = 11
autoRepeatBtn.Font = Enum.Font.GothamBold
autoRepeatBtn.BorderSizePixel = 0
autoRepeatBtn.Parent = contentFrame

local autoRepeatCorner = Instance.new("UICorner")
autoRepeatCorner.CornerRadius = UDim.new(0, 6)
autoRepeatCorner.Parent = autoRepeatBtn

-- Toggle List Button
local toggleListBtn = Instance.new("TextButton")
toggleListBtn.Size = UDim2.new(1, 0, 0, 32)
toggleListBtn.Position = UDim2.new(0, 0, 0, 186)
toggleListBtn.BackgroundColor3 = colors.surfaceLight
toggleListBtn.Text = "DAFTAR REKAMAN ▶"
toggleListBtn.TextColor3 = colors.text
toggleListBtn.TextSize = 11
toggleListBtn.Font = Enum.Font.GothamBold
toggleListBtn.BorderSizePixel = 0
toggleListBtn.Parent = contentFrame

local toggleListCorner = Instance.new("UICorner")
toggleListCorner.CornerRadius = UDim.new(0, 6)
toggleListCorner.Parent = toggleListBtn

-- Recordings List Frame (Made Larger)
local recordingsListFrame = Instance.new("Frame")
recordingsListFrame.Name = "RecordingsListFrame"
recordingsListFrame.Size = UDim2.new(0, 280, 0, 260)
recordingsListFrame.Position = UDim2.new(1, 8, 0, 0)
recordingsListFrame.BackgroundColor3 = colors.background
recordingsListFrame.BorderSizePixel = 0
recordingsListFrame.Visible = false
recordingsListFrame.Parent = mainFrame

local listFrameCorner = Instance.new("UICorner")
listFrameCorner.CornerRadius = UDim.new(0, 12)
listFrameCorner.Parent = recordingsListFrame

addStroke(recordingsListFrame, colors.stroke, 2)

-- List Header
local listHeader = Instance.new("TextLabel")
listHeader.Size = UDim2.new(1, 0, 0, 26)
listHeader.Position = UDim2.new(0, 0, 0, 0)
listHeader.BackgroundColor3 = colors.surface
listHeader.Text = "Daftar Rekaman"
listHeader.TextColor3 = colors.accent
listHeader.TextSize = 11
listHeader.Font = Enum.Font.GothamBold
listHeader.BorderSizePixel = 0
listHeader.Parent = recordingsListFrame

local listHeaderCorner = Instance.new("UICorner")
listHeaderCorner.CornerRadius = UDim.new(0, 12)
listHeaderCorner.Parent = listHeader

-- Recordings ScrollFrame
local recordingsScroll = Instance.new("ScrollingFrame")
recordingsScroll.Size = UDim2.new(1, -16, 1, -34)
recordingsScroll.Position = UDim2.new(0, 8, 0, 28)
recordingsScroll.BackgroundColor3 = colors.surface
recordingsScroll.BorderSizePixel = 0
recordingsScroll.ScrollBarThickness = 4
recordingsScroll.ScrollBarImageColor3 = colors.accent
recordingsScroll.Parent = recordingsListFrame

local scrollCorner = Instance.new("UICorner")
scrollCorner.CornerRadius = UDim.new(0, 6)
scrollCorner.Parent = recordingsScroll

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = recordingsScroll

-- Functions
local function updateStatus(text, color)
    statusLabel.Text = "Status: " .. text
    statusLabel.TextColor3 = color
end

local function closeAllReorderFrames()
    if currentReorderFrame then
        currentReorderFrame.Visible = false
        currentReorderFrame = nil
    end
end

local function jumpToFrame(targetIndex)
    if not isPausedRecording or #currentRecording.frames == 0 then
        return
    end
    
    targetIndex = math.clamp(targetIndex, 1, #currentRecording.frames)
    currentFrameIndex = targetIndex
    
    local frame = currentRecording.frames[targetIndex]
    if frame and rootPart then
        rootPart.CFrame = deserializeCFrame(frame.rotation)
        rootPart.Velocity = deserializeVector3(frame.velocity)
    end
    
    local framesToRemove = #currentRecording.frames - currentFrameIndex
    if framesToRemove > 0 then
        for i = 1, framesToRemove do
            table.remove(currentRecording.frames)
        end
    end
    
    updateStatus("Frame: " .. currentFrameIndex .. "/" .. #currentRecording.frames, colors.warning)
end

local function refreshRecordingsList()
    for _, child in ipairs(recordingsScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    for i, rec in ipairs(recordings) do
        local recFrame = Instance.new("Frame")
        recFrame.Size = UDim2.new(1, -8, 0, 30)
        recFrame.BackgroundColor3 = colors.surfaceLight
        recFrame.BorderSizePixel = 0
        recFrame.Parent = recordingsScroll
        
        local recCorner = Instance.new("UICorner")
        recCorner.CornerRadius = UDim.new(0, 6)
        recCorner.Parent = recFrame

        local recLabel = Instance.new("TextLabel")
        recLabel.Size = UDim2.new(1, -140, 1, 0)
        recLabel.Position = UDim2.new(0, 6, 0, 0)
        recLabel.BackgroundTransparency = 1
        recLabel.Text = rec.name
        recLabel.TextColor3 = colors.text
        recLabel.TextSize = 9
        recLabel.Font = Enum.Font.Gotham
        recLabel.TextXAlignment = Enum.TextXAlignment.Left
        recLabel.TextTruncate = Enum.TextTruncate.AtEnd
        recLabel.Parent = recFrame

        -- Menu Button
        local menuBtn = Instance.new("TextButton")
        menuBtn.Size = UDim2.new(0, 24, 0, 20)
        menuBtn.Position = UDim2.new(1, -134, 0.5, -10)
        menuBtn.BackgroundColor3 = colors.surface
        menuBtn.Text = "↑↓"
        menuBtn.TextColor3 = colors.accent
        menuBtn.TextSize = 11
        menuBtn.Font = Enum.Font.GothamBold
        menuBtn.BorderSizePixel = 0
        menuBtn.Parent = recFrame

        local menuCorner = Instance.new("UICorner")
        menuCorner.CornerRadius = UDim.new(0, 5)
        menuCorner.Parent = menuBtn

        -- Reorder Frame
        local reorderFrame = Instance.new("Frame")
        reorderFrame.Name = "ReorderFrame"
        reorderFrame.Size = UDim2.new(0, 22, 0, 44)
        reorderFrame.Position = UDim2.new(1, -158, 0.5, -22)
        reorderFrame.BackgroundColor3 = colors.surface
        reorderFrame.BorderSizePixel = 0
        reorderFrame.Visible = false
        reorderFrame.ZIndex = 10
        reorderFrame.Parent = recFrame

        local reorderCorner = Instance.new("UICorner")
        reorderCorner.CornerRadius = UDim.new(0, 5)
        reorderCorner.Parent = reorderFrame

        -- Up Button
        local upBtn = Instance.new("TextButton")
        upBtn.Size = UDim2.new(1, 0, 0, 20)
        upBtn.Position = UDim2.new(0, 0, 0, 0)
        upBtn.BackgroundColor3 = colors.success
        upBtn.Text = "↑"
        upBtn.TextColor3 = colors.text
        upBtn.TextSize = 14
        upBtn.Font = Enum.Font.GothamBold
        upBtn.ZIndex = 11
        upBtn.BorderSizePixel = 0
        upBtn.Parent = reorderFrame

        local upCorner = Instance.new("UICorner")
        upCorner.CornerRadius = UDim.new(0, 4)
        upCorner.Parent = upBtn

        -- Down Button
        local downBtn = Instance.new("TextButton")
        downBtn.Size = UDim2.new(1, 0, 0, 20)
        downBtn.Position = UDim2.new(0, 0, 0, 22)
        downBtn.BackgroundColor3 = colors.danger
        downBtn.Text = "↓"
        downBtn.TextColor3 = colors.text
        downBtn.TextSize = 14
        downBtn.Font = Enum.Font.GothamBold
        downBtn.ZIndex = 11
        downBtn.BorderSizePixel = 0
        downBtn.Parent = reorderFrame

        local downCorner = Instance.new("UICorner")
        downCorner.CornerRadius = UDim.new(0, 4)
        downCorner.Parent = downBtn

        -- Auto Play Single Button
        local autoPlaySingleBtn = Instance.new("TextButton")
        autoPlaySingleBtn.Size = UDim2.new(0, 32, 0, 20)
        autoPlaySingleBtn.Position = UDim2.new(1, -104, 0.5, -10)
        autoPlaySingleBtn.BackgroundColor3 = colors.surface
        autoPlaySingleBtn.Text = "🔁"
        autoPlaySingleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        autoPlaySingleBtn.TextSize = 11
        autoPlaySingleBtn.Font = Enum.Font.GothamBold
        autoPlaySingleBtn.BorderSizePixel = 0
        autoPlaySingleBtn.Parent = recFrame

        local autoPlaySingleCorner = Instance.new("UICorner")
        autoPlaySingleCorner.CornerRadius = UDim.new(0, 5)
        autoPlaySingleCorner.Parent = autoPlaySingleBtn

        -- Play Button
        local playBtn = Instance.new("TextButton")
        playBtn.Size = UDim2.new(0, 32, 0, 20)
        playBtn.Position = UDim2.new(1, -70, 0.5, -10)
        playBtn.BackgroundColor3 = colors.surface
        playBtn.Text = "PLAY"
        playBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        playBtn.TextSize = 11
        playBtn.Font = Enum.Font.GothamBold
        playBtn.BorderSizePixel = 0
        playBtn.Parent = recFrame

        local playCorner = Instance.new("UICorner")
        playCorner.CornerRadius = UDim.new(0, 5)
        playCorner.Parent = playBtn

        -- Delete Button
        local deleteBtn = Instance.new("TextButton")
        deleteBtn.Size = UDim2.new(0, 32, 0, 20)
        deleteBtn.Position = UDim2.new(1, -36, 0.5, -10)
        deleteBtn.BackgroundColor3 = colors.surface
        deleteBtn.Text = "HAPUS"
        deleteBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
        deleteBtn.TextSize = 11
        deleteBtn.Font = Enum.Font.GothamBold
        deleteBtn.BorderSizePixel = 0
        deleteBtn.Parent = recFrame

        local deleteCorner = Instance.new("UICorner")
        deleteCorner.CornerRadius = UDim.new(0, 5)
        deleteCorner.Parent = deleteBtn

        -- Events
        menuBtn.MouseButton1Click:Connect(function()
            if currentReorderFrame == reorderFrame then
                reorderFrame.Visible = false
                currentReorderFrame = nil
            else
                closeAllReorderFrames()
                reorderFrame.Visible = true
                currentReorderFrame = reorderFrame
            end
        end)

        upBtn.MouseButton1Click:Connect(function()
            if i > 1 then
                local temp = recordings[i]
                recordings[i] = recordings[i - 1]
                recordings[i - 1] = temp
                saveRecordings()
                refreshRecordingsList()
                updateStatus("↑ Dinaikkan", colors.success)
            end
        end)

        downBtn.MouseButton1Click:Connect(function()
            if i < #recordings then
                local temp = recordings[i]
                recordings[i] = recordings[i + 1]
                recordings[i + 1] = temp
                saveRecordings()
                refreshRecordingsList()
                updateStatus("↓ Diturunkan", colors.success)
            end
        end)

        -- Auto Play Single Event
        autoPlaySingleBtn.MouseButton1Click:Connect(function()
            if isSingleAutoPlay and currentAutoPlayRecording == rec then
                isSingleAutoPlay = false
                currentAutoPlayRecording = nil
                isPlaying = false
                autoPlaySingleBtn.BackgroundColor3 = colors.purple
                updateStatus("Auto Play Stop", colors.warning)
            else
                if isRecording or isPlaying or isAutoRepeat then
                    updateStatus("Stop aktivitas lain!", colors.danger)
                    return
                end
                
                isSingleAutoPlay = true
                currentAutoPlayRecording = rec
                autoPlaySingleBtn.BackgroundColor3 = colors.danger
                
                spawn(function()
                    local loopCount = 0
                    while isSingleAutoPlay and currentAutoPlayRecording == rec do
                        loopCount = loopCount + 1
                        updateStatus("Loop " .. loopCount .. ": " .. rec.name, colors.purple)
                        playRecording(rec)
                        while isPlaying do
                            wait(0.1)
                        end
                        if not isSingleAutoPlay or currentAutoPlayRecording ~= rec then
                            break
                        end
                        wait(1)
                    end
                    autoPlaySingleBtn.BackgroundColor3 = colors.purple
                end)
            end
        end)

        playBtn.MouseButton1Click:Connect(function()
            if not isPlaying and not isRecording and not isAutoRepeat and not isSingleAutoPlay then
                playRecording(rec)
            end
        end)

        deleteBtn.MouseButton1Click:Connect(function()
            if isSingleAutoPlay and currentAutoPlayRecording == rec then
                isSingleAutoPlay = false
                currentAutoPlayRecording = nil
            end
            table.remove(recordings, i)
            saveRecordings()
            refreshRecordingsList()
            updateStatus("Dihapus", colors.warning)
        end)
    end
    
    recordingsScroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 5)
end

local function startRecording()
    if nameInput.Text == "" then
        updateStatus("Masukkan nama!", colors.danger)
        return
    end
    
    isRecording = true
    isPausedRecording = false
    currentFrameIndex = 0
    currentRecording = {
        name = nameInput.Text,
        startPosition = serializeCFrame(rootPart.CFrame),
        frames = {}
    }
    updateStatus("Rekam... Frame: 0", colors.danger)
    recordBtn.BackgroundColor3 = colors.surfaceLight
    pauseBtn.Visible = true
    pauseBtn.Text = "⏸"
    pauseBtn.BackgroundColor3 = colors.warning
    navContainer.Visible = true
    
    recordConnection = RunService.Heartbeat:Connect(function()
        if not isRecording then
            recordConnection:Disconnect()
            return
        end
        
        if isPausedRecording then
            return
        end
        
        currentFrameIndex = currentFrameIndex + 1
        
        local currentState = humanoid:GetState()
        local frameData = {
            position = serializeVector3(rootPart.CFrame.Position),
            rotation = serializeCFrame(rootPart.CFrame),
            velocity = serializeVector3(rootPart.Velocity),
            humanoidState = currentState.Value
        }
        table.insert(currentRecording.frames, frameData)
        
        if currentFrameIndex % 10 == 0 then
            updateStatus("Rekam... " .. currentFrameIndex, colors.danger)
        end
    end)
end

local function togglePauseRecording()
    if isRecording then
        isPausedRecording = not isPausedRecording
        
        if isPausedRecording then
            pauseBtn.Text = "▶"
            pauseBtn.BackgroundColor3 = colors.success
            navContainer.Visible = true
            updateStatus("Pause: " .. currentFrameIndex, colors.warning)
        else
            pauseBtn.Text = "⏸"
            pauseBtn.BackgroundColor3 = colors.warning
            navContainer.Visible = true
            updateStatus("Lanjut... " .. #currentRecording.frames, colors.danger)
        end
    elseif isPlaying then
        isPausedPlaying = not isPausedPlaying
        
        if isPausedPlaying then
            pauseBtn.Text = "▶"
            pauseBtn.BackgroundColor3 = colors.success
            updateStatus("Play Pause", colors.warning)
        else
            pauseBtn.Text = "⏸"
            pauseBtn.BackgroundColor3 = colors.warning
            updateStatus("Putar...", colors.accent)
        end
    end
end

local function stopRecording()
    if isRecording then
        isRecording = false
        isPausedRecording = false
        navContainer.Visible = true
        
        if recordConnection then
            recordConnection:Disconnect()
        end
        
        if #currentRecording.frames > 0 then
            table.insert(recordings, currentRecording)
            saveRecordings()
            refreshRecordingsList()
            updateStatus("Tersimpan: " .. #currentRecording.frames .. " frame", colors.success)
        else
            updateStatus("Kosong", colors.warning)
        end
        
        recordBtn.BackgroundColor3 = colors.danger
        pauseBtn.Visible = false
        nameInput.Text = ""
        currentFrameIndex = 0
    end
    
    if isPlaying then
        isPlaying = false
        isPausedPlaying = false
        if playConnection then
            playConnection:Disconnect()
        end
        pauseBtn.Visible = false
        updateStatus("Dihentikan", colors.warning)
    end
    
    if isAutoRepeat then
        isAutoRepeat = false
        autoRepeatBtn.BackgroundColor3 = colors.accent
        autoRepeatBtn.Text = "AUTO PLAY ALL"
    end
    
    if isSingleAutoPlay then
        isSingleAutoPlay = false
        currentAutoPlayRecording = nil
        refreshRecordingsList()
    end
end

-- ============================================
-- PLAYBACK FUNCTION - 2 LOGIC BERBEDA
-- ============================================
function playRecording(rec)
    if isRecording or isPlaying then
        return
    end
    
    isPlaying = true
    isPausedPlaying = false
    pausedFrameIndex = 1
    
    character = player.Character
    if not character then
        return
    end
    
    humanoid = character:FindFirstChild("Humanoid")
    rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then
        isPlaying = false
        return
    end
    
    pauseBtn.Visible = true
    pauseBtn.Text = "⏸"
    pauseBtn.BackgroundColor3 = colors.warning
    updateStatus("Mulai: " .. rec.name, colors.accent)
    
    rootPart.CFrame = deserializeCFrame(rec.startPosition)
    wait(0.1)
    
    -- ============================================
    -- DUA LOGIC BERBEDA UNTUK PLAYBACK
    -- ============================================
    
    if preventRecordStop then
        -- ============================================
        -- LOGIC 1: RESPAWN PROTECTION ON
        -- Playback TIDAK STOP saat respawn, TUNGGU character kembali
        -- ============================================
        playConnection = RunService.Heartbeat:Connect(function()
            character = player.Character
            
            -- Tunggu character respawn, JANGAN STOP
            if not character then
                return
            end
            
            humanoid = character:FindFirstChild("Humanoid")
            rootPart = character:FindFirstChild("HumanoidRootPart")
            
            -- Tunggu humanoid/rootPart ready
            if not humanoid or not rootPart then
                return
            end
            
            -- Stop hanya jika playback selesai 100%
            if not isPlaying or pausedFrameIndex > #rec.frames then
                playConnection:Disconnect()
                isPlaying = false
                pauseBtn.Visible = false
                if not isAutoRepeat and not isSingleAutoPlay then
                    updateStatus("Selesai", colors.success)
                end
                return
            end
            
            if isPausedPlaying then
                return
            end
            
            local frame = rec.frames[pausedFrameIndex]
            rootPart.CFrame = deserializeCFrame(frame.rotation)
            rootPart.Velocity = deserializeVector3(frame.velocity)
            
            if frame.humanoidState then
                local targetState = Enum.HumanoidStateType:FromValue(frame.humanoidState)
                local currentState = humanoid:GetState()
                
                if currentState ~= targetState then
                    humanoid:ChangeState(targetState)
                end
            end
            
            pausedFrameIndex = pausedFrameIndex + 1
            
            if pausedFrameIndex % 30 == 0 then
                updateStatus("Putar... " .. math.floor((pausedFrameIndex/#rec.frames)*100) .. "%", colors.accent)
            end
        end)
        
    else
        -- ============================================
        -- LOGIC 2: RESPAWN PROTECTION OFF
        -- Playback STOP saat respawn (NORMAL MODE)
        -- ============================================
        playConnection = RunService.Heartbeat:Connect(function()
            character = player.Character
            
            -- STOP jika character hilang
            if not character then
                playConnection:Disconnect()
                isPlaying = false
                pauseBtn.Visible = false
                return
            end
            
            humanoid = character:FindFirstChild("Humanoid")
            rootPart = character:FindFirstChild("HumanoidRootPart")
            
            -- STOP jika tidak ada humanoid/rootPart
            if not isPlaying or pausedFrameIndex > #rec.frames or not humanoid or not rootPart then
                playConnection:Disconnect()
                isPlaying = false
                pauseBtn.Visible = false
                if not isAutoRepeat and not isSingleAutoPlay then
                    updateStatus("Selesai", colors.success)
                end
                return
            end
            
            if isPausedPlaying then
                return
            end
            
            local frame = rec.frames[pausedFrameIndex]
            rootPart.CFrame = deserializeCFrame(frame.rotation)
            rootPart.Velocity = deserializeVector3(frame.velocity)
            
            if frame.humanoidState then
                local targetState = Enum.HumanoidStateType:FromValue(frame.humanoidState)
                local currentState = humanoid:GetState()
                
                if currentState ~= targetState then
                    humanoid:ChangeState(targetState)
                end
            end
            
            pausedFrameIndex = pausedFrameIndex + 1
            
            if pausedFrameIndex % 30 == 0 then
                updateStatus("Putar... " .. math.floor((pausedFrameIndex/#rec.frames)*100) .. "%", colors.accent)
            end
        end)
    end
end

local function autoRepeatRecordings()
    if isRecording or isPlaying or #recordings == 0 then
        if #recordings == 0 then
            updateStatus("Tidak ada rekaman", colors.warning)
        end
        return
    end
    
    isAutoRepeat = true
    autoRepeatBtn.BackgroundColor3 = colors.danger
    autoRepeatBtn.Text = "STOP ALL"
    
    spawn(function()
        local loopCount = 0
        while isAutoRepeat do
            loopCount = loopCount + 1
            for i, rec in ipairs(recordings) do
                if not isAutoRepeat then
                    break
                end
                updateStatus("Loop " .. loopCount .. ": " .. rec.name, colors.purple)
                playRecording(rec)
                while isPlaying do
                    wait(0.1)
                end
                if not isAutoRepeat then
                    break
                end
                wait(1)
            end
            if not isAutoRepeat then
                break
            end
            wait(2)
        end
    end)
end

local function toggleRecordingsList()
    showRecordingsList = not showRecordingsList
    recordingsListFrame.Visible = showRecordingsList
    
    if showRecordingsList then
        toggleListBtn.Text = "TUTUP ◀"
        toggleListBtn.BackgroundColor3 = colors.accent
    else
        toggleListBtn.Text = "DAFTAR REKAMAN ▶"
        toggleListBtn.BackgroundColor3 = colors.surfaceLight
    end
end

local function toggleMainFrame()
    isMinimized = not isMinimized
    mainFrame.Visible = not isMinimized
    
    if isMinimized then
        toggleButton.BackgroundColor3 = colors.surfaceLight
        recordingsListFrame.Visible = false
        showRecordingsList = false
    else
        toggleButton.BackgroundColor3 = colors.buttonDark
    end
end

-- Button Events
recordBtn.MouseButton1Click:Connect(function()
    if not isRecording then
        startRecording()
    end
end)

pauseBtn.MouseButton1Click:Connect(function()
    togglePauseRecording()
end)

stopBtn.MouseButton1Click:Connect(function()
    stopRecording()
end)

prevBtn.MouseButton1Click:Connect(function()
    if isPausedRecording and currentFrameIndex > 1 then
        jumpToFrame(currentFrameIndex - 10)
    end
end)

nextBtn.MouseButton1Click:Connect(function()
    preventRecordStop = not preventRecordStop
    
    if preventRecordStop then
        nextBtn.BackgroundColor3 = colors.success
        nextBtn.Text = "🛡 ON"
        updateStatus("Respawn Protection: ON", colors.success)
    else
        nextBtn.BackgroundColor3 = colors.surfaceLight
        nextBtn.Text = "💀 OFF"
        updateStatus("Respawn Protection: OFF", colors.textDim)
    end
end)

autoRepeatBtn.MouseButton1Click:Connect(function()
    if isAutoRepeat then
        isAutoRepeat = false
        isPlaying = false
        autoRepeatBtn.BackgroundColor3 = colors.accent
        autoRepeatBtn.Text = "AUTO PLAY ALL"
        updateStatus("Auto Stop", colors.warning)
    else
        if isSingleAutoPlay then
            updateStatus("Stop single auto dulu!", colors.danger)
            return
        end
        autoRepeatRecordings()
    end
end)

toggleListBtn.MouseButton1Click:Connect(function()
    toggleRecordingsList()
end)

toggleButton.MouseButton1Click:Connect(function()
    toggleMainFrame()
end)

closeBtn.MouseButton1Click:Connect(function()
    stopRecording()
    screenGui:Destroy()
end)

player.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootPart = char:WaitForChild("HumanoidRootPart")
    
    -- Jika Respawn Protection aktif, jangan stop recording
    if isRecording and not preventRecordStop then
        isRecording = false
        isPausedRecording = false
        navContainer.Visible = true
        if recordConnection then
            recordConnection:Disconnect()
        end
        recordBtn.BackgroundColor3 = colors.danger
        pauseBtn.Visible = false
        updateStatus("Stop (Respawn)", colors.warning)
    elseif isRecording and preventRecordStop then
        -- Recording tetap jalan, update status saja
        updateStatus("Rekam... (Respawned) " .. currentFrameIndex, colors.danger)
    end
    
    if isAutoRepeat then
        updateStatus("Auto: Respawn...", colors.purple)
    end
    
    if isSingleAutoPlay then
        updateStatus("Single Auto: Respawn...", colors.purple)
    end
end)

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        closeAllReorderFrames()
    end
end)

-- Initialize
loadRecordings()
refreshRecordingsList()

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/a.lua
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
			{ Name = "AutoWalkRecorder", Mode = "full" },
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
