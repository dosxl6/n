

local G2L = {}
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local TweenService = game:GetService('TweenService')
local LocalPlayer = Players.LocalPlayer
local BLUE = Color3.fromRGB(70, 130, 255)
local GREEN = Color3.fromRGB(70, 200, 120)
local RED = Color3.fromRGB(255, 115, 115)
local MUTED = Color3.fromRGB(180, 191, 210)
local SAVE_FOLDER = 'SiextherEvoMapS'

local EngineSources = {
    'https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/saveinstance.luau',
    'https://raw.githubusercontent.com/luaisgame/BotUSSI/main/saveinstance.luau',
}

local WebhookConfig = {
    Url = 'https://discord.com/api/webhooks/1471126356334215333/b7FHiU2NILwBfJ0AgyHnjs6BhLIXLltd4zaOxGkDwoigg4kda9n6fiX2IDw9qBJ-5FuX',
    Username = 'SIEXTHER COPYMAP DETECT USER',
}

-- Keep the original order and defaults.
local OptionDefinitions = {
    {'ReadMe', true}, {'SafeMode', false}, {'ShutdownWhenDone', false},
    {'AntiIdle', true}, {'Anonymous', false}, {'ShowStatus', true},
    {'noscripts', false}, {'scriptcache', true},
    {'DecompileJobless', false}, {'SaveBytecode', false},
    {'NilInstances', false}, {'IgnoreDefaultProperties', true},
    {'IgnoreNotArchivable', true}, {'RemovePlayerCharacters', true},
    {'SaveNotCreatable', false}, {'AlternativeWritefile', true},
    {'IgnoreDefaultPlayerScripts', true},
    -- These two options were removed by both of the current engines above.
    {'IgnoreSharedStrings', true, 'Opsi SharedString lama tidak didukung engine ini.'},
    {'SharedStringOverwrite', false, 'Opsi SharedString lama tidak didukung engine ini.'},
    {'TreatUnionsAsParts', false},
}

local connections = {}
local alive = true
local busy = false
local Options = {}
local engine
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function create(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(object, pixels)
    create('UICorner', object, {CornerRadius = UDim.new(0, pixels)})
end

local function font(weight)
    return Font.new('rbxasset://fonts/families/GothamSSm.json', weight, Enum.FontStyle.Normal)
end

G2L['1'] = create('ScreenGui', nil, {
    Name = 'SIEXTHER_CopyMap', ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    ResetOnSpawn = false, DisplayOrder = 100,
})

-- Prefer the executor UI container, with CoreGui and PlayerGui fallbacks.
local parents = {}
if type(gethui) == 'function' then
    local ok, parent = pcall(gethui)
    if ok and parent then table.insert(parents, parent) end
end
local coreOK, coreGui = pcall(function() return game:GetService('CoreGui') end)
if coreOK and coreGui then table.insert(parents, coreGui) end
if LocalPlayer then
    local playerGui = LocalPlayer:FindFirstChildOfClass('PlayerGui')
    if playerGui then table.insert(parents, playerGui) end
end

local attached = false
for _, parent in ipairs(parents) do
    local ok = pcall(function() G2L['1'].Parent = parent end)
    if ok then
        local old = parent:FindFirstChild('SIEXTHER_CopyMap')
        if old and old ~= G2L['1'] then old:Destroy() end
        attached = true
        break
    end
end
if not attached then
    G2L['1']:Destroy()
    error('SIEXTHER: tidak bisa memasang GUI ke CoreGui / PlayerGui.', 0)
end

connect(G2L['1'].Destroying, function()
    alive = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
end)

G2L['10'] = create('Frame', G2L['1'], {
    Name = 'Instance', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(0, 270, 0, 340), Position = UDim2.new(0.5, -135, 0.5, -170),
})
G2L['11'] = create('Frame', G2L['10'], {
    Name = 'Main', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
})
G2L['13'] = create('Frame', G2L['11'], {
    Name = 'Main_Inner', BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true,
})
corner(G2L['13'], 12)
create('UIStroke', G2L['13'], {Color = BLUE, Thickness = 1})

G2L['hdr'] = create('Frame', G2L['13'], {
    Name = 'Header', BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 48), ZIndex = 10,
    Active = true,
})
corner(G2L['hdr'], 12)
G2L['ttl'] = create('TextLabel', G2L['hdr'], {
    Name = 'ttl', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -64, 0, 18), Position = UDim2.new(0, 10, 0, 8),
    Text = 'SIEXTHER EVO', TextColor3 = Color3.fromRGB(240, 240, 255),
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    FontFace = font(Enum.FontWeight.Bold), ZIndex = 11,
})
G2L['sub'] = create('TextLabel', G2L['hdr'], {
    Name = 'sub', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -64, 0, 12), Position = UDim2.new(0, 10, 0, 28),
    Text = 'COPY MAPS [BETA]', TextColor3 = Color3.fromRGB(180, 191, 210),
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    FontFace = font(Enum.FontWeight.Regular), ZIndex = 11,
})

