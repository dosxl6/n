
local generation = (_G.CG_Generation or 0) + 1
_G.CG_Generation = generation
if _G.CG and type(_G.CG.destroy) == "function" then
    pcall(_G.CG.destroy)
    _G.CG_Generation = generation
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer

-- Fungsi executor (boleh nil, semua pemakaian dicek dulu)
local firePrompt = fireproximityprompt
local fireTouch = firetouchinterest

-- ============ Notification system (iOS / liquid glass style) ============
local function createNotificationSystem()
    local environment = (type(getgenv) == "function" and getgenv()) or _G
    local TweenService = game:GetService("TweenService")
    local TextService = game:GetService("TextService")
    local SoundService = game:GetService("SoundService")
    local Debris = game:GetService("Debris")
    local player = localPlayer
    if not player then
        return nil
    end

    local previous = environment.__SIEXTHER_IOS_NOTIFICATIONS
    if type(previous) == "table" and type(previous.Destroy) == "function" then
        pcall(previous.Destroy)
    end

    local Config = {
        AppName = "SIEXTHER EVO",
        Width = 240,
        Margin = 12,
        Top = 5,
        Gap = 5,
        Radius = 15,
        MaxVisible = 3,
        MaxQueued = 40,
        Accent = Color3.fromRGB(70, 130, 255),
        Background = Color3.fromRGB(43, 62, 91),
        BackgroundTransparency = 0.48,
        BodySize = 14,
        Text = Color3.fromRGB(255, 255, 255),
        Secondary = Color3.fromRGB(200, 214, 236),
        SoundId = "rbxassetid://18723584764",
        Volume = 0.22,
        NativeBlur = true,
    }

    local Controller = { Config = Config }
    local active, pending, connections, records = {}, {}, {}, {}
    local destroyed, dragging, pumping, pumpAgain = false, nil, false, false
    local sequence = 0
    local blurStatus = "not-attempted"
    local pump, reflow, dismiss, layoutRecord

    local function make(className, properties, parent)
        local object = Instance.new(className)
        for property, value in pairs(properties or {}) do
            object[property] = value
        end
        object.Parent = parent
        return object
    end

    local function connect(signal, callback, bucket)
        local connection = signal:Connect(callback)
        table.insert(bucket or connections, connection)
        return connection
    end

    local function cancelThread(thread)
        if thread then
            pcall(task.cancel, thread)
        end
    end

    local function cancelTween(tween)
        if tween then
            tween:Cancel()
        end
    end

    local function tween(record, slot, object, duration, style, direction, goal)
        cancelTween(record.tweens[slot])
        local result = TweenService:Create(object, TweenInfo.new(duration, style, direction), goal)
        record.tweens[slot] = result
        result:Play()
        return result
    end

    local function corner(object, radius)
        return make("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
    end

    local gui = make("ScreenGui", {
        Name = "SIEXTHER_iOS_Notifications",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 10000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    gui:SetAttribute("VIPGlassIgnore", true)
    pcall(function()
        gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
        gui.ClipToDeviceSafeArea = true
    end)

    local playerGui = player:WaitForChild("PlayerGui", 5)
    if not playerGui then
        gui:Destroy()
        return nil
    end
    local coreGui
    pcall(function() coreGui = game:GetService("CoreGui") end)
    local hosted = false
    if coreGui then
        hosted = pcall(function() gui.Parent = coreGui end)
    end
    if not hosted then
        gui.Parent = playerGui
    end

    for _, parent in ipairs({ playerGui, coreGui or playerGui }) do
        local old = parent:FindFirstChild("NotificationSystem")
        if old and old:IsA("ScreenGui") then
            local recognized = #old:GetChildren() == 0
            for _, child in ipairs(old:GetChildren()) do
                if child.Name:match("^Notification_%d+$") and child:FindFirstChild("ProgressContainer") then
                    recognized = true
                    break
                end
            end
            if recognized then old:Destroy() end
        end
    end

    local host = make("Frame", {
        Name = "BannerHost",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        ClipsDescendants = false,
    }, gui)

    local function screenSize()
        local size = host.AbsoluteSize
        if size and size.X > 0 and size.Y > 0 then return size end
        local camera = Workspace.CurrentCamera
        return camera and camera.ViewportSize or Vector2.new(390, 740)
    end

    local function bannerWidth()
        return math.max(1, math.min(Config.Width, screenSize().X - Config.Margin * 2))
    end

    local function bodyHeight(text, width)
        if text == "" then return 0 end
        local ok, bounds = pcall(function()
            return TextService:GetTextSize(text, Config.BodySize, Enum.Font.Gotham, Vector2.new(width, 10000))
        end)
        return math.clamp(ok and math.ceil(bounds.Y) + 2 or 28, 14, 42)
    end

    local function measure(record)
        record.width = bannerWidth()
        record.bodyHeight = bodyHeight(record.content, math.max(1, record.width - 24))
        record.height = record.content == "" and 45 or 38 + record.bodyHeight
    end

    local function attemptBlur(surface)
        if not Config.NativeBlur or blurStatus == "unavailable" then return end
        local blur
        local ok = pcall(function()
            blur = Instance.new("UIBlur")
            blur.Name = "LocalBackdrop"
            blur.Enabled = true
            pcall(function() blur.Color = Color3.new(1, 1, 1) end)
            pcall(function() blur.Color3 = Color3.new(1, 1, 1) end)
            pcall(function() blur.Strength = Enum.UIBlurStrength.Heavy end)
            pcall(function() blur.Transparency = 0 end)
            blur.Parent = surface
        end)
        if ok then
            blurStatus = "component-created-rendering-unverified"
        else
            if blur then blur:Destroy() end
            blurStatus = "unavailable"
        end
    end

    local function playSound(record)
        if record.options.Sound == false or Config.Volume <= 0 then return end
        local sound = make("Sound", {
            Name = "SIEXTHER_NotificationSound",
            SoundId = Config.SoundId,
            Volume = Config.Volume,
        }, SoundService)
        record.sound = sound
        Debris:AddItem(sound, 6)
        sound:Play()
    end

    local function removeFrom(list, record)
        local index = table.find(list, record)
        if index then table.remove(list, index) end
    end

    local function finish(record)
        if record.finished then return end
        record.finished = true
        cancelThread(record.timer)
        cancelThread(record.enterTimer)
        cancelThread(record.cleanupTimer)
        for _, animation in pairs(record.tweens) do cancelTween(animation) end
        for _, connection in ipairs(record.connections) do connection:Disconnect() end
        if dragging and dragging.record == record then dragging = nil end
        if record.sound then record.sound:Destroy() end
        if record.frame then record.frame:Destroy() end
        removeFrom(active, record)
        removeFrom(pending, record)
        records[record] = nil
    end

    local function fade(record, alpha, duration)
        for index, target in ipairs(record.fades) do
            local value = target.base + (1 - target.base) * alpha
            tween(record, "fade" .. index, target.object, duration,
                Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { [target.property] = value })
        end
    end

    local function registerFade(record, object, property)
        record.fades[#record.fades + 1] = {
            object = object,
            property = property,
            base = object[property],
        }
        object[property] = 1
    end

    local function label(record, name, text, size, color, font, position, dimensions)
        local result = make("TextLabel", {
            Name = name,
            Text = text,
            TextSize = size,
            TextColor3 = color,
            Font = font,
            RichText = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = position,
            Size = dimensions,
            ZIndex = 3,
        }, record.surface)
        registerFade(record, result, "TextTransparency")
        return result
    end

    local function createVisual(record)
        local frame = make("Frame", {
            Name = "Notification_" .. record.id,
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, -record.height - 24),
            Size = UDim2.fromOffset(record.width, record.height),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 10 + record.id % 100,
        }, host)
        record.frame = frame
        record.scale = make("UIScale", { Scale = 0.9 }, frame)

        for index, expansion in ipairs({ 6, 4, 2 }) do
            local shadow = make("Frame", {
                Name = "SoftShadow" .. index,
                Position = UDim2.fromOffset(-expansion, 3 - expansion),
                Size = UDim2.new(1, expansion * 2, 1, expansion * 2),
                BackgroundColor3 = Color3.fromRGB(10, 19, 39),
                BackgroundTransparency = 0.965 - index * 0.008,
                BorderSizePixel = 0,
                ZIndex = 1,
            }, frame)
            corner(shadow, Config.Radius + expansion)
            registerFade(record, shadow, "BackgroundTransparency")
        end

        local surface = make("Frame", {
            Name = "LiquidGlass",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Config.Background,
            BackgroundTransparency = Config.BackgroundTransparency,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 2,
        }, frame)
        record.surface = surface
        corner(surface, Config.Radius)
        make("UIGradient", {
            Name = "GlassTint",
            Rotation = 100,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
                ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
            }),
        }, surface)
        registerFade(record, surface, "BackgroundTransparency")
        attemptBlur(surface)

        local edge = make("UIStroke", {
            Name = "GlassRim",
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Config.Accent,
            Thickness = 1,
            Transparency = 0.18,
        }, surface)
        make("UIGradient", {
            Name = "GlassEdge",
            Rotation = 125,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
                ColorSequenceKeypoint.new(0.35, Config.Accent),
                ColorSequenceKeypoint.new(0.75, Color3.fromRGB(55, 108, 211)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 194, 255)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.38, 0.36),
                NumberSequenceKeypoint.new(0.72, 0.78),
                NumberSequenceKeypoint.new(1, 0.12),
            }),
        }, edge)
        registerFade(record, edge, "Transparency")

        local sheen = make("Frame", {
            Name = "LiquidReflection",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(178, 219, 255),
            BackgroundTransparency = 0.95,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, surface)
        corner(sheen, Config.Radius)
        record.shine = make("UIGradient", {
            Rotation = -18,
            Offset = Vector2.new(-1, 0),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.34, 1),
                NumberSequenceKeypoint.new(0.49, 0.08),
                NumberSequenceKeypoint.new(0.56, 0.08),
                NumberSequenceKeypoint.new(0.72, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, sheen)
        registerFade(record, sheen, "BackgroundTransparency")

        record.app = label(record, "AppName", record.appName, 8, Config.Secondary,
            Enum.Font.GothamMedium, UDim2.fromOffset(12, 6), UDim2.new(1, -76, 0, 10))
        record.time = label(record, "Time", "", 8, Config.Secondary,
            Enum.Font.Gotham, UDim2.new(1, -63, 0, 6), UDim2.fromOffset(51, 10))
        record.time.TextXAlignment = Enum.TextXAlignment.Right
        record.titleLabel = label(record, "Title", record.title, 12, Config.Text,
            Enum.Font.GothamBold, UDim2.fromOffset(12, 18), UDim2.new(1, -24, 0, 14))
        record.bodyLabel = label(record, "Content", record.content, Config.BodySize, Config.Text,
            Enum.Font.Gotham, UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, record.bodyHeight))
        record.bodyLabel.TextWrapped = true
        record.bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
        record.bodyLabel.Visible = record.content ~= ""

        local hit = make("TextButton", {
            Name = "TapOrSwipeToDismiss",
            Text = "",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            AutoButtonColor = false,
            ZIndex = 20,
        }, surface)
        corner(hit, Config.Radius)
        connect(hit.InputBegan, function(input)
            local kind = input.UserInputType
            if destroyed or record.closing or dragging then return end
            if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
            cancelTween(record.tweens.position)
            dragging = {
                record = record,
                input = input,
                kind = kind,
                start = Vector2.new(input.Position.X, input.Position.Y),
                origin = frame.Position,
                delta = Vector2.new(0, 0),
            }
        end, record.connections)
    end

    layoutRecord = function(record)
        measure(record)
        if record.frame then
            record.frame.Size = UDim2.fromOffset(record.width, record.height)
            record.bodyLabel.Size = UDim2.new(1, -24, 0, record.bodyHeight)
        end
    end

    reflow = function()
        local y = Config.Top
        for _, record in ipairs(active) do
            record.restY = y
            if not dragging or dragging.record ~= record then
                tween(record, "position", record.frame, record.entering and 0.48 or 0.32,
                    record.entering and Enum.EasingStyle.Back or Enum.EasingStyle.Quint,
                    Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0, y) })
            end
            y = y + record.height + Config.Gap
        end
    end

    dismiss = function(record, direction)
        if destroyed or record.finished or record.closing then return end
        record.closing = true
        if dragging and dragging.record == record then dragging = nil end
        cancelThread(record.timer)
        cancelThread(record.enterTimer)
        if not record.frame then
            finish(record)
            pump()
            return
        end
        removeFrom(active, record)
        reflow()
        fade(record, 1, 0.22)
        tween(record, "scale", record.scale, 0.25, Enum.EasingStyle.Quart,
            Enum.EasingDirection.In, { Scale = 0.92 })
        local goal = UDim2.new(0.5, 0, 0, -record.height - 24)
        if direction == "right" then
            goal = UDim2.new(1, record.width, 0, record.frame.Position.Y.Offset)
        end
        tween(record, "position", record.frame, 0.28, Enum.EasingStyle.Quart,
            Enum.EasingDirection.In, { Position = goal })
        record.cleanupTimer = task.delay(0.3, function()
            record.cleanupTimer = nil
            finish(record)
        end)
        pump()
    end

    local function show(record)
        record.entering = true
        table.insert(active, record)
        createVisual(record)
        fade(record, 0, 0.25)
        tween(record, "scale", record.scale, 0.5, Enum.EasingStyle.Back,
            Enum.EasingDirection.Out, { Scale = 1 })
        tween(record, "shine", record.shine, 1.2, Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, { Offset = Vector2.new(1, 0) })
        reflow()
        playSound(record)
        record.enterTimer = task.delay(0.52, function()
            record.enterTimer = nil
            if destroyed or record.closing or record.finished then return end
            record.entering = false
            if record.duration > 0 then
                record.timer = task.delay(record.duration, function()
                    record.timer = nil
                    dismiss(record)
                end)
            end
        end)
    end

    pump = function()
        if destroyed then return end
        if pumping then pumpAgain = true; return end
        pumping = true
        repeat
            pumpAgain = false
            while #pending > 0 and #active < Config.MaxVisible do
                local nextRecord = pending[1]
                measure(nextRecord)
                local used = Config.Top
                for _, record in ipairs(active) do used = used + record.height + Config.Gap end
                if #active > 0 and used + nextRecord.height > screenSize().Y - Config.Margin then break end
                table.remove(pending, 1)
                show(nextRecord)
            end
        until not pumpAgain
        pumping = false
    end

    connect(UserInputService.InputChanged, function(input)
        local gesture = dragging
        if not gesture then return end
        if gesture.kind == Enum.UserInputType.Touch then
            if input ~= gesture.input then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local record = gesture.record
        local delta = Vector2.new(input.Position.X, input.Position.Y) - gesture.start
        gesture.delta = delta
        record.frame.Position = UDim2.new(gesture.origin.X.Scale,
            gesture.origin.X.Offset + math.max(0, delta.X), 0,
            gesture.origin.Y.Offset + (delta.Y < 0 and delta.Y or delta.Y * 0.18))
    end)

    connect(UserInputService.InputEnded, function(input)
        local gesture = dragging
        if not gesture then return end
        if gesture.kind == Enum.UserInputType.Touch then
            if input ~= gesture.input then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end
        dragging = nil
        local record, delta = gesture.record, gesture.delta
        if record.finished or record.closing then return end
        if delta.Y < -32 or delta.X > record.width * 0.22 then
            dismiss(record, delta.X > math.abs(delta.Y) and "right" or "up")
        elseif delta.Magnitude < 9 then
            dismiss(record)
            if type(record.options.OnClick) == "function" then
                task.spawn(function()
                    local ok, message = pcall(record.options.OnClick)
                    if not ok then warn("SIEXTHER notification OnClick: " .. tostring(message)) end
                end)
            end
        else
            reflow()
        end
    end)

    connect(UserInputService.WindowFocusReleased, function()
        if dragging then dragging = nil; reflow() end
    end)

    connect(host:GetPropertyChangedSignal("AbsoluteSize"), function()
        if destroyed then return end
        dragging = nil
        for _, record in ipairs(active) do layoutRecord(record) end
        local used, overflow = Config.Top, {}
        for index, record in ipairs(active) do
            if index > 1 and used + record.height > screenSize().Y - Config.Margin then
                table.insert(overflow, record)
            else
                used = used + record.height + Config.Gap
            end
        end
        for index = #overflow, 1, -1 do
            local record = overflow[index]
            removeFrom(active, record)
            cancelThread(record.timer)
            cancelThread(record.enterTimer)
            record.timer, record.enterTimer = nil, nil
            for _, animation in pairs(record.tweens) do cancelTween(animation) end
            for _, connection in ipairs(record.connections) do connection:Disconnect() end
            if record.sound then record.sound:Destroy(); record.sound = nil end
            record.frame:Destroy()
            record.frame, record.tweens, record.connections, record.fades = nil, {}, {}, {}
            table.insert(pending, 1, record)
        end
        reflow()
        pump()
    end)

    function Controller.Notify(options)
        if destroyed then return nil, "Notification system has been destroyed." end
        options = type(options) == "table" and options or { Content = tostring(options or "") }
        if #pending >= Config.MaxQueued then return nil, "Notification queue is full." end
        local duration = tonumber(options.Duration)
        if not duration or duration ~= duration then duration = 5 end
        duration = math.clamp(duration, 0, 86400)
        sequence = sequence + 1
        local record = {
            id = sequence,
            options = options,
            title = tostring(options.Title or "Notification"),
            content = tostring(options.Content or "No content provided"),
            appName = tostring(options.AppName or Config.AppName),
            duration = duration,
            tweens = {},
            connections = {},
            fades = {},
        }
        local handle = {}
        function handle.Close() dismiss(record) end
        function handle.IsClosed() return record.closing == true or record.finished == true end
        records[record] = true
        table.insert(pending, record)
        pump()
        return handle
    end

    function Controller.Clear()
        local queued = pending
        pending = {}
        for _, record in ipairs(queued) do record.closing = true; finish(record) end
        local shown = {}
        for _, record in ipairs(active) do table.insert(shown, record) end
        for _, record in ipairs(shown) do dismiss(record) end
    end

    function Controller.Status()
        return {
            Active = #active,
            Queued = #pending,
            NativeBlur = blurStatus,
            RenderingVerified = false,
            CameraEffects = false,
        }
    end

    function Controller.Destroy()
        if destroyed then return end
        destroyed = true
        dragging = nil
        for _, connection in ipairs(connections) do connection:Disconnect() end
        local remaining = {}
        for record in pairs(records) do table.insert(remaining, record) end
        for _, record in ipairs(remaining) do finish(record) end
        gui:Destroy()
        if environment.Notify == Controller.Notify then environment.Notify = nil end
        if environment.__SIEXTHER_IOS_NOTIFICATIONS == Controller then
            environment.__SIEXTHER_IOS_NOTIFICATIONS = nil
        end
    end

    environment.__SIEXTHER_IOS_NOTIFICATIONS = Controller
    environment.Notify = Controller.Notify

    return Controller
