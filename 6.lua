local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DayCycleChanger"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main Frame (Dark Modern)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 280, 0, 320)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

-- Title
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SIEXTHER SKY"
Title.TextColor3 = Color3.fromRGB(70, 130, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -64, 0.5, -14)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.Parent = Header

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 7)
MinimizeCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 7)
CloseCorner.Parent = CloseBtn

-- Minimized Button
local MinimizedBtn = Instance.new("TextButton")
MinimizedBtn.Name = "MinimizedBtn"
MinimizedBtn.Size = UDim2.new(0, 41, 0, 41)
MinimizedBtn.Position = UDim2.new(1, -70, 0.5, -22)
MinimizedBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
MinimizedBtn.Text = "🌤️"
MinimizedBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizedBtn.TextSize = 20
MinimizedBtn.Font = Enum.Font.GothamBold
MinimizedBtn.BorderSizePixel = 0
MinimizedBtn.Visible = false
MinimizedBtn.Active = true
MinimizedBtn.Draggable = true
MinimizedBtn.AutoButtonColor = false
MinimizedBtn.Parent = ScreenGui


local MinimizedCorner = Instance.new("UICorner")
MinimizedCorner.CornerRadius = UDim.new(0, 12)
MinimizedCorner.Parent = MinimizedBtn


-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -24, 1, -52)
ContentFrame.Position = UDim2.new(0, 12, 0, 46)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Info Label
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Name = "InfoLabel"
InfoLabel.Size = UDim2.new(1, 0, 0, 18)
InfoLabel.Position = UDim2.new(0, 0, 0, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "SAAT INI: Default"
InfoLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
InfoLabel.TextSize = 12
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.Parent = ContentFrame

-- Scroll Frame for Options (Grid Layout)
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Size = UDim2.new(1, 0, 1, -25)
ScrollFrame.Position = UDim2.new(0, 0, 0, 22)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = ContentFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 8)
ScrollCorner.Parent = ScrollFrame

-- Grid Layout (2 kolom, compact)
local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.5, -6, 0, 55)
GridLayout.CellPadding = UDim2.new(0, 4, 0, 4)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = ScrollFrame

local ScrollPadding = Instance.new("UIPadding")
ScrollPadding.PaddingTop = UDim.new(0, 8)
ScrollPadding.PaddingBottom = UDim.new(0, 8)
ScrollPadding.PaddingLeft = UDim.new(0, 8)
ScrollPadding.PaddingRight = UDim.new(0, 8)
ScrollPadding.Parent = ScrollFrame