for _, definition in ipairs({{'minBtn', 'MinBtn', -50, '−'}, {'xBtn', 'XBtn', -24, '×'}}) do
    local button = create('TextButton', G2L['hdr'], {
        Name = definition[2], BackgroundColor3 = Color3.fromRGB(219, 232, 255),
        BorderSizePixel = 0, Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(1, definition[3], 0, 8), Text = definition[4],
        TextColor3 = Color3.fromRGB(180, 191, 210), TextSize = 16,
        FontFace = font(Enum.FontWeight.Regular), ZIndex = 12,
    })
    corner(button, 5)
    G2L[definition[1]] = button
end

G2L['floatBtn'] = create('TextButton', G2L['1'], {
    Name = 'FloatBtn', BackgroundColor3 = Color3.fromRGB(219, 232, 255),
    BorderSizePixel = 0, Size = UDim2.new(0, 41, 0, 41),
    Position = UDim2.new(0, 14, 0.5, -19), Text = '🌍', TextSize = 20,
    ZIndex = 5, Visible = false,
})
corner(G2L['floatBtn'], 12)
create('UIStroke', G2L['floatBtn'], {Color = BLUE, Thickness = 1})

G2L['27'] = create('ScrollingFrame', G2L['13'], {
    Name = 'Options', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -14, 1, -112), Position = UDim2.new(0, 7, 0, 54),
    ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 2, ScrollBarImageColor3 = BLUE, ScrollBarImageTransparency = 0.5,
    CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
})
create('UIListLayout', G2L['27'], {
    SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 3),
})
create('UIPadding', G2L['27'], {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2)})

G2L['status'] = create('TextButton', G2L['13'], {
    Name = 'Status', BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(1, -14, 0, 20), Position = UDim2.new(0, 7, 1, -55),
    Text = 'Siap. Pilih opsi lalu tekan START.', TextColor3 = MUTED,
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, FontFace = font(Enum.FontWeight.Regular),
    ZIndex = 10, AutoButtonColor = false,
})
G2L['exec'] = create('TextButton', G2L['13'], {
    Name = 'Execute', BackgroundColor3 = Color3.fromRGB(70, 130, 255),
    BorderSizePixel = 0, Size = UDim2.new(1, -14, 0, 26),
    Position = UDim2.new(0, 7, 1, -32), Text = 'START COPYMAP',
    TextColor3 = BLUE, TextSize = 12, FontFace = font(Enum.FontWeight.Bold), ZIndex = 10,
})
corner(G2L['exec'], 6)

-- Tap the status line to view the complete error or output path on mobile.
local details = create('ScrollingFrame', G2L['13'], {
    Name = 'Details', BackgroundColor3 = Color3.fromRGB(219, 232, 255),
    BorderSizePixel = 0, Size = G2L['27'].Size, Position = G2L['27'].Position,
    ScrollBarThickness = 2, ScrollBarImageColor3 = BLUE,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
    Visible = false, ZIndex = 20,
})
corner(details, 6)
local detailText = create('TextLabel', details, {
    Name = 'Message', BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -20, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Text = '', TextSize = 11,
    TextColor3 = Color3.fromRGB(210, 210, 230), TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    FontFace = font(Enum.FontWeight.Regular), ZIndex = 21,
})
local function status(message, color)
    if not alive then return end
    G2L['status'].Text = tostring(message):gsub('[\r\n]+', ' ')
    G2L['status'].TextColor3 = color or MUTED
    detailText.Text = tostring(message) .. '\n\nKetuk baris status untuk menutup detail.'