end

local Notifications = nil
do
    local ok, result = pcall(createNotificationSystem)
    if ok then
        Notifications = result
    else
        print("[CG] notification system err:", result)
    end
end


local cfg = {
    patterns = {"wheelbarrow", "wheel barrow", "gerobak"},
    onlyEmpty = true,
    maxDist = 1500,
    flingTime = 0.6,
    cooldown = 1.2,
    interval = 0.35,
    skipFail = 3,
    skipOk = 6,
    spamCooldown = 0.15,
    spamInterval = 0.12,
    spamSkipOk = 0.5,
    spamSkipFail = 1,
}

local state = {
    spam = false,
    counter = false,
    busy = false,
    token = 0,
    loopRunning = false,
}

local lastRun = 0
local skipUntil = {}
local savedVelocity = nil
local savedRoot = nil
local connections = {}
local gui = nil
local refreshUi = function() end
local destroyScript = function() end

local function isCurrent()
    return _G.CG_Generation == generation
end

local function track(connection)
    if connection then
        connections[#connections + 1] = connection
    end
    return connection
end

local function log(...)
    print("[CG]", ...)
end

local function isCombo()
    return state.spam and state.counter
end

local function isAnyOn()
    return state.spam or state.counter
end

local function notify(title, text)
    if Notifications then
        local ok = pcall(Notifications.Notify, {
            Title = title,
            Content = text or "",
            Duration = 3,
        })
        if ok then
            return
        end
    end
    -- Fallback kalau notification system gagal dibuat
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 3,
        })
    end)