-- Day Cycle Presets
local presets = {
    {
        name = "☀️ Pagi",
        shortName = "Pagi",
        emoji = "☀️",
        timeOfDay = 7,
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(255, 200, 150),
            ColorShift_Bottom = Color3.fromRGB(255, 230, 200),
            OutdoorAmbient = Color3.fromRGB(180, 180, 180),
            Ambient = Color3.fromRGB(150, 150, 150),
            FogColor = Color3.fromRGB(200, 220, 255),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 7
        }
    },
    {
        name = "🌞 Siang",
        shortName = "Siang",
        emoji = "🌞",
        timeOfDay = 12,
        settings = {
            Brightness = 3,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        }
    },
    {
        name = "🌅 Sore",
        shortName = "Sore",
        emoji = "🌅",
        timeOfDay = 18,
        settings = {
            Brightness = 1.5,
            ColorShift_Top = Color3.fromRGB(255, 100, 50),
            ColorShift_Bottom = Color3.fromRGB(255, 150, 100),
            OutdoorAmbient = Color3.fromRGB(150, 100, 80),
            Ambient = Color3.fromRGB(120, 80, 60),
            FogColor = Color3.fromRGB(255, 150, 100),
            FogEnd = 80000,
            FogStart = 0,
            ClockTime = 18
        }
    },
    {
        name = "🌙 Malam",
        shortName = "Malam",
        emoji = "🌙",
        timeOfDay = 0,
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(0, 0, 50),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 30),
            OutdoorAmbient = Color3.fromRGB(50, 50, 80),
            Ambient = Color3.fromRGB(30, 30, 50),
            FogColor = Color3.fromRGB(20, 20, 40),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 0
        }
    },
    {
        name = "🌧️ Hujan",
        shortName = "Hujan",
        emoji = "🌧️",
        timeOfDay = 14,
        settings = {
            Brightness = 1,
            ColorShift_Top = Color3.fromRGB(100, 100, 120),
            ColorShift_Bottom = Color3.fromRGB(80, 80, 100),
            OutdoorAmbient = Color3.fromRGB(100, 100, 110),
            Ambient = Color3.fromRGB(80, 80, 90),
            FogColor = Color3.fromRGB(150, 150, 160),
            FogEnd = 40000,
            FogStart = 0,
            ClockTime = 14
        },
        effects = {"rain"}
    },
    {
        name = "❄️ Salju",
        shortName = "Salju",
        emoji = "❄️",
        timeOfDay = 10,
        settings = {
            Brightness = 2.5,
            ColorShift_Top = Color3.fromRGB(200, 220, 255),
            ColorShift_Bottom = Color3.fromRGB(220, 230, 255),
            OutdoorAmbient = Color3.fromRGB(180, 200, 220),
            Ambient = Color3.fromRGB(160, 180, 200),
            FogColor = Color3.fromRGB(230, 240, 255),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 10
        },
        effects = {"snow"}
    },
    {
        name = "🌫️ Kabut",
        shortName = "Kabut",
        emoji = "🌫️",
        timeOfDay = 6,
        settings = {
            Brightness = 0.8,
            ColorShift_Top = Color3.fromRGB(180, 180, 190),
            ColorShift_Bottom = Color3.fromRGB(160, 160, 170),
            OutdoorAmbient = Color3.fromRGB(120, 120, 130),
            Ambient = Color3.fromRGB(100, 100, 110),
            FogColor = Color3.fromRGB(200, 200, 210),
            FogEnd = 200,
            FogStart = 0,
            ClockTime = 6
        },
        effects = {"fog"}
    },
    {
        name = "⛈️ Badai",
        shortName = "Badai",
        emoji = "⛈️",
        timeOfDay = 15,
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(50, 50, 70),
            ColorShift_Bottom = Color3.fromRGB(30, 30, 50),
            OutdoorAmbient = Color3.fromRGB(60, 60, 80),
            Ambient = Color3.fromRGB(40, 40, 60),
            FogColor = Color3.fromRGB(80, 80, 100),
            FogEnd = 25000,
            FogStart = 0,
            ClockTime = 15
        },
        effects = {"rain", "wind"}
    },
    {
        name = "🌆 Sunset",
        shortName = "Sunset",
        emoji = "🌆",
        timeOfDay = 19,
        settings = {
            Brightness = 1,
            ColorShift_Top = Color3.fromRGB(255, 80, 0),
            ColorShift_Bottom = Color3.fromRGB(255, 120, 50),
            OutdoorAmbient = Color3.fromRGB(130, 70, 50),
            Ambient = Color3.fromRGB(100, 60, 40),
            FogColor = Color3.fromRGB(255, 100, 50),
            FogEnd = 70000,
            FogStart = 0,
            ClockTime = 19
        }
    },
    {
        name = "🔄 Random",
        shortName = "Random",
        emoji = "🔄",
        timeOfDay = 12,
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        },
        effects = {"random_cycle"}
    }
}

-- Variables
local currentPreset = nil
local activeEffects = {}
local auroraConnection = nil
local randomCycleRunning = false
local randomCycleConnection = nil
local activeButton = nil

-- Random cycle presets
local cyclePresets = {
    {
        name = "Pagi",
        settings = {
            Brightness = 2,
            ColorShift_Top = Color3.fromRGB(255, 200, 150),
            ColorShift_Bottom = Color3.fromRGB(255, 230, 200),
            OutdoorAmbient = Color3.fromRGB(180, 180, 180),
            Ambient = Color3.fromRGB(150, 150, 150),
            FogColor = Color3.fromRGB(200, 220, 255),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 7
        }
    },
    {
        name = "Siang",
        settings = {
            Brightness = 3,
            ColorShift_Top = Color3.fromRGB(0, 0, 0),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
            OutdoorAmbient = Color3.fromRGB(127, 127, 127),
            Ambient = Color3.fromRGB(100, 100, 100),
            FogColor = Color3.fromRGB(191, 191, 191),
            FogEnd = 100000,
            FogStart = 0,
            ClockTime = 12
        }
    },
    {
        name = "Sore",
        settings = {
            Brightness = 1.5,
            ColorShift_Top = Color3.fromRGB(255, 100, 50),
            ColorShift_Bottom = Color3.fromRGB(255, 150, 100),
            OutdoorAmbient = Color3.fromRGB(150, 100, 80),
            Ambient = Color3.fromRGB(120, 80, 60),
            FogColor = Color3.fromRGB(255, 150, 100),
            FogEnd = 80000,
            FogStart = 0,
            ClockTime = 18
        }
    },
    {
        name = "Malam",
        settings = {
            Brightness = 0.5,
            ColorShift_Top = Color3.fromRGB(0, 0, 50),
            ColorShift_Bottom = Color3.fromRGB(0, 0, 30),
            OutdoorAmbient = Color3.fromRGB(50, 50, 80),
            Ambient = Color3.fromRGB(30, 30, 50),
            FogColor = Color3.fromRGB(20, 20, 40),
            FogEnd = 50000,
            FogStart = 0,
            ClockTime = 0
        }
    }
}