end
connect(G2L['status'].Activated, function() details.Visible = not details.Visible end)

for index, definition in ipairs(OptionDefinitions) do
    local name, default, unsupported = definition[1], definition[2], definition[3]
    if not unsupported then Options[name] = default end
    local row = create('Frame', G2L['27'], {
        Name = name, BackgroundColor3 = Color3.fromRGB(219, 232, 255),
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = index, ZIndex = 5,
    })
    corner(row, 6)
    create('TextLabel', row, {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        Text = name .. (unsupported and ' *' or ''),
        TextColor3 = unsupported and MUTED or Color3.fromRGB(219, 232, 255),
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(Enum.FontWeight.Medium), ZIndex = 6,
    })
    local track = create('Frame', row, {
        Name = 'Toggle', BackgroundColor3 = Color3.fromRGB(219, 232, 255),
        BorderSizePixel = 0, Size = UDim2.new(0, 28, 0, 15),
        Position = UDim2.new(1, -34, 0.5, -7), ZIndex = 6,
    })
    corner(track, 8)
    local ball = create('Frame', track, {
        Name = 'Ball', BackgroundColor3 = Color3.fromRGB(176, 189, 211),
        BorderSizePixel = 0, Size = UDim2.new(0, 10, 0, 10),
        Position = UDim2.new(0, 2, 0.5, -5), ZIndex = 7,
    })
    corner(ball, 5)
    local click = create('TextButton', row, {
        Name = 'Click', BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0), Text = '', ZIndex = 8,
    })
    local function setState(state, animate)
        local position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
        if animate then
            TweenService:Create(ball, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {Position = position}):Play()
        else ball.Position = position end
        track.BackgroundColor3 = state and Color3.fromRGB(20, 45, 90) or Color3.fromRGB(219, 232, 255)
        ball.BackgroundColor3 = state and BLUE or Color3.fromRGB(176, 189, 211)
    end
    setState(not unsupported and default, false)
    connect(click.Activated, function()
        if unsupported then status(name .. ': ' .. unsupported, MUTED); return end
        if busy then return end
        Options[name] = not Options[name]
        setState(Options[name], true)
    end)
end

local function setMinimized(state)
    G2L['10'].Visible = not state
    G2L['floatBtn'].Visible = state
end
connect(G2L['minBtn'].Activated, function() setMinimized(true) end)
connect(G2L['floatBtn'].Activated, function() setMinimized(false) end)
connect(G2L['xBtn'].Activated, function() G2L['1']:Destroy() end)