end

local function getRootAndHumanoid()
    local character = localPlayer and localPlayer.Character
    if not character then
        return nil, nil
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then
        return nil, nil
    end
    return root, humanoid
end

local function isGerobakName(name)
    if type(name) ~= "string" then
        return false
    end
    local lower = string.lower(name)
    for _, pattern in ipairs(cfg.patterns) do
        if string.find(lower, pattern, 1, true) then
            return true
        end
    end
    return false
end

local function findSeatAndPrompt(cart)
    local seat, prompt = nil, nil
    for _, descendant in ipairs(cart:GetDescendants()) do
        if not seat and (descendant:IsA("Seat") or descendant:IsA("VehicleSeat")) then
            seat = descendant
        elseif not prompt and descendant:IsA("ProximityPrompt") then
            prompt = descendant
        end
        if seat and prompt then
            break
        end
    end
    return seat, prompt
end

local function findCarts()
    local carts = {}
    local seen = {}

    local function addCart(object)
        if seen[object] then
            return
        end
        if not (object:IsA("Tool") or object:IsA("Model")) then
            return
        end
        if not isGerobakName(object.Name) then
            return
        end
        seen[object] = true
        local seat, prompt = findSeatAndPrompt(object)
        if seat or prompt then
            carts[#carts + 1] = {cart = object, seat = seat, prompt = prompt}
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            for _, child in ipairs(player.Character:GetChildren()) do
                addCart(child)
            end
        end
    end

    for _, child in ipairs(Workspace:GetChildren()) do
        addCart(child)
        if child:IsA("Folder") then
            for _, grandChild in ipairs(child:GetChildren()) do
                addCart(grandChild)
            end
        end
    end

    return carts
end

local function getCartPart(entry)
    if entry.seat then
        return entry.seat
    end
    if entry.prompt and entry.prompt.Parent and entry.prompt.Parent:IsA("BasePart") then
        return entry.prompt.Parent
    end
    if entry.cart:IsA("Model") and entry.cart.PrimaryPart then
        return entry.cart.PrimaryPart
    end
    return entry.cart:FindFirstChildWhichIsA("BasePart", true)
end

local function getCartDistance(entry, root)
    local part = getCartPart(entry)
    if not part or not part.Parent then
        return nil
    end
    if cfg.onlyEmpty and entry.seat and entry.seat.Occupant then
        return nil
    end
    local character = localPlayer and localPlayer.Character
    if character and entry.cart:IsDescendantOf(character) then
        return nil
    end
    local skipKey = entry.seat or entry.prompt or entry.cart
    if (skipUntil[skipKey] or 0) > os.clock() then
        return nil
    end
    local distance = (part.Position - root.Position).Magnitude
    if distance > cfg.maxDist then
        return nil
    end
    return distance
end

local function setSimulationRadius(value)
    pcall(function()
        if type(sethiddenproperty) == "function" then
            sethiddenproperty(localPlayer, "SimulationRadius", value)
            sethiddenproperty(localPlayer, "MaxSimulationRadius", value)
        elseif type(setsimulationradius) == "function" then
            setsimulationradius(value)
        end
    end)
end

local function isSeatedIn(entry, humanoid)
    if not humanoid then
        return false
    end
    if entry.seat then
        return entry.seat.Occupant == humanoid or humanoid.SeatPart == entry.seat
    end
    return humanoid.SeatPart ~= nil and humanoid.SeatPart:IsDescendantOf(entry.cart)
end

local function savePromptState(prompt)
    if not prompt then
        return nil
    end
    local saved = {
        los = prompt.RequiresLineOfSight,
        hold = prompt.HoldDuration,
    }
    pcall(function()
        prompt.RequiresLineOfSight = false
    end)
    return saved
end

local function restorePromptState(prompt, saved)
    if not prompt or not saved then
        return
    end
    pcall(function()
        prompt.RequiresLineOfSight = saved.los
    end)
    pcall(function()
        prompt.HoldDuration = saved.hold
    end)
end

local function teleportRootTo(root, part, yOffset)
    if not root or not root.Parent or not part or not part.Parent then
        return
    end
    pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = part.CFrame * CFrame.new(0, yOffset or 0.3, 0)
    end)