-- Function to clear effects
local function clearEffects()
    for _, effect in ipairs(activeEffects) do
        if effect and effect.Parent then
            effect:Destroy()
        end
    end
    activeEffects = {}
    
    if auroraConnection then
        auroraConnection:Disconnect()
        auroraConnection = nil
    end
    
    if randomCycleConnection then
        randomCycleConnection:Disconnect()
        randomCycleConnection = nil
        randomCycleRunning = false
    end
end

-- Function to create rain effect
local function createRainEffect()
    local rain = Instance.new("ParticleEmitter")
    rain.Name = "RainEffect"
    rain.Texture = "rbxasset://textures/particles/smoke_main.dds"
    rain.Color = ColorSequence.new(Color3.fromRGB(150, 180, 200))
    rain.Size = NumberSequence.new(0.3)
    rain.Transparency = NumberSequence.new(0.5)
    rain.Lifetime = NumberRange.new(1, 2)
    rain.Rate = 300
    rain.Speed = NumberRange.new(50, 80)
    rain.SpreadAngle = Vector2.new(10, 10)
    rain.VelocityInheritance = -0.5
    rain.Acceleration = Vector3.new(0, -100, 0)
    rain.Parent = workspace.CurrentCamera
    
    table.insert(activeEffects, rain)
    return rain
end

-- Function to create snow effect
local function createSnowEffect()
    local snow = Instance.new("ParticleEmitter")
    snow.Name = "SnowEffect"
    snow.Texture = "rbxasset://textures/particles/smoke_main.dds"
    snow.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
    snow.Size = NumberSequence.new(0.2, 0.4)
    snow.Transparency = NumberSequence.new(0)
    snow.Lifetime = NumberRange.new(5, 8)
    snow.Rate = 100
    snow.Speed = NumberRange.new(5, 10)
    snow.SpreadAngle = Vector2.new(20, 20)
    snow.Rotation = NumberRange.new(0, 360)
    snow.RotSpeed = NumberRange.new(-50, 50)
    snow.VelocityInheritance = -0.3
    snow.Acceleration = Vector3.new(0, -5, 0)
    snow.Parent = workspace.CurrentCamera
    
    table.insert(activeEffects, snow)
    return snow
end

-- Function to create fog effect
local function createFogEffect()
    for i = 1, 3 do
        local fog = Instance.new("ParticleEmitter")
        fog.Name = "FogEffect_" .. i
        fog.Texture = "rbxasset://textures/particles/smoke_main.dds"
        fog.Color = ColorSequence.new(Color3.fromRGB(219, 232, 255))
        fog.Size = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 20),
            NumberSequenceKeypoint.new(0.5, 30),
            NumberSequenceKeypoint.new(1, 40)
        }
        fog.Transparency = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 0.8),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 1)
        }
        fog.Lifetime = NumberRange.new(8, 12)
        fog.Rate = 15
        fog.Speed = NumberRange.new(2, 5)
        fog.SpreadAngle = Vector2.new(180, 180)
        fog.Rotation = NumberRange.new(0, 360)
        fog.RotSpeed = NumberRange.new(-10, 10)
        fog.VelocityInheritance = -0.2
        fog.Acceleration = Vector3.new(0, 0.5, 0)
        fog.Parent = workspace.CurrentCamera
        
        table.insert(activeEffects, fog)
    end
end

-- Function to start random cycle
local function startRandomCycle()
    randomCycleRunning = true
    
    local function applyCyclePreset(cyclePreset)
        local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        
        for property, value in pairs(cyclePreset.settings) do
            if Lighting:FindFirstChild(property) or property == "ClockTime" or property == "Brightness" or property == "Ambient" or property == "OutdoorAmbient" or property == "FogEnd" or property == "FogStart" or property == "FogColor" or property == "ColorShift_Top" or property == "ColorShift_Bottom" then
                local tween = TweenService:Create(Lighting, tweenInfo, {[property] = value})
                tween:Play()
            end
        end
        
        InfoLabel.Text = "Random Cycle: " .. cyclePreset.name
    end
    
    spawn(function()
        local currentIndex = 1
        
        while randomCycleRunning do
            applyCyclePreset(cyclePresets[currentIndex])
            wait(300)
            
            currentIndex = currentIndex + 1
            if currentIndex > #cyclePresets then
                currentIndex = 1
            end
        end
    end)
