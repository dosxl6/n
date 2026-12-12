local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoTranslateGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main Frame (Lebih Kecil & Modern)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 240, 0, 150)
MainFrame.Position = UDim2.new(0.5, -120, 0.5, -75)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Blue Sky Stroke (Outer Frame Only)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 2
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 32)
Header.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 10)
HeaderFix.Position = UDim2.new(0, 0, 1, -10)
HeaderFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

-- Title
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SIEXTHER TRANSLATE"
Title.TextColor3 = Color3.fromRGB(70, 130, 255)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 24, 0, 24)
MinimizeBtn.Position = UDim2.new(1, -54, 0.5, -12)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = Color3.fromRGB(180, 191, 210)
MinimizeBtn.TextSize = 14
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.Parent = Header

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 6)
MinimizeCorner.Parent = MinimizeBtn

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
CloseBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Hover Effects for Buttons
MinimizeBtn.MouseEnter:Connect(function()
    MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

MinimizeBtn.MouseLeave:Connect(function()
    MinimizeBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

CloseBtn.MouseEnter:Connect(function()
    CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
end)

CloseBtn.MouseLeave:Connect(function()
    CloseBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

-- Minimized Button
local MinimizedBtn = Instance.new("TextButton")
MinimizedBtn.Name = "MinimizedBtn"
MinimizedBtn.Size = UDim2.new(0, 38, 0, 38)
MinimizedBtn.Position = UDim2.new(1, -60, 0.5, -19)
MinimizedBtn.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MinimizedBtn.Text = "🌐"
MinimizedBtn.TextColor3 = Color3.fromRGB(70, 130, 255)
MinimizedBtn.TextSize = 18
MinimizedBtn.Font = Enum.Font.GothamBold
MinimizedBtn.BorderSizePixel = 0
MinimizedBtn.Visible = false
MinimizedBtn.Active = true
MinimizedBtn.Draggable = true
MinimizedBtn.AutoButtonColor = true
MinimizedBtn.Parent = ScreenGui

local MinimizedCorner = Instance.new("UICorner")
MinimizedCorner.CornerRadius = UDim.new(0, 10)
MinimizedCorner.Parent = MinimizedBtn

local MinimizedStroke = Instance.new("UIStroke")
MinimizedStroke.Color = Color3.fromRGB(70, 130, 255)
MinimizedStroke.Thickness = 2
MinimizedStroke.Parent = MinimizedBtn

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -16, 1, -40)
ContentFrame.Position = UDim2.new(0, 8, 0, 36)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Settings
local Settings = {
    TargetLanguage = "en",
    LanguageName = "English",
    LanguageFlag = "🇬🇧"
}

-- Info Label
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Name = "InfoLabel"
InfoLabel.Size = UDim2.new(1, 0, 0, 18)
InfoLabel.Position = UDim2.new(0, 0, 0, 2)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "🇮🇩 Indonesian → 🇬🇧 English"
InfoLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
InfoLabel.TextSize = 11
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.Parent = ContentFrame

-- Input Box
local InputBox = Instance.new("TextBox")
InputBox.Name = "InputBox"
InputBox.Size = UDim2.new(1, 0, 0, 42)
InputBox.Position = UDim2.new(0, 0, 0, 22)
InputBox.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
InputBox.Text = ""
InputBox.TextColor3 = Color3.fromRGB(220, 220, 230)
InputBox.TextSize = 12
InputBox.Font = Enum.Font.Gotham
InputBox.PlaceholderText = "Ketik pesan disini..."
InputBox.PlaceholderColor3 = Color3.fromRGB(176, 189, 211)
InputBox.TextWrapped = true
InputBox.TextXAlignment = Enum.TextXAlignment.Left
InputBox.TextYAlignment = Enum.TextYAlignment.Top
InputBox.ClearTextOnFocus = false
InputBox.MultiLine = true
InputBox.BorderSizePixel = 0
InputBox.Parent = ContentFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 8)
InputCorner.Parent = InputBox

-- Translate & Send Button (Kiri - Lebih Besar)
local TranslateBtn = Instance.new("TextButton")
TranslateBtn.Name = "TranslateBtn"
TranslateBtn.Size = UDim2.new(0.62, -2, 0, 34)
TranslateBtn.Position = UDim2.new(0, 0, 0, 70)
TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
TranslateBtn.Text = "TRANSLATE"
TranslateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TranslateBtn.TextSize = 12
TranslateBtn.Font = Enum.Font.GothamBold
TranslateBtn.BorderSizePixel = 0
TranslateBtn.AutoButtonColor = false
TranslateBtn.Parent = ContentFrame

local TranslateCorner = Instance.new("UICorner")
TranslateCorner.CornerRadius = UDim.new(0, 8)
TranslateCorner.Parent = TranslateBtn

-- Language Button (Kanan - Lebih Kecil)
local LanguageBtn = Instance.new("TextButton")
LanguageBtn.Name = "LanguageBtn"
LanguageBtn.Size = UDim2.new(0.38, -2, 0, 34)
LanguageBtn.Position = UDim2.new(0.62, 4, 0, 70)
LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
LanguageBtn.Text = "🇬🇧 EN"
LanguageBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
LanguageBtn.TextSize = 12
LanguageBtn.Font = Enum.Font.GothamSemibold
LanguageBtn.BorderSizePixel = 0
LanguageBtn.AutoButtonColor = false
LanguageBtn.Parent = ContentFrame

local LanguageCorner = Instance.new("UICorner")
LanguageCorner.CornerRadius = UDim.new(0, 8)
LanguageCorner.Parent = LanguageBtn

-- Button Hover Effects
TranslateBtn.MouseEnter:Connect(function()
    TranslateBtn.BackgroundColor3 = Color3.fromRGB(85, 145, 255)
end)

TranslateBtn.MouseLeave:Connect(function()
    TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
end)

LanguageBtn.MouseEnter:Connect(function()
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

LanguageBtn.MouseLeave:Connect(function()
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

-- Language Selection Frame (Hidden by default)
local LanguageFrame = Instance.new("Frame")
LanguageFrame.Name = "LanguageFrame"
LanguageFrame.Size = UDim2.new(0, 220, 0, 240)
LanguageFrame.Position = UDim2.new(0.5, -110, 0.5, -120)
LanguageFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
LanguageFrame.BorderSizePixel = 0
LanguageFrame.Visible = false
LanguageFrame.Parent = ScreenGui

local LanguageFrameCorner = Instance.new("UICorner")
LanguageFrameCorner.CornerRadius = UDim.new(0, 12)
LanguageFrameCorner.Parent = LanguageFrame

local LanguageFrameStroke = Instance.new("UIStroke")
LanguageFrameStroke.Color = Color3.fromRGB(70, 130, 255)
LanguageFrameStroke.Thickness = 2
LanguageFrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
LanguageFrameStroke.Parent = LanguageFrame

-- Language Frame Header
local LangHeader = Instance.new("Frame")
LangHeader.Name = "LangHeader"
LangHeader.Size = UDim2.new(1, 0, 0, 32)
LangHeader.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
LangHeader.BorderSizePixel = 0
LangHeader.Parent = LanguageFrame

local LangHeaderCorner = Instance.new("UICorner")
LangHeaderCorner.CornerRadius = UDim.new(0, 12)
LangHeaderCorner.Parent = LangHeader

local LangHeaderFix = Instance.new("Frame")
LangHeaderFix.Size = UDim2.new(1, 0, 0, 10)
LangHeaderFix.Position = UDim2.new(0, 0, 1, -10)
LangHeaderFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
LangHeaderFix.BorderSizePixel = 0
LangHeaderFix.Parent = LangHeader

local LangTitle = Instance.new("TextLabel")
LangTitle.Name = "LangTitle"
LangTitle.Size = UDim2.new(1, -36, 1, 0)
LangTitle.Position = UDim2.new(0, 10, 0, 0)
LangTitle.BackgroundTransparency = 1
LangTitle.Text = "PILIH BAHASA"
LangTitle.TextColor3 = Color3.fromRGB(70, 130, 255)
LangTitle.TextSize = 13
LangTitle.Font = Enum.Font.GothamBold
LangTitle.TextXAlignment = Enum.TextXAlignment.Left
LangTitle.Parent = LangHeader

local LangCloseBtn = Instance.new("TextButton")
LangCloseBtn.Name = "LangCloseBtn"
LangCloseBtn.Size = UDim2.new(0, 24, 0, 24)
LangCloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
LangCloseBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
LangCloseBtn.Text = "X"
LangCloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
LangCloseBtn.TextSize = 12
LangCloseBtn.Font = Enum.Font.GothamBold
LangCloseBtn.BorderSizePixel = 0
LangCloseBtn.AutoButtonColor = false
LangCloseBtn.Parent = LangHeader

local LangCloseCorner = Instance.new("UICorner")
LangCloseCorner.CornerRadius = UDim.new(0, 6)
LangCloseCorner.Parent = LangCloseBtn

LangCloseBtn.MouseEnter:Connect(function()
    LangCloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
end)

LangCloseBtn.MouseLeave:Connect(function()
    LangCloseBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

-- Scroll Frame for Languages
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Size = UDim2.new(1, -16, 1, -42)
ScrollFrame.Position = UDim2.new(0, 8, 0, 36)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.Parent = LanguageFrame

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 8)
ScrollCorner.Parent = ScrollFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 4)
UIListLayout.Parent = ScrollFrame

-- Language List
local languages = {
    {code = "en", name = "English", flag = "🇬🇧", short = "EN"},
    {code = "es", name = "Spanish", flag = "🇪🇸", short = "ES"},
    {code = "fr", name = "French", flag = "🇫🇷", short = "FR"},
    {code = "de", name = "German", flag = "🇩🇪", short = "DE"},
    {code = "it", name = "Italian", flag = "🇮🇹", short = "IT"},
    {code = "pt", name = "Portuguese", flag = "🇵🇹", short = "PT"},
    {code = "ru", name = "Russian", flag = "🇷🇺", short = "RU"},
    {code = "ja", name = "Japanese", flag = "🇯🇵", short = "JP"},
    {code = "ko", name = "Korean", flag = "🇰🇷", short = "KR"},
    {code = "zh-CN", name = "Chinese", flag = "🇨🇳", short = "CN"},
    {code = "ms-MY", name = "Malaysia", flag = "🇲🇾", short = "MY"},
    {code = "ar", name = "Arabic", flag = "🇸🇦", short = "AR"},
    {code = "hi", name = "Hindi", flag = "🇮🇳", short = "HI"},
    {code = "th", name = "Thai", flag = "🇹🇭", short = "TH"},
    {code = "vi", name = "Vietnamese", flag = "🇻🇳", short = "VN"},
    {code = "nl", name = "Dutch", flag = "🇳🇱", short = "NL"},
    {code = "pl", name = "Polish", flag = "🇵🇱", short = "PL"},
    {code = "tr", name = "Turkish", flag = "🇹🇷", short = "TR"},
    {code = "jw", name = "Jawa", flag = "🇦🇶", short = "JV"},
    {code = "su", name = "Sunda", flag = "🏳️‍⚧️", short = "SU"},
}

-- Create Language Buttons
for i, lang in ipairs(languages) do
    local LangOptionBtn = Instance.new("TextButton")
    LangOptionBtn.Name = "Lang_" .. lang.code
    LangOptionBtn.Size = UDim2.new(1, -8, 0, 32)
    LangOptionBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    LangOptionBtn.Text = lang.flag .. " " .. lang.name
    LangOptionBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
    LangOptionBtn.TextSize = 12
    LangOptionBtn.Font = Enum.Font.Gotham
    LangOptionBtn.BorderSizePixel = 0
    LangOptionBtn.AutoButtonColor = false
    LangOptionBtn.Parent = ScrollFrame
    
    local LangOptionCorner = Instance.new("UICorner")
    LangOptionCorner.CornerRadius = UDim.new(0, 6)
    LangOptionCorner.Parent = LangOptionBtn
    
    -- Click event
    LangOptionBtn.MouseButton1Click:Connect(function()
        Settings.TargetLanguage = lang.code
        Settings.LanguageName = lang.name
        Settings.LanguageFlag = lang.flag
        Settings.LanguageShort = lang.short
        
        LanguageBtn.Text = lang.flag .. " " .. lang.short
        InfoLabel.Text = "🇮🇩 Indonesian → " .. lang.flag .. " " .. lang.name
        
        -- Visual feedback
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        task.wait(0.15)
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
        
        -- Close language frame
        LanguageFrame.Visible = false
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    end)
    
    -- Hover effect
    LangOptionBtn.MouseEnter:Connect(function()
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    end)
    
    LangOptionBtn.MouseLeave:Connect(function()
        LangOptionBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    end)
end

-- Update ScrollFrame canvas size
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 8)

-- Language Button Click
LanguageBtn.MouseButton1Click:Connect(function()
    LanguageFrame.Visible = not LanguageFrame.Visible
    
    if LanguageFrame.Visible then
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    else
        LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
    end
end)

-- Language Close Button
LangCloseBtn.MouseButton1Click:Connect(function()
    LanguageFrame.Visible = false
    LanguageBtn.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
end)

-- Google Translate API Function
local function translateWithAPI(text, sourceLang, targetLang)
    local success, result = pcall(function()
        local encodedText = HttpService:UrlEncode(text)
        
        local url = string.format(
            "https://translate.googleapis.com/translate_a/single?client=gtx&sl=%s&tl=%s&dt=t&q=%s",
            sourceLang,
            targetLang,
            encodedText
        )
        
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        if data and data[1] then
            local translatedText = ""
            for _, segment in ipairs(data[1]) do
                if segment[1] then
                    translatedText = translatedText .. segment[1]
                end
            end
            return translatedText
        end
        
        return nil
    end)
    
    if success and result then
        return result
    else
        warn("Translation failed:", result)
        return nil
    end
end

-- Alternative: MyMemory Translation API (backup)
local function translateWithMyMemory(text, sourceLang, targetLang)
    local success, result = pcall(function()
        local encodedText = HttpService:UrlEncode(text)
        
        local url = string.format(
            "https://api.mymemory.translated.net/get?q=%s&langpair=%s|%s",
            encodedText,
            sourceLang,
            targetLang
        )
        
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        if data and data.responseData and data.responseData.translatedText then
            return data.responseData.translatedText
        end
        
        return nil
    end)
    
    if success and result then
        return result
    else
        warn("MyMemory translation failed:", result)
        return nil
    end
end

-- Main translation function with fallbacks
local function translateText(text)
    local translated = translateWithAPI(text, "id", Settings.TargetLanguage)
    
    if translated then
        return translated
    end
    
    translated = translateWithMyMemory(text, "id", Settings.TargetLanguage)
    
    if translated then
        return translated
    end
    
    return text
end

-- Send Chat Function
local function sendChat(message)
    if message and message ~= "" then
        pcall(function()
            local TextChatService = game:GetService("TextChatService")
            local chatChannel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
            
            if chatChannel then
                chatChannel:SendAsync(message)
            else
                game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, "All")
            end
        end)
    end