end

local function waitSeated(entry, humanoid, timeout)
    local deadline = os.clock() + timeout
    while os.clock() < deadline do
        if isSeatedIn(entry, humanoid) then
            return true
        end
        task.wait(0.05)
    end
    return isSeatedIn(entry, humanoid)
end

local function trySit(entry, root, humanoid)
    local seat = entry.seat
    local prompt = entry.prompt
    local promptPart = nil
    if prompt and prompt.Parent and prompt.Parent:IsA("BasePart") then
        promptPart = prompt.Parent
    end
    local targetPart = promptPart or seat or getCartPart(entry)
    if not targetPart then
        return false
    end

    local savedPrompt = savePromptState(prompt)
    pcall(function()
        humanoid.PlatformStand = false
    end)

    -- Selama proses duduk, tahan posisi root di atas gerobak
    local holding = true
    local holdConnection = RunService.Heartbeat:Connect(function()
        if holding and isCurrent() and not isSeatedIn(entry, humanoid) then
            teleportRootTo(root, targetPart, 0.35)
        end
    end)

    local function finish(result)
        holding = false
        if holdConnection and holdConnection.Connected then
            holdConnection:Disconnect()
        end
        restorePromptState(prompt, savedPrompt)
        return result
    end

    local sitWait = state.counter and 0.35 or 0.15

    -- Cara 1: duduk langsung ke Seat
    if seat and not seat.Disabled then
        for _ = 1, 5 do
            if isSeatedIn(entry, humanoid) then
                break
            end
            pcall(function()
                humanoid.Sit = false
            end)
            teleportRootTo(root, seat, 0.25)
            pcall(function()
                seat:Sit(humanoid)
            end)
            if type(fireTouch) == "function" then
                pcall(fireTouch, root, seat, 0)
                pcall(fireTouch, root, seat, 1)
            end
            task.wait(0.12)
        end
        if waitSeated(entry, humanoid, sitWait) then
            return finish(true)
        end
    end

    -- Cara 2: ProximityPrompt
    if prompt and prompt.Enabled then
        pcall(function()
            humanoid.Sit = false
        end)
        pcall(function()
            prompt.HoldDuration = 0
        end)

        for _ = 1, 3 do
            if isSeatedIn(entry, humanoid) then
                break
            end
            teleportRootTo(root, targetPart, 0.35)
            if type(firePrompt) == "function" then
                pcall(firePrompt, prompt)
            end
            for _ = 1, 10 do
                task.wait(0.06)
                if isSeatedIn(entry, humanoid) then
                    break
                end
            end
        end
        if waitSeated(entry, humanoid, sitWait) then
            return finish(true)
        end

        -- Cara 3: tahan prompt manual
        teleportRootTo(root, targetPart, 0.35)
        local holdTime = math.max(((savedPrompt and savedPrompt.hold) or 0) + 0.15, 0.25)
        pcall(function()
            prompt:InputHoldBegin()
        end)
        local deadline = os.clock() + holdTime
        while os.clock() < deadline do
            if isSeatedIn(entry, humanoid) then
                break
            end
            task.wait(0.05)
        end
        pcall(function()
            prompt:InputHoldEnd()
        end)
        for _ = 1, 10 do
            task.wait(0.05)
            if isSeatedIn(entry, humanoid) then
                break
            end
        end
        if waitSeated(entry, humanoid, sitWait) then
            return finish(true)
        end
    end

    return finish(false)
