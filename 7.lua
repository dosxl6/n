

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernAudioScanner"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 280, 0, 280)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local outerStroke = Instance.new("UIStroke")
outerStroke.Color = Color3.fromRGB(70, 130, 255)
outerStroke.Thickness = 2
outerStroke.Parent = MainFrame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = MainFrame

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 28)
TitleBar.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(1, -70, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "SIEXTHER AUDIO SCANNER"
TitleLabel.TextColor3 = Color3.fromRGB(70, 130, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Close Button
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "Close"
CloseButton.Size = UDim2.new(0, 24, 0, 20)
CloseButton.Position = UDim2.new(1, -26, 0, 4)
CloseButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 13
CloseButton.BorderSizePixel = 0
CloseButton.Parent = TitleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = CloseButton

-- Minimize Button
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "Minimize"
MinimizeButton.Size = UDim2.new(0, 24, 0, 20)
MinimizeButton.Position = UDim2.new(1, -52, 0, 4)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(50, 130, 180)
MinimizeButton.Text = "–"
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 15
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Parent = TitleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = MinimizeButton

-- ScrollingFrame for Audio Logs
local LogsFrame = Instance.new("ScrollingFrame")
LogsFrame.Name = "Logs"
LogsFrame.Size = UDim2.new(1, -16, 1, -68)
LogsFrame.Position = UDim2.new(0, 8, 0, 34)
LogsFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
LogsFrame.BorderSizePixel = 0
LogsFrame.ScrollBarThickness = 4
LogsFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
LogsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
LogsFrame.Parent = MainFrame

local logsCorner = Instance.new("UICorner")
logsCorner.CornerRadius = UDim.new(0, 8)
logsCorner.Parent = LogsFrame

-- Scan Button
local ScanButton = Instance.new("TextButton")
ScanButton.Name = "Scan"
ScanButton.Size = UDim2.new(1, -16, 0, 28)
ScanButton.Position = UDim2.new(0, 8, 1, -33)
ScanButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
ScanButton.Text = "SCAN"
ScanButton.TextColor3 = Color3.fromRGB(180, 191, 210)
ScanButton.Font = Enum.Font.GothamBold
ScanButton.TextSize = 12
ScanButton.BorderSizePixel = 0
ScanButton.Parent = MainFrame

local scanCorner = Instance.new("UICorner")
scanCorner.CornerRadius = UDim.new(0, 6)
scanCorner.Parent = ScanButton

local scanStroke = Instance.new("UIStroke")
scanStroke.Color = Color3.fromRGB(55, 108, 211)
scanStroke.Thickness = 1
scanStroke.Parent = ScanButton

-- Loading Bar
local LoadBar = Instance.new("Frame")
LoadBar.Name = "Load"
LoadBar.Size = UDim2.new(0, 0, 0, 2)
LoadBar.Position = UDim2.new(0, 0, 0, 33)
LoadBar.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
LoadBar.BorderSizePixel = 0
LoadBar.Visible = false
LoadBar.Parent = MainFrame

-- Audio Item Template
local AudioTemplate = Instance.new("Frame")
AudioTemplate.Name = "Audio"
AudioTemplate.Size = UDim2.new(1, -10, 0, 26)
AudioTemplate.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
AudioTemplate.BorderSizePixel = 0
AudioTemplate.Visible = false
AudioTemplate.Parent = LogsFrame

local audioCorner = Instance.new("UICorner")
audioCorner.CornerRadius = UDim.new(0, 6)
audioCorner.Parent = AudioTemplate

local AudioIcon = Instance.new("TextLabel")
AudioIcon.Name = "Icon"
AudioIcon.Size = UDim2.new(0, 22, 0, 22)
AudioIcon.Position = UDim2.new(0, 3, 0.5, -11)
AudioIcon.BackgroundTransparency = 1
AudioIcon.Text = "🎵"
AudioIcon.TextSize = 16
AudioIcon.TextColor3 = Color3.fromRGB(135, 206, 250)
AudioIcon.Parent = AudioTemplate

local AudioLabel = Instance.new("TextLabel")
AudioLabel.Name = "TextLabel"
AudioLabel.Size = UDim2.new(1, -60, 1, 0)
AudioLabel.Position = UDim2.new(0, 28, 0, 0)
AudioLabel.BackgroundTransparency = 1
AudioLabel.Text = "Audio Name"
AudioLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
AudioLabel.Font = Enum.Font.Gotham
AudioLabel.TextSize = 10
AudioLabel.TextXAlignment = Enum.TextXAlignment.Left
AudioLabel.TextTruncate = Enum.TextTruncate.AtEnd
AudioLabel.Parent = AudioTemplate

local ClickButton = Instance.new("TextButton")
ClickButton.Name = "Click"
ClickButton.Size = UDim2.new(1, 0, 1, 0)
ClickButton.BackgroundTransparency = 1
ClickButton.Text = ""
ClickButton.Parent = AudioTemplate

-- Info Panel
local InfoPanel = Instance.new("Frame")
InfoPanel.Name = "Info"
InfoPanel.Size = UDim2.new(0, 280, 0, 240)
InfoPanel.Position = UDim2.new(0.5, -140, 0.5, -120)
InfoPanel.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
InfoPanel.BorderSizePixel = 0
InfoPanel.Visible = false
InfoPanel.Parent = ScreenGui

local infoStroke = Instance.new("UIStroke")
infoStroke.Color = Color3.fromRGB(70, 130, 255)
infoStroke.Thickness = 2
infoStroke.Parent = InfoPanel

local infoCorner = Instance.new("UICorner")
infoCorner.CornerRadius = UDim.new(0, 10)
infoCorner.Parent = InfoPanel

local InfoTitle = Instance.new("TextLabel")
InfoTitle.Size = UDim2.new(1, -35, 0, 26)
InfoTitle.Position = UDim2.new(0, 8, 0, 4)
InfoTitle.BackgroundTransparency = 1
InfoTitle.Text = "SIEXTHER AUDIO"
InfoTitle.TextColor3 = Color3.fromRGB(70, 130, 255)
InfoTitle.Font = Enum.Font.GothamBold
InfoTitle.TextSize = 12
InfoTitle.TextXAlignment = Enum.TextXAlignment.Left
InfoTitle.Parent = InfoPanel

local InfoClose = Instance.new("TextButton")
InfoClose.Name = "Close"
InfoClose.Size = UDim2.new(0, 22, 0, 22)
InfoClose.Position = UDim2.new(1, -26, 0, 4)
InfoClose.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
InfoClose.Text = "X"
InfoClose.TextColor3 = Color3.fromRGB(255, 255, 255)
InfoClose.Font = Enum.Font.GothamBold
InfoClose.TextSize = 12
InfoClose.BorderSizePixel = 0
InfoClose.Parent = InfoPanel

local infoCloseCorner = Instance.new("UICorner")
infoCloseCorner.CornerRadius = UDim.new(0, 6)
infoCloseCorner.Parent = InfoClose

local InfoText = Instance.new("TextLabel")
InfoText.Name = "TextLabel"
InfoText.Size = UDim2.new(1, -16, 0, 40)
InfoText.Position = UDim2.new(0, 8, 0, 34)
InfoText.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
InfoText.Text = ""
InfoText.TextColor3 = Color3.fromRGB(180, 191, 210)
InfoText.Font = Enum.Font.GothamBold
InfoText.TextSize = 11
InfoText.TextWrapped = true
InfoText.BorderSizePixel = 0
InfoText.Parent = InfoPanel

local infoTextCorner = Instance.new("UICorner")
infoTextCorner.CornerRadius = UDim.new(0, 6)
infoTextCorner.Parent = InfoText

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingTop = UDim.new(0, 8)
padding.Parent = InfoText

-- RGB Visualizer
local VisualizerFrame = Instance.new("Frame")
VisualizerFrame.Name = "Visualizer"
VisualizerFrame.Size = UDim2.new(1, -16, 0, 100)
VisualizerFrame.Position = UDim2.new(0, 8, 0, 82)
VisualizerFrame.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
VisualizerFrame.BorderSizePixel = 0
VisualizerFrame.Parent = InfoPanel

local vizCorner = Instance.new("UICorner")
vizCorner.CornerRadius = UDim.new(0, 6)
vizCorner.Parent = VisualizerFrame

local bars = {}
for i = 1, 20 do
	local bar = Instance.new("Frame")
	bar.Name = "Bar" .. i
	bar.Size = UDim2.new(0, 10, 0, 5)
	bar.Position = UDim2.new(0, (i-1) * 13 + 5, 1, -10)
	bar.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
	bar.BorderSizePixel = 0
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Parent = VisualizerFrame
	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 2)
	barCorner.Parent = bar
	bars[i] = bar
end

-- Button Container for Info Panel
local InfoButtonContainer = Instance.new("Frame")
InfoButtonContainer.Size = UDim2.new(1, -16, 0, 30)
InfoButtonContainer.Position = UDim2.new(0, 8, 1, -34)
InfoButtonContainer.BackgroundTransparency = 1
InfoButtonContainer.Parent = InfoPanel

local CopyButton = Instance.new("TextButton")
CopyButton.Name = "Copy"
CopyButton.Size = UDim2.new(0.31, 0, 1, 0)
CopyButton.Position = UDim2.new(0, 0, 0, 0)
CopyButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
CopyButton.Text = "COPY ID"
CopyButton.TextColor3 = Color3.fromRGB(180, 191, 210)
CopyButton.Font = Enum.Font.GothamBold
CopyButton.TextSize = 10
CopyButton.BorderSizePixel = 0
CopyButton.Parent = InfoButtonContainer
local copyCorner = Instance.new("UICorner")
copyCorner.CornerRadius = UDim.new(0, 6)
copyCorner.Parent = CopyButton
local copyStroke = Instance.new("UIStroke")
copyStroke.Color = Color3.fromRGB(55, 108, 211)
copyStroke.Thickness = 1
copyStroke.Parent = CopyButton

local ListenButton = Instance.new("TextButton")
ListenButton.Name = "Listen"
ListenButton.Size = UDim2.new(0.31, 0, 1, 0)
ListenButton.Position = UDim2.new(0.345, 0, 0, 0)
ListenButton.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
ListenButton.Text = "PLAY"
ListenButton.TextColor3 = Color3.fromRGB(180, 191, 210)
ListenButton.Font = Enum.Font.GothamBold
ListenButton.TextSize = 10
ListenButton.BorderSizePixel = 0
ListenButton.Parent = InfoButtonContainer
local listenCorner = Instance.new("UICorner")
listenCorner.CornerRadius = UDim.new(0, 6)
listenCorner.Parent = ListenButton
local listenStroke = Instance.new("UIStroke")
listenStroke.Color = Color3.fromRGB(55, 108, 211)
listenStroke.Thickness = 1
listenStroke.Parent = ListenButton

local DownloadButton = Instance.new("TextButton")
DownloadButton.Name = "Download"
DownloadButton.Size = UDim2.new(0.31, 0, 1, 0)
DownloadButton.Position = UDim2.new(0.69, 0, 0, 0)
DownloadButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
DownloadButton.Text = "UNDUH"
DownloadButton.TextColor3 = Color3.fromRGB(180, 191, 210)
DownloadButton.Font = Enum.Font.GothamBold
DownloadButton.TextSize = 10
DownloadButton.BorderSizePixel = 0
DownloadButton.Parent = InfoButtonContainer
local downloadCorner = Instance.new("UICorner")
downloadCorner.CornerRadius = UDim.new(0, 6)
downloadCorner.Parent = DownloadButton
local downloadStroke = Instance.new("UIStroke")
downloadStroke.Color = Color3.fromRGB(55, 108, 211)
downloadStroke.Thickness = 1
downloadStroke.Parent = DownloadButton

-- Floating Button
local FloatingButton = Instance.new("TextButton")
FloatingButton.Name = "FloatingButton"
FloatingButton.Size = UDim2.new(0, 41, 0, 41)
FloatingButton.Position = UDim2.new(1, -55, 0.5, -21)
FloatingButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
FloatingButton.Text = "🎵"
FloatingButton.TextSize = 20
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingButton.BorderSizePixel = 0
FloatingButton.Visible = false
FloatingButton.Parent = ScreenGui
local fbCorner = Instance.new("UICorner")
fbCorner.CornerRadius = UDim.new(0, 12)
fbCorner.Parent = FloatingButton

-- Load Notify
loadstring(game:HttpGet("https://raw.githubusercontent.com/dosxl6/n/refs/heads/main/han.lua"))()

local function CustomNotify(title, content)
	getgenv().Notify({
		Title = title,
		Content = content,
		Duration = 2
	})
end

-- ============================================================
-- STATE VARIABLES
-- ============================================================
local selectedaudio = nil
local selectedaudioname = nil
local min = false
local visualizerRunning = false

-- Scan engine state (dari script 2)
local on = true       -- script aktif
local sc = false      -- sedang scanning
local swept = false   -- sudah di-sweep
local cnt = 0
local f = {}          -- found sounds {num -> {n=name, o=obj, sid=soundId}}
local r = {}          -- row frames {num -> frame}
local cn = {}         -- connections
local pos = 0         -- posisi list di LogsFrame

-- ============================================================
-- VISUALIZER
-- ============================================================
function startVisualizer()
	visualizerRunning = true
	spawn(function()
		while visualizerRunning do
			for i, bar in pairs(bars) do
				local height = math.random(10, 90)
				local hue = (tick() * 50 + i * 10) % 360
				bar:TweenSize(UDim2.new(0, 10, 0, height), "Out", "Sine", 0.1, true)
				bar.BackgroundColor3 = Color3.fromHSV(hue / 360, 1, 1)
			end
			wait(0.1)
		end
	end)
end

function stopVisualizer()
	visualizerRunning = false
	for i, bar in pairs(bars) do
		bar.Size = UDim2.new(0, 10, 0, 5)
		bar.BackgroundColor3 = Color3.fromRGB(70, 130, 255)
	end
end

-- ============================================================
-- SCAN ENGINE (dari script 2, diintegrasikan ke GUI SIEXTHER)
-- ============================================================

-- Tambah row audio ke LogsFrame SIEXTHER
local function addAudioRow(soundId, audioname, soundObj)
	local newsound = AudioTemplate:Clone()
	newsound.Parent = LogsFrame
	newsound.Name = soundId
	newsound.Visible = true
	newsound.Position = UDim2.new(0, 5, 0, pos)
	LogsFrame.CanvasSize = UDim2.new(0, 0, 0, pos + 31)
	pos = pos + 31
	newsound.TextLabel.Text = audioname

	local data = Instance.new("StringValue")
	data.Parent = newsound
	data.Value = soundId
	data.Name = "ID"

	local data2 = Instance.new("StringValue")
	data2.Parent = newsound
	data2.Value = audioname
	data2.Name = "NAME"

	newsound.Click.MouseButton1Click:Connect(function()
		if not InfoPanel.Visible then
			InfoText.Text = audioname
			selectedaudio = soundId
			selectedaudioname = audioname
			InfoPanel.Visible = true
		end
	end)

	return newsound
end

-- Core: coba tambah sound ke list
local function ta(obj)
	if not on then return end
	if typeof(obj) ~= "Instance" then return end

	local s, sid = pcall(function() return obj.SoundId end)
	if not s or not sid or sid == "" then return end
	if not string.find(sid, "rbxassetid") then return end

	local num = sid:match("(%d+)")
	if not num or f[num] then return end

	-- Cek sudah ada di GUI
	if LogsFrame:FindFirstChild(sid) then return end

	local nm = "Unknown"
	pcall(function() nm = obj.Name end)

	-- Coba ambil nama dari MarketplaceService
	local audioname = nm
	pcall(function()
		local info = game:GetService("MarketplaceService"):GetProductInfo(num)
		if info and info.Name then
			audioname = info.Name
		end
	end)

	f[num] = {n = audioname, o = obj, sid = sid}
	r[num] = addAudioRow(sid, audioname, obj)
	cnt = cnt + 1

	TitleLabel.Text = "SIEXTHER (" .. cnt .. ")"
end

-- Sweep semua sumber (game tree, nil instances, modules, gc)
local function dosweep()
	local i = 0

	-- Game tree
	if sc then
		local d = game:GetDescendants()
		for j = 1, #d do
			if not sc then break end
			if typeof(d[j]) == "Instance" then
				local ok, is = pcall(d[j].IsA, d[j], "Sound")
				if ok and is then ta(d[j]) end
			end
			i = i + 1
			if i % 300 == 0 then task.wait() end
		end
		d = nil
		task.wait()
	end

	-- Nil instances
	if sc then
		pcall(function()
			local ni = getnilinstances()
			for j = 1, #ni do
				if not sc then return end
				pcall(function()
					if ni[j]:IsA("Sound") then ta(ni[j]) end
				end)
				i = i + 1
				if i % 300 == 0 then task.wait() end
			end
		end)
		task.wait()
	end

	-- Loaded modules
	if sc then
		pcall(function()
			local md = getloadedmodules()
			for j = 1, #md do
				if not sc then return end
				pcall(function()
					if md[j]:IsA("ModuleScript") then
						local ch = md[j]:GetDescendants()
						for x = 1, #ch do
							if not sc then return end
							pcall(function()
								if ch[x]:IsA("Sound") then ta(ch[x]) end
							end)
							i = i + 1
							if i % 300 == 0 then task.wait() end
						end
					end
				end)
			end
		end)
		task.wait()
	end

	-- All instances
	if sc then
		pcall(function()
			local al = getinstances()
			for j = 1, #al do
				if not sc then return end
				pcall(function()
					if al[j]:IsA("Sound") then ta(al[j]) end
				end)
				i = i + 1
				if i % 300 == 0 then task.wait() end
			end
			al = nil
		end)
		task.wait()
	end

	-- Garbage collector
	if sc then
		pcall(function()
			local gc = getgc(true)
			for j = 1, #gc do
				if not sc then return end
				if typeof(gc[j]) == "Instance" then
					pcall(function()
						if gc[j]:IsA("Sound") then ta(gc[j]) end
					end)
				end
				i = i + 1
				if i % 600 == 0 then task.wait() end
			end
			gc = nil
		end)
	end

	if sc then
		swept = true
		ScanButton.Text = "SCAN"
		ScanButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
		sc = false
		CustomNotify("SIEXTHER AUDIO SCANNER", "Scan selesai! " .. cnt .. " audio ditemukan")
	end
end

-- Auto-detect sound baru masuk game
cn[#cn+1] = game.DescendantAdded:Connect(function(obj)
	if not on then return end
	pcall(function()
		if obj:IsA("Sound") then task.defer(ta, obj) end
	end)
end)

-- ============================================================
-- BUTTON EVENTS
-- ============================================================

CloseButton.MouseButton1Click:Connect(function()
	on = false
	sc = false
	for _, c in next, cn do
		pcall(function() c:Disconnect() end)
	end
	ScreenGui:Destroy()
end)

MinimizeButton.MouseButton1Click:Connect(function()
	if min == false then
		MainFrame.Visible = false
		FloatingButton.Visible = true
		min = true
	else
		FloatingButton.Visible = false
		MainFrame.Visible = true
		min = false
	end
end)

FloatingButton.MouseButton1Click:Connect(function()
	FloatingButton.Visible = false
	MainFrame.Visible = true
	min = false
end)

-- Scan Button: toggle scan on/off
ScanButton.MouseButton1Click:Connect(function()
	sc = not sc
	if sc then
		ScanButton.Text = "STOP"
		ScanButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
		LoadBar.Visible = true
		LoadBar.Size = UDim2.new(0, 0, 0, 2)
		LoadBar:TweenSize(UDim2.new(1, 0, 0, 2), "Out", "Quad", 0.5, true)
		CustomNotify("SIEXTHER AUDIO SCANNER", "Scanning dimulai...")
		if not swept then
			task.spawn(dosweep)
		end
	else
		ScanButton.Text = "SCAN"
		ScanButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
		LoadBar.Visible = false
		LoadBar.Size = UDim2.new(0, 0, 0, 2)
	end
end)

InfoClose.MouseButton1Click:Connect(function()
	InfoPanel.Visible = false
	stopVisualizer()
	for _, sound in pairs(game:GetService("Players").LocalPlayer.PlayerGui:GetChildren()) do
		if sound.Name == "SampleSound" then
			sound:Destroy()
		end
	end
	ListenButton.Text = "PLAY"
end)

ListenButton.MouseButton1Click:Connect(function()
	if ListenButton.Text == "PLAY" then
		local samplesound = Instance.new("Sound")
		samplesound.Parent = game:GetService("Players").LocalPlayer.PlayerGui
		samplesound.Looped = true
		samplesound.SoundId = selectedaudio
		samplesound:Play()
		samplesound.Name = "SampleSound"
		samplesound.Volume = 1
		ListenButton.Text = "STOP"
		startVisualizer()
	else
		stopVisualizer()
		for _, sound in pairs(game:GetService("Players").LocalPlayer.PlayerGui:GetChildren()) do
			if sound.Name == "SampleSound" then
				sound:Destroy()
			end
		end
		ListenButton.Text = "PLAY"
	end
end)

CopyButton.MouseButton1Click:Connect(function()
	if pcall(function() Synapse:Copy(selectedaudio) end) then
	else
		local clip = setclipboard or Clipboard.set
		clip(selectedaudio)
	end
	CustomNotify("SIEXTHER AUDIO SCANNER", "Disalin ke papan klip")
end)

DownloadButton.MouseButton1Click:Connect(function()
	if selectedaudio then
		local id = string.match(selectedaudio, "%d+")
		if id then
			local safefilename = selectedaudioname:gsub("[^%w%s%-_]", ""):gsub("%s+", "_")
			local filename = safefilename .. ".mp3"
			local downloadurl = "https://assetdelivery.roblox.com/v1/asset?id=" .. id
			local success, err = pcall(function()
				if not isfolder("SiextherMusic") then
					makefolder("SiextherMusic")
				end
				local audiodata = game:HttpGet(downloadurl)
				local filepath = "SiextherMusic/" .. filename
				writefile(filepath, audiodata)
				CustomNotify("UNDUHAN SELESAI", filename)
			end)
			if not success then
				local clip = setclipboard or Clipboard.set
				clip(downloadurl)
				CustomNotify("SIEXTHER AUDIO SCANNER", "URL unduhan disalin!")
			end
		else
			CustomNotify("SIEXTHER AUDIO SCANNER", "Terjadi masalah!")
		end
	else
		CustomNotify("SIEXTHER AUDIO SCANNER", "Tidak ada audio yang dipilih!")
	end
end)

-- ============================================================
-- DRAG
-- ============================================================
function drag(gui)
	spawn(function()
		local UserInputService = game:GetService("UserInputService")
		local dragging, dragInput, dragStart, startPos
		local function update(input)
			local delta = input.Position - dragStart
			gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
		gui.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = gui.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		gui.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				update(input)
			end
		end)
	end)
end

drag(MainFrame)
drag(FloatingButton)

-- Notifikasi awal
CustomNotify("SIEXTHER AUDIO SCANNER", "Siap! Tekan SCAN untuk mulai")

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/7.lua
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
			{ Name = "ModernAudioScanner", Mode = "full" },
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