end

-- Translate & Send Button Click
TranslateBtn.MouseButton1Click:Connect(function()
    local indonesianText = InputBox.Text
    
    if indonesianText and indonesianText ~= "" then
        TranslateBtn.Text = "Tunggu..."
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
        
        local englishText = translateText(indonesianText)
        
        if englishText and englishText ~= indonesianText then
            TranslateBtn.Text = "Mengirim..."
            sendChat(englishText)
            
            task.wait(0.5)
            
            TranslateBtn.Text = "Terkirim!"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(40, 200, 100)
            task.wait(1)
            TranslateBtn.Text = "TRANSLATE"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
            
            InputBox.Text = ""
        else
            TranslateBtn.Text = "GAGAL!"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
            task.wait(1.5)
            TranslateBtn.Text = "TRANSLATE"
            TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
        end
    else
        TranslateBtn.Text = "TEKS KOSONG"
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        task.wait(1)
        TranslateBtn.Text = "TRANSLATE"
        TranslateBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
    end
end)

-- Enter key to send
InputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        TranslateBtn.MouseButton1Click:Fire()
    end
end)

-- Minimize/Maximize Functions
local function minimizeGUI()
    MainFrame.Visible = false
    MinimizedBtn.Visible = true
end

local function maximizeGUI()
    MinimizedBtn.Visible = false
    MainFrame.Visible = true
end

-- Minimize Button Click
MinimizeBtn.MouseButton1Click:Connect(function()
    minimizeGUI()
end)

-- Minimized Button Click
MinimizedBtn.MouseButton1Click:Connect(function()
    maximizeGUI()
end)

-- Close Button Click
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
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
-- File: n-main/o.lua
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
			{ Name = "AutoTranslateGUI", Mode = "full" },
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