end

local function finishFling(root, humanoid, savedCFrame, token)
    if state.token ~= token then
        return
    end

    if humanoid then
        for _ = 1, 10 do
            pcall(function()
                humanoid.Sit = false
            end)
            pcall(function()
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
            task.wait(0.05)
            if not humanoid.SeatPart then
                break
            end
        end
    end

    if root and root.Parent then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    task.wait(0.05)

    if root and root.Parent and savedCFrame then
        pcall(function()
            root.CFrame = savedCFrame
        end)
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    state.busy = false
end

local function flingCart(entry)
    local root, humanoid = getRootAndHumanoid()
    if not root or not humanoid then
        return false
    end

    local savedCFrame = root.CFrame
    state.token = state.token + 1
    local token = state.token

    local sitOk, seated = pcall(trySit, entry, root, humanoid)
    if not sitOk or not seated then
        if root.Parent then
            pcall(function()
                root.CFrame = savedCFrame
            end)
        end
        state.busy = false
        return false
    end

    if state.counter then
        local spinner = nil
        pcall(function()
            spinner = Instance.new("BodyAngularVelocity")
            spinner.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            spinner.AngularVelocity = Vector3.new(0, 99999, 0)
            spinner.Parent = root
        end)
        setSimulationRadius(1500)

        local flingConnection = RunService.Heartbeat:Connect(function()
            if isCurrent() and root.Parent then
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.new(
                        math.random(-9999, 9999),
                        math.random(-500, 500),
                        math.random(-9999, 9999)
                    )
                end)
            end
        end)

        local duration = isCombo() and 0.45 or cfg.flingTime
        local cleaned = false
        local function cleanup()
            if cleaned then
                return
            end
            cleaned = true
            if flingConnection and flingConnection.Connected then
                flingConnection:Disconnect()
            end
            if spinner then
                pcall(function()
                    spinner:Destroy()
                end)
            end
        end

        -- Pengaman kalau task.wait di bawah keinterupsi
        task.delay(duration * 2, function()
            cleanup()
            if state.token == token and state.busy then
                finishFling(root, humanoid, savedCFrame, token)
            end
        end)

        task.wait(duration)
        cleanup()
    else
        task.wait(0.08)
    end

    finishFling(root, humanoid, savedCFrame, token)
    return true
end