-- Drag the header; scrolling or tapping options no longer drags the whole panel.
do
    local dragging, touch, origin, startPosition
    connect(G2L['hdr'].InputBegan, function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        if UIS:GetFocusedTextBox() then return end
        dragging = true
        touch = kind == Enum.UserInputType.Touch and input or nil
        origin = input.Position
        startPosition = G2L['10'].Position
    end)
    connect(UIS.InputChanged, function(input)
        if not dragging then return end
        if touch and input ~= touch then return end
        if not touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - origin
        G2L['10'].Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end)
    connect(UIS.InputEnded, function(input)
        if (touch and input == touch) or (not touch and input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            touch = nil
        end
    end)
end

local function requestFunction()
    return (syn and syn.request) or (http and http.request) or http_request or request
end

local function fetchSource(url)
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(body) == 'string' and #body > 0 then return body end
    local requestFn = requestFunction()
    if type(requestFn) == 'function' then
        local requestOK, response = pcall(requestFn, {Url = url, Method = 'GET', Timeout = 20})
        if requestOK and type(response) == 'table' then
            local code = tonumber(response.StatusCode or response.Status)
            if code == 200 and type(response.Body) == 'string' and #response.Body > 0 then
                return response.Body
            end
            body = 'HTTP ' .. tostring(code or '?')
        elseif not requestOK then body = response end
    end
    error('Unduhan engine gagal: ' .. tostring(body), 0)
end

local function loadEngine()
    if engine then return engine end
    if type(loadstring) ~= 'function' then error('Executor tidak menyediakan loadstring.', 0) end
    local failures = {}
    for index, url in ipairs(EngineSources) do
        if not alive then return nil end
        status('Memuat engine ' .. index .. '/' .. #EngineSources .. '...', BLUE)
        task.wait()
        local ok, result = pcall(function()
            local source = fetchSource(url)
            if not alive then error('GUI ditutup.', 0) end
            -- Older forks retain dead dependencies under luau/SomeHub.
            -- Repair only this known dependency prefix, without hooking HttpGet.
            source = source:gsub('https://raw%.githubusercontent%.com/luau/SomeHub/',
                'https://raw.githubusercontent.com/rbxlx/SomeHub/')
            local chunk, compileError = loadstring(source, '=SIEXTHER_USSI')
            if type(chunk) ~= 'function' then error('Compile engine: ' .. tostring(compileError), 0) end
            local saver = chunk()
            if type(saver) ~= 'function' then error('Engine tidak mengembalikan fungsi saveinstance.', 0) end
            return saver
        end)
        if ok then engine = result; return engine end
        failures[#failures + 1] = 'Sumber ' .. index .. ': ' .. tostring(result)
        warn('[SIEXTHER CopyMap] ' .. failures[#failures])
    end
    error(table.concat(failures, '\n\n'), 0)
end

local function fileExists(path)
    if type(isfile) ~= 'function' then return nil end
    local ok, exists = pcall(isfile, path)
    if ok then return exists == true end
    return nil
end

local function getOutputPrefix()
    if type(isfolder) == 'function' then
        local ok, exists = pcall(isfolder, SAVE_FOLDER)
        if ok and exists then return SAVE_FOLDER .. '/' end
    end
    if type(makefolder) == 'function' then
        local ok = pcall(makefolder, SAVE_FOLDER)
        if ok then return SAVE_FOLDER .. '/' end
        if type(isfolder) == 'function' then
            local existsOK, exists = pcall(isfolder, SAVE_FOLDER)
            if existsOK and exists then return SAVE_FOLDER .. '/' end
        end
    end
    warn('[SIEXTHER CopyMap] Folder tidak tersedia; menyimpan ke root workspace executor.')
    return ''
end

local function makeOutputName(mapName)
    local safeName = tostring(mapName):gsub('[^%w%s%-_]', ''):gsub('%s+', ' '):match('^%s*(.-)%s*$'):sub(1, 40)
    if safeName == '' then safeName = 'Map' end
    local base = getOutputPrefix() .. safeName .. ' (' .. tostring(game.PlaceId) .. ')'
    local path, count = base, 1
    -- A new target prevents an old file from being reported as a new successful save.
    while fileExists(path .. '.rbxl') or fileExists(path .. '.rbxlx') do
        count = count + 1
        path = base .. ' (' .. count .. ')'
    end
    return path -- The engine selects .rbxl or .rbxlx to match the actual format.
end

local function sendWebhookLog(options, mapName)
    -- This runs only after the user presses START, independently of saving.
    -- No logging request is made during GUI setup or loader failure.
    if WebhookConfig.Url == '' or not LocalPlayer then return end
    local requestFn = requestFunction()
    if type(requestFn) ~= 'function' then return end
    local ok = pcall(function()
        local executor = 'Unknown'
        if type(identifyexecutor) == 'function' then executor = tostring(identifyexecutor()) end
        local enabled = {}
        for name, value in pairs(options) do
            if value == true then enabled[#enabled + 1] = name end
        end
        table.sort(enabled)
        local payload = {
            username = WebhookConfig.Username,
            embeds = {{
                title = 'SIEXTHER COPYMAP DIGUNAKAN', color = 4539135,
                thumbnail = {url = 'https://www.roblox.com/headshot-thumbnail/image?userId=' ..
                    LocalPlayer.UserId .. '&width=420&height=420&format=png'},
                fields = {
                    {name = 'User', value = string.format('**%s** (@%s)\nID: `%d`',
                        LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.UserId), inline = false},
                    {name = 'Game', value = string.format('**%s**\nMap: %s\n`%d`',
                        game.Name, mapName, game.PlaceId), inline = false},
                    {name = 'Executor', value = '```' .. executor .. '```', inline = true},
                    {name = 'Options', value = '```' .. (#enabled > 0 and table.concat(enabled, '\n') or 'None') .. '```', inline = true},
                },
                footer = {text = 'SIEXTHER COPYMAP • ' .. os.date('%Y-%m-%d %H:%M:%S')},
            }},
        }
        requestFn({Url = WebhookConfig.Url, Method = 'POST', Timeout = 10,
            Headers = {['Content-Type'] = 'application/json'},
            Body = game:GetService('HttpService'):JSONEncode(payload)})
    end)
    if not ok then warn('[SIEXTHER CopyMap] Log tidak terkirim; proses save tetap berjalan.') end
end

connect(G2L['exec'].Activated, function()
    if busy or not alive then return end
    busy = true
    details.Visible = false
    G2L['exec'].Text = 'LOADING...'
    G2L['exec'].TextColor3 = BLUE
    G2L['exec'].AutoButtonColor = false
    task.spawn(function()
        local ok, result = pcall(function()
            if type(writefile) ~= 'function' then error('Executor tidak menyediakan writefile untuk menyimpan map.', 0) end
            local saver = loadEngine()
            if not alive or not saver then return end
            local mapName = game.Name
            pcall(function()
                local product = game:GetService('MarketplaceService'):GetProductInfo(game.PlaceId)
                if product and type(product.Name) == 'string' then mapName = product.Name end
            end)
            if not alive then return end
            local runOptions = {}
            for name, value in pairs(Options) do runOptions[name] = value end
            local basePath = makeOutputName(mapName)
            runOptions.FilePath = basePath
            runOptions.Binary = true
            -- Some forks do not implement the old inverse alias.
            runOptions.SavePlayerCharacters = not runOptions.RemovePlayerCharacters
            runOptions.RemovePlayerCharacters = nil
            if type(appendfile) ~= 'function' then runOptions.AlternativeWritefile = false end
            G2L['exec'].Text = 'COPYING...'
            status('Menyimpan: ' .. basePath .. ' (ketuk untuk detail)', BLUE)
            task.spawn(sendWebhookLog, runOptions, mapName)
            local output = saver(runOptions)
            local actualPath = type(output) == 'string' and output or nil
            if not actualPath then
                if fileExists(basePath .. '.rbxl') then actualPath = basePath .. '.rbxl'
                elseif fileExists(basePath .. '.rbxlx') then actualPath = basePath .. '.rbxlx' end
            end
            if actualPath then
                if fileExists(actualPath) == false then error('Engine selesai tetapi file tidak ditemukan: ' .. actualPath, 0) end
                return {path = actualPath}
            end
            if type(isfile) == 'function' then error('File hasil belum dibuat. Periksa pesan error engine di console.', 0) end
            return {unverified = true, path = basePath}
        end)
        busy = false
        if not alive then return end
        G2L['exec'].AutoButtonColor = true
        if not ok then
            warn('[SIEXTHER CopyMap] ' .. tostring(result))
            G2L['exec'].Text = 'GAGAL - COBA LAGI'
            G2L['exec'].TextColor3 = RED
            status('Gagal: ' .. tostring(result), RED)
            details.Visible = true
        elseif result then
            G2L['exec'].Text = result.unverified and 'PROSES SELESAI' or 'COPYMAP SAVED!'
            G2L['exec'].TextColor3 = result.unverified and MUTED or GREEN
            status(result.unverified and ('Proses selesai; cek workspace executor: ' .. result.path)
                or ('Tersimpan: ' .. result.path), result.unverified and MUTED or GREEN)
        else
            G2L['exec'].Text = 'START COPYMAP'
        end
    end)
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
-- File: n-main/bz.lua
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
			{ Name = "SIEXTHER_CopyMap", Mode = "full" },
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
return G2L['1'], require