end

-- Function to apply preset
local function applyPreset(preset)
    clearEffects()
    
    local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    
    for property, value in pairs(preset.settings) do
        if Lighting:FindFirstChild(property) or property == "ClockTime" or property == "Brightness" or property == "Ambient" or property == "OutdoorAmbient" or property == "FogEnd" or property == "FogStart" or property == "FogColor" or property == "ColorShift_Top" or property == "ColorShift_Bottom" then
            local tween = TweenService:Create(Lighting, tweenInfo, {[property] = value})
            tween:Play()
        end
    end
    
    if preset.effects then
        task.wait(0.5)
        
        for _, effect in ipairs(preset.effects) do
            if effect == "rain" then
                createRainEffect()
            elseif effect == "snow" then
                createSnowEffect()
            elseif effect == "fog" then
                createFogEffect()
            elseif effect == "random_cycle" then
                startRandomCycle()
            end
        end
    end
    
    currentPreset = preset.name
    if not randomCycleRunning then
        InfoLabel.Text = "SAAT INI: " .. preset.shortName
    end
end

-- Function to create preset button (Dark Modern)
local function createPresetButton(preset, index)
    local PresetBtn = Instance.new("TextButton")
    PresetBtn.Name = "Preset_" .. index
    PresetBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    PresetBtn.BorderSizePixel = 0
    PresetBtn.Text = ""
    PresetBtn.AutoButtonColor = false
    PresetBtn.LayoutOrder = index
    PresetBtn.Parent = ScrollFrame
    
    local PresetCorner = Instance.new("UICorner")
    PresetCorner.CornerRadius = UDim.new(0, 8)
    PresetCorner.Parent = PresetBtn
    
    -- Emoji
    local EmojiLabel = Instance.new("TextLabel")
    EmojiLabel.Size = UDim2.new(1, 0, 0, 24)
    EmojiLabel.Position = UDim2.new(0, 0, 0, 4)
    EmojiLabel.BackgroundTransparency = 1
    EmojiLabel.Text = preset.emoji
    EmojiLabel.TextSize = 20
    EmojiLabel.Font = Enum.Font.GothamBold
    EmojiLabel.Parent = PresetBtn
    
    -- Name
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -8, 0, 18)
    NameLabel.Position = UDim2.new(0, 4, 0, 30)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = preset.shortName
    NameLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
    NameLabel.TextSize = 10
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Center
    NameLabel.Parent = PresetBtn
    
    -- Click event
    PresetBtn.MouseButton1Click:Connect(function()
        -- Reset previous active button
        if activeButton and activeButton ~= PresetBtn then
            activeButton.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        end
        
        -- Set new active button
        activeButton = PresetBtn
        PresetBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        
        applyPreset(preset)
    end)
    
    -- Hover effect
    PresetBtn.MouseEnter:Connect(function()
        if activeButton ~= PresetBtn then
            PresetBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
        end
    end)
    
    PresetBtn.MouseLeave:Connect(function()
        if activeButton ~= PresetBtn then
            PresetBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
        end
    end)
    
    return PresetBtn
end

-- Create all preset buttons
for i, preset in ipairs(presets) do
    createPresetButton(preset, i)
end

-- Update canvas size
task.wait(0.1)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#presets / 2) * 59 + 16)

-- Minimize/Maximize
local function minimizeGUI()
    MainFrame.Visible = false
    MinimizedBtn.Visible = true
end

local function maximizeGUI()
    MinimizedBtn.Visible = false
    MainFrame.Visible = true
end

MinimizeBtn.MouseButton1Click:Connect(function()
    minimizeGUI()
end)

MinimizedBtn.MouseButton1Click:Connect(function()
    maximizeGUI()
end)

-- Close Button
CloseBtn.MouseButton1Click:Connect(function()
    clearEffects()
    ScreenGui:Destroy()
end)

-- Cleanup on player leaving
LocalPlayer.AncestryChanged:Connect(function()
    if not LocalPlayer:IsDescendantOf(game) then
        clearEffects()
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
-- File: n-main/6.lua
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
			{ Name = "DayCycleChanger", Mode = "full" },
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