local function tick()
    if state.busy or not isCurrent() then
        return
    end

    local root, humanoid = getRootAndHumanoid()
    if not root or not humanoid or humanoid.SeatPart then
        return
    end
    if humanoid.Health <= 0 then
        return
    end

    local cooldown = state.spam and cfg.spamCooldown or cfg.cooldown
    if os.clock() - lastRun < cooldown then
        return
    end

    local nearest, nearestDistance = nil, nil
    for _, entry in ipairs(findCarts()) do
        local distance = getCartDistance(entry, root)
        if distance and (not nearestDistance or distance < nearestDistance) then
            nearest, nearestDistance = entry, distance
        end
    end
    if not nearest then
        return
    end

    lastRun = os.clock()
    state.busy = true
    log(("target %.0f stud | mode=%s -> %s"):format(
        nearestDistance,
        isCombo() and "COMBO" or (state.counter and "COUNTER" or "SPAM"),
        nearest.cart:GetFullName()
    ))

    local ok, result = pcall(flingCart, nearest)
    if not ok then
        log("err:", result)
        result = false
    end
    state.busy = false

    local skipKey = nearest.seat or nearest.prompt or nearest.cart
    local skipTime
    if result then
        skipTime = state.spam and cfg.spamSkipOk or cfg.skipOk
    else
        skipTime = state.spam and cfg.spamSkipFail or cfg.skipFail
    end
    skipUntil[skipKey] = os.clock() + skipTime
    setSimulationRadius(1000)
end

-- Spam velocity: diperbesar tiap Heartbeat, dikembalikan tiap RenderStepped
track(RunService.Heartbeat:Connect(function()
    if not isCurrent() or not state.spam or state.busy then
        return
    end
    local root = getRootAndHumanoid()
    if root then
        local velocity = root.AssemblyLinearVelocity
        savedVelocity = velocity
        savedRoot = root
        pcall(function()
            root.AssemblyLinearVelocity = velocity * 99999 + Vector3.new(0, 99999, 0)
        end)
    end
end))

track(RunService.RenderStepped:Connect(function()
    if savedRoot and savedRoot.Parent and savedVelocity then
        local root, velocity = savedRoot, savedVelocity
        pcall(function()
            root.AssemblyLinearVelocity = velocity
        end)
    end
    savedRoot = nil
    savedVelocity = nil
end))

local function startLoop()
    if state.loopRunning then
        return
    end
    state.loopRunning = true
    task.spawn(function()
        while isCurrent() and isAnyOn() do
            local ok, err = pcall(tick)
            if not ok then
                log("tick err:", err)
            end
            task.wait(state.spam and cfg.spamInterval or cfg.interval)
        end
        state.loopRunning = false
    end)
end

local function setSpam(value, silent)
    value = value and true or false
    if state.spam == value then
        refreshUi()
        return
    end
    state.spam = value
    if value then
        skipUntil = {}
        startLoop()
        if not silent then
            if isCombo() then
                notify("COMBO", "ON")
            else
                notify("CART SPAM", "ON")
            end
        end
    elseif not silent then
        notify("CART SPAM", "OFF")
    end
    refreshUi()
end

local function setCounter(value, silent)
    value = value and true or false
    if state.counter == value then
        refreshUi()
        return
    end
    state.counter = value
    if value then
        skipUntil = {}
        startLoop()
        if not silent then
            if isCombo() then
                notify("COMBO", "ON")
            else
                notify("CART COUNTER", "ON")
            end
        end
    else
        if not isAnyOn() then
            state.busy = false
            state.token = state.token + 1
            skipUntil = {}
        end
        if not silent then
            notify("CART COUNTER", "OFF")
        end
    end
    refreshUi()
end

-- ============ UI ============

local function getUiParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then
            return result
        end
    end

    local coreGuiWorks = pcall(function()
        local test = Instance.new("Folder")
        test.Parent = CoreGui
        test:Destroy()
    end)
    if coreGuiWorks then
        return CoreGui
    end

    return localPlayer:FindFirstChildOfClass("PlayerGui")
        or localPlayer:WaitForChild("PlayerGui", 5)
end

local function buildUi()
    local parent = getUiParent()
    if not parent then
        error("UI parent not found")
    end

    -- Hapus panel lama di parent mana pun yang mungkin dipakai
    for _, candidate in ipairs({parent, CoreGui}) do
        local old = candidate:FindFirstChild("CG_GerobakCombo_v7")
        if old then
            old:Destroy()
        end
    end
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local old = playerGui:FindFirstChild("CG_GerobakCombo_v7")
        if old then
            old:Destroy()
        end
    end

    gui = Instance.new("ScreenGui")
    gui.Name = "SX_CART"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    -- Tema liquid glass yang sama dengan notifikasi
    local GLASS = {
        Accent = Color3.fromRGB(70, 130, 255),
        Background = Color3.fromRGB(43, 62, 91),
        BackgroundTransparency = 0.48,
        Text = Color3.fromRGB(255, 255, 255),
        Secondary = Color3.fromRGB(200, 214, 236),
        Radius = 15,
    }

    local shineGradients = {}

    local function addCorner(object, radius)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = object
        return corner
    end

    local function addGlassStroke(object, thickness, transparency)
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = GLASS.Accent
        stroke.Thickness = thickness or 1
        stroke.Transparency = transparency or 0.18
        stroke.Parent = object

        local gradient = Instance.new("UIGradient")
        gradient.Name = "GlassEdge"
        gradient.Rotation = 125
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
            ColorSequenceKeypoint.new(0.35, GLASS.Accent),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(55, 108, 211)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 194, 255)),
        })
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.38, 0.36),
            NumberSequenceKeypoint.new(0.72, 0.78),
            NumberSequenceKeypoint.new(1, 0.12),
        })
        gradient.Parent = stroke
        return stroke
    end

    local function applyLiquidGlass(surface, radius)
        surface.BackgroundColor3 = GLASS.Background
        surface.BackgroundTransparency = GLASS.BackgroundTransparency
        surface.BorderSizePixel = 0
        addCorner(surface, radius)

        local tint = Instance.new("UIGradient")
        tint.Rotation = 100
        tint.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
        })
        tint.Parent = surface

        local stroke = addGlassStroke(surface, 1, 0.18)

        local sheen = Instance.new("Frame")
        sheen.Name = "LiquidReflection"
        sheen.Size = UDim2.fromScale(1, 1)
        sheen.BackgroundColor3 = Color3.fromRGB(178, 219, 255)
        sheen.BackgroundTransparency = 0.95
        sheen.BorderSizePixel = 0
        sheen.ZIndex = 2
        sheen.Parent = surface
        addCorner(sheen, radius)

        local shine = Instance.new("UIGradient")
        shine.Rotation = -18
        shine.Offset = Vector2.new(-1, 0)
        shine.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.34, 1),
            NumberSequenceKeypoint.new(0.49, 0.08),
            NumberSequenceKeypoint.new(0.56, 0.08),
            NumberSequenceKeypoint.new(0.72, 1),
            NumberSequenceKeypoint.new(1, 1),
        })
        shine.Parent = sheen
        shineGradients[#shineGradients + 1] = shine

        -- Blur native kalau client mendukung (sama seperti notifikasi)
        pcall(function()
            local blur = Instance.new("UIBlur")
            blur.Name = "LocalBackdrop"
            blur.Enabled = true
            pcall(function() blur.Color = Color3.new(1, 1, 1) end)
            pcall(function() blur.Strength = Enum.UIBlurStrength.Heavy end)
            pcall(function() blur.Transparency = 0 end)
            blur.Parent = surface
        end)

        return stroke
    end

    local function addSoftShadows(frame, radius)
        for index, expansion in ipairs({6, 4, 2}) do
            local shadow = Instance.new("Frame")
            shadow.Name = "SoftShadow" .. index
            shadow.Position = UDim2.fromOffset(-expansion, 3 - expansion)
            shadow.Size = UDim2.new(1, expansion * 2, 1, expansion * 2)
            shadow.BackgroundColor3 = Color3.fromRGB(10, 19, 39)
            shadow.BackgroundTransparency = 0.965 - index * 0.008
            shadow.BorderSizePixel = 0
            shadow.ZIndex = 1
            shadow.Parent = frame
            addCorner(shadow, radius + expansion)
        end
    end

    -- ===== Panel utama =====
    local frame = Instance.new("Frame")
    frame.Name = "MainPanel"
    frame.Size = UDim2.new(0, 208, 0, 134)
    frame.Position = UDim2.new(0.5, -104, 0.5, -67)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ZIndex = 2
    frame.Parent = gui
    addSoftShadows(frame, GLASS.Radius)

    local surface = Instance.new("Frame")
    surface.Name = "LiquidGlass"
    surface.Size = UDim2.fromScale(1, 1)
    surface.ClipsDescendants = true
    surface.ZIndex = 2
    surface.Parent = frame
    local frameStroke = applyLiquidGlass(surface, GLASS.Radius)

    -- Header (area drag, tidak menimpa tombol - dan X)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, -68, 0, 28)
    header.BackgroundTransparency = 1
    header.Active = true
    header.ZIndex = 3
    header.Parent = surface

    local title = Instance.new("TextLabel")
    title.Position = UDim2.new(0, 12, 0, 0)
    title.Size = UDim2.new(1, -12, 1, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 10.5
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = GLASS.Text
    title.Text = "SIEXTHER CART"
    title.ZIndex = 3
    title.Parent = header

    local function makeWindowButton(name, text, xOffset)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Size = UDim2.new(0, 24, 0, 20)
        button.Position = UDim2.new(1, xOffset, 0, 4)
        button.BackgroundColor3 = GLASS.Background
        button.BackgroundTransparency = 0.35
        button.TextColor3 = GLASS.Text
        button.Font = Enum.Font.GothamBold
        button.TextSize = 12
        button.Text = text
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.ZIndex = 4
        button.Parent = surface
        addCorner(button, 8)
        addGlassStroke(button, 1, 0.35)
        return button
    end

    local minimizeButton = makeWindowButton("MinimizeButton", "-", -58)
    local closeButton = makeWindowButton("CloseButton", "X", -30)

    local function makeButton(text, yPosition)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -16, 0, 30)
        button.Position = UDim2.new(0, 8, 0, yPosition)
        button.BackgroundColor3 = Color3.fromRGB(30, 42, 64)
        button.BackgroundTransparency = 0.45
        button.TextColor3 = GLASS.Secondary
        button.Font = Enum.Font.GothamBold
        button.TextSize = 10.5
        button.Text = text
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.ZIndex = 3
        button.Parent = surface
        addCorner(button, 12)
        return button
    end

    local spamButton = makeButton("CART SPAM: OFF", 34)
    local counterButton = makeButton("CART COUNTER: OFF", 69)

    -- Status bar di bawah (bukan di atas)
    local statusBar = Instance.new("Frame")
    statusBar.Name = "StatusBar"
    statusBar.Size = UDim2.new(1, -16, 0, 20)
    statusBar.Position = UDim2.new(0, 8, 0, 104)
    statusBar.BackgroundColor3 = Color3.fromRGB(34, 48, 72)
    statusBar.BackgroundTransparency = 0.4
    statusBar.BorderSizePixel = 0
    statusBar.ZIndex = 3
    statusBar.Parent = surface
    addCorner(statusBar, 10)
    addGlassStroke(statusBar, 1, 0.55)

    local statusText = Instance.new("TextLabel")
    statusText.Name = "StatusText"
    statusText.Position = UDim2.new(0, 0, 0, 0)
    statusText.Size = UDim2.new(1, 0, 1, 0)
    statusText.BackgroundTransparency = 1
    statusText.Font = Enum.Font.GothamBold
    statusText.TextSize = 9.5
    statusText.TextXAlignment = Enum.TextXAlignment.Center
    statusText.TextColor3 = Color3.fromRGB(160, 165, 180)
    statusText.Text = "IDLE"
    statusText.ZIndex = 4
    statusText.Parent = statusBar

    -- ===== Floating button (hasil minimize) =====
    local floating = Instance.new("Frame")
    floating.Name = "FloatingButton"
    floating.Size = UDim2.new(0, 42, 0, 42)
    floating.Position = UDim2.new(0, 12, 0.5, -21)
    floating.BackgroundTransparency = 1
    floating.BorderSizePixel = 0
    floating.Active = true
    floating.Visible = false
    floating.ZIndex = 2
    floating.Parent = gui
    addSoftShadows(floating, 21)

    local floatingSurface = Instance.new("TextButton")
    floatingSurface.Name = "FloatingSurface"
    floatingSurface.Size = UDim2.fromScale(1, 1)
    floatingSurface.Text = ""
    floatingSurface.AutoButtonColor = false
    floatingSurface.ClipsDescendants = true
    floatingSurface.ZIndex = 2
    floatingSurface.Parent = floating
    local floatingStroke = applyLiquidGlass(floatingSurface, 21)

    -- Icon floating: emoji gerobak
    local floatingIcon = Instance.new("TextLabel")
    floatingIcon.Name = "FloatingIcon"
    floatingIcon.Size = UDim2.fromScale(1, 1)
    floatingIcon.BackgroundTransparency = 1
    floatingIcon.Font = Enum.Font.GothamBold
    floatingIcon.TextSize = 20
    floatingIcon.Text = "🛒"
    floatingIcon.ZIndex = 3
    floatingIcon.Parent = floatingSurface

    refreshUi = function()
        local function paintToggle(button, on)
            if on then
                button.BackgroundColor3 = GLASS.Accent
                button.BackgroundTransparency = 0.25
                button.TextColor3 = GLASS.Text
            else
                button.BackgroundColor3 = Color3.fromRGB(30, 42, 64)
                button.BackgroundTransparency = 0.45
                button.TextColor3 = GLASS.Secondary
            end
        end

        spamButton.Text = state.spam and "CART SPAM: ON" or "CART SPAM: OFF"
        counterButton.Text = state.counter and "CART COUNTER : ON" or "CART COUNTER: OFF"
        paintToggle(spamButton, state.spam)
        paintToggle(counterButton, state.counter)

        if isCombo() then
            statusText.Text = "COMBO ON"
        elseif state.spam then
            statusText.Text = "SPAM"
        elseif state.counter then
            statusText.Text = "COUNTER"
        else
            statusText.Text = "NONE"
        end

        if isAnyOn() then
            statusBar.BackgroundColor3 = Color3.fromRGB(45, 85, 150)
            statusBar.BackgroundTransparency = 0.3
            statusText.TextColor3 = GLASS.Text
        else
            statusBar.BackgroundColor3 = Color3.fromRGB(34, 48, 72)
            statusBar.BackgroundTransparency = 0.4
            statusText.TextColor3 = GLASS.Secondary
        end
    end

    track(spamButton.MouseButton1Click:Connect(function()
        setSpam(not state.spam)
    end))
    track(counterButton.MouseButton1Click:Connect(function()
        setCounter(not state.counter)
    end))

    -- Minimize -> floating, X -> matikan script
    track(minimizeButton.MouseButton1Click:Connect(function()
        floating.Position = UDim2.new(0, 12, 0.5, -21)
        frame.Visible = false
        floating.Visible = true
    end))
    track(closeButton.MouseButton1Click:Connect(function()
        destroyScript()
    end))

    -- Drag panel lewat header
    local dragging = false
    local dragStart = nil
    local frameStart = nil

    track(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            frameStart = frame.Position
        end
    end))
    track(header.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragStart or not frameStart then
            return
        end
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            frameStart.X.Scale,
            frameStart.X.Offset + delta.X,
            frameStart.Y.Scale,
            frameStart.Y.Offset + delta.Y
        )
    end))

    -- Floating: drag buat geser, tap buat buka panel lagi
    local floatDragging = false
    local floatDragStart = nil
    local floatStart = nil
    local floatMoved = false

    track(floatingSurface.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = true
            floatMoved = false
            floatDragStart = input.Position
            floatStart = floating.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not floatDragging or not floatDragStart or not floatStart then
            return
        end
        local delta = input.Position - floatDragStart
        if delta.Magnitude >= 9 then
            floatMoved = true
        end
        if floatMoved then
            floating.Position = UDim2.new(
                floatStart.X.Scale,
                floatStart.X.Offset + delta.X,
                floatStart.Y.Scale,
                floatStart.Y.Offset + delta.Y
            )
        end
    end))
    track(floatingSurface.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local wasTap = floatDragging and not floatMoved
        floatDragging = false
        if wasTap then
            floating.Visible = false
            frame.Visible = true
        end
    end))

    refreshUi()

    local TweenService = game:GetService("TweenService")

    -- Animasi stroke: gradient GlassEdge bergerak bolak-balik terus
    local function animateStroke(stroke)
        if not stroke then
            return
        end
        task.spawn(function()
            local edge = stroke:FindFirstChild("GlassEdge")
            if not edge then
                return
            end
            edge.Offset = Vector2.new(-1, 0)
            while isCurrent() and gui and gui.Parent and edge.Parent do
                local forth = TweenService:Create(
                    edge,
                    TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Offset = Vector2.new(1, 0)}
                )
                forth:Play()
                task.wait(2)
                if not (isCurrent() and gui and gui.Parent and edge.Parent) then
                    break
                end
                local back = TweenService:Create(
                    edge,
                    TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Offset = Vector2.new(-1, 0)}
                )
                back:Play()
                task.wait(2)
            end
        end)
    end
    animateStroke(frameStroke)
    animateStroke(floatingStroke)

    -- Efek animasi kaca: shine menyapu panel & floating tiap 7 detik
    task.spawn(function()
        while isCurrent() and gui and gui.Parent do
            task.wait(7)
            if not isCurrent() or not gui or not gui.Parent then
                break
            end
            for _, shine in ipairs(shineGradients) do
                shine.Offset = Vector2.new(-1, 0)
                local shineTween = TweenService:Create(
                    shine,
                    TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Offset = Vector2.new(1, 0)}
                )
                shineTween:Play()
            end
        end
    end)
end

local uiOk, uiErr = pcall(buildUi)
if not uiOk then
    log("UI err:", uiErr)
end

track(localPlayer.CharacterAdded:Connect(function()
    state.busy = false
    state.token = state.token + 1
end))

local function destroy()
    state.spam = false
    state.counter = false
    state.busy = false
    state.token = state.token + 1
    if _G.CG_Generation == generation then
        _G.CG_Generation = generation + 1
    end
    for _, connection in ipairs(connections) do
        if connection and connection.Connected then
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
    connections = {}
    if gui then
        pcall(function()
            gui:Destroy()
        end)
        gui = nil
    end
    if Notifications then
        pcall(Notifications.Destroy)
        Notifications = nil
    end
end

destroyScript = destroy

_G.CG = {
    enableSpam = function(silent) setSpam(true, silent) end,
    disableSpam = function(silent) setSpam(false, silent) end,
    enableCounter = function(silent) setCounter(true, silent) end,
    disableCounter = function(silent) setCounter(false, silent) end,
    cfg = cfg,
    state = state,
    destroy = destroy,
}

